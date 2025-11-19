# Controller for {Applicationerror}
class Tempest::ApplicationErrorsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource except: [:receive_airbrake]
  respond_to :html
  has_scope :query

  decorates_assigned :application_errors, :application_error
  rescue_from StandardError, with: :handle_exception

  skip_before_action :verify_authenticity_token, only: [:receive_airbrake]
  skip_before_action :authenticate_user!, only: [:receive_airbrake]
  skip_authorization_check only: [:receive_airbrake] if respond_to?(:skip_authorization_check)
  before_action :set_airbrake_context

  def index
    index_setup
    @title ||= 'Application Errors'

    # Only show unresolved errors
    @application_errors = apply_scopes(
      @application_errors.where(resolved_at: nil)
                         .includes(:user, :project, :error_category)
    )

    @application_errors = @application_errors.order(first_occurrence_at: :desc)

    # Derive the project from the first error
    current_project_id = @application_errors.first&.project_id

    if current_project_id.present?
      occ = Occurrence.joins(:application_error)
                      .where(application_errors: { project_id: current_project_id })
    else
      occ = Occurrence.none
    end
    
    visible_errors = @application_errors # resolved_at: nil

    @stats = {
      # 1. The total of errors (group)
      total_errors: visible_errors.count,

      # 2. The total of the occurrences
      total_occurrences: visible_errors.sum(:occurrences_count),

      # 3. In 24 hours
      active_last_24h_errors:
        visible_errors.where("last_occurrence_at >= ?", 24.hours.ago).count,

      active_last_24h_occ:
        visible_errors.where("last_occurrence_at >= ?", 24.hours.ago)
                      .sum(:occurrences_count),

      # 4. In 7 days
      active_last_7d_errors:
        visible_errors.where("last_occurrence_at >= ?", 7.days.ago).count,

      active_last_7d_occ:
        visible_errors.where("last_occurrence_at >= ?", 7.days.ago)
                      .sum(:occurrences_count)
    }

    visible_errors.where(leader_mail_sent_at: nil).each do |err|
      LeaderNotifyJob.perform_later(err.id)
      Rails.logger.info "[Watchdog] Auto leader email queued for error #{err.id}"
    end

    respond_with(@application_errors) do |format|
      format.html do
        @application_errors = @application_errors.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:application_errors])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        # JSON select2 only unresolved
        @application_errors = ApplicationError.where(resolved_at: nil).query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @application_errors = @application_errors.map do |obj|
          { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
        end
        render json: @application_errors.compact
      end
      format.js do
        @application_errors = @application_errors.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:application_errors])
        else
          render 'index'
        end
      end

      # Export
      format.xls { render xls: @application_errors }
      format.csv { render csv: @application_errors }
    end
  end

  def show
    @title = "View #{@application_error}"
    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @title = 'New Application Error'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = application_error_params[:alt_list]
    @alternate_form = application_error_params[:alternate_form]

    respond_to do |format|
      if @application_error.save
        @title = "Edit #{@application_error}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'application_error'
            render partial: row_partial,
                   locals: { "#{row_partial}": application_error }, status: 200
          else
            redirect_to edit_application_error_path(
              @application_error,
              alternate_form: @alternate_form
            )
          end
        end

        format.json { render json: { 'record_id': @application_error&.id } }
      else
        @title = 'New Application Error'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ?
                        "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end
        format.json { render json: { 'record_id': @application_error&.id } }
      end
    end
  end

  # AIRBRAKE RECEIVE
  def set_airbrake_context
    Thread.current[:current_user_id] = current_user&.id
    Thread.current[:current_project_id] =
      @project&.id || params[:project_id]
  end

  def receive_airbrake
    Rails.logger.info ">>> RECEIVE AIRBRAKE FROM CORRECT FILE <<<"

    payload = JSON.parse(request.raw_post) rescue {}
    Rails.logger.info "[Watchdog] Raw payload=#{payload.inspect}"

    error_info = payload["errors"]&.first || {}
    context    = payload["context"] || {}

    project_id = context["project_id"].presence
    unless project_id
      Rails.logger.warn "[Watchdog] Missing project_id in context. Rejecting."
      return head :unprocessable_entity
    end

    project = Project.find_by(id: project_id)
    unless project
      Rails.logger.warn "[Watchdog] Invalid project_id #{project_id}. Rejecting."
      return head :unprocessable_entity
    end

    # Extract user
    user_id =
      context["user_id"] ||
      context.dig("user", "id") ||
      context.dig(:user, :id)

    error_type  = error_info["type"].to_s
    raw_message = error_info["message"].to_s.strip

    # Final displayed message
    error_message = context["display_message"].presence || raw_message
    error_message = error_message.split("^").first if error_message.include?("^")
    error_message = error_message.gsub(/\s+/, " ").strip

    # Limit 40 words
    words = error_message.split(" ")
    error_message = words.first(40).join(" ") + "..." if words.size > 40

    # FingerPrint for group errror
    clean_raw = raw_message
                  .gsub(/\s+/, " ")             # normalize whitespace
                  .gsub(/0x[0-9a-fA-F]+/, "")   # remove memory addresses
                  .gsub(/\[line \d+\]/i, "")    # remove dynamic numbers for the line number
                  .downcase
                  .strip

    # Create a hash for group error to make sure group the same fingerprint              
    msg_hash    = Digest::MD5.hexdigest(clean_raw)[0..8]
    fingerprint = "#{error_type}|#{msg_hash}"

    Rails.logger.info "[Watchdog] fingerprint=#{fingerprint}"
    Rails.logger.info "[Watchdog] clean_raw=#{clean_raw}"

    # Category auto-detection
    error_category_name =
      case error_type
      when /ActionView::/   then "ViewError"
      when /NoMethodError/  then "NoMethodError"
      when /ActiveRecord::/ then "DatabaseError"
      when /RuntimeError/   then "RuntimeError"
      else error_type.split("::").last.presence || "UnknownError"
      end
    
    # Create new error category if not having any
    error_category = ErrorCategory.find_or_create_by!(name: error_category_name)

    # Severity mapping -> assign severity 
    severity =
      case error_type
      when "AbstractController::ActionNotFound", "ActionNotFound"
        :info
      when "ActionController::InvalidAuthenticityToken",
          "CanCan::AccessDenied"
        :critical
      when "CanCan::AuthorizationNotPerformed",
          "AuthorizationNotPerformed",
          "ViewError"
        :warning
      else
        :info
      end
    
    # Check if error has or not, just take the new error
    app_error = ApplicationError
                  .where(
                    project_id:    project_id,
                    grouped_error: fingerprint,
                    resolved_at:   nil  # take errors unsolved
                  )
                  .order(:id)
                  .last

    if app_error
      # update count + update last_occurrence_at
      new_count = app_error.occurrences_count.to_i + 1
      app_error.update!(
        last_occurrence_at: Time.current,
        occurrences_count:  new_count,
        user_id:            user_id
      )
      Rails.logger.info "[Watchdog] Updated existing error id=#{app_error.id}"
    else
      # if error hasn't resolved with this finger -> create a new error
      app_error = ApplicationError.create!(
        project_id:          project_id,
        grouped_error:       fingerprint,
        message:             error_message.strip,
        error_category_id:   error_category.id,
        first_occurrence_at: Time.current,
        last_occurrence_at:  Time.current,
        occurrences_count:   1,
        severity:            severity,
        user_id:             user_id
      )
      Rails.logger.info "[Watchdog] Created new error id=#{app_error.id}"
    end

    # Log whenever error occurrence
    Occurrence.create!(
      application_error_id: app_error.id,
      environment:          context["environment"],
      occurred_at:          Time.current
    )
    # Log whenever error occurrence
    Rails.logger.info "[Watchdog] Logged occurrence for error id=#{app_error.id}"

    head :ok

  rescue => e
    Rails.logger.error "[Watchdog] Exception: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    head :internal_server_error
  end

  def edit
    @title = "Edit #{@application_error}"
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    return unless request.xhr?

    if params[:single_show_edit]
      render partial: (@alternate_form.present? ? "#{@alternate_form}_form" : 'form')
    else
      render partial: (@alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form')
    end
  end

  # Mark as solved and notify clients
  def mark_as_solved
    @application_error = ApplicationError.unscoped.find(params[:id])

    if @application_error.update(resolved_at: Time.current)
      ErrorResolvedMailerJob.perform_later(@application_error.project_id, @application_error.id)
      redirect_to application_errors_path, notice: "Resolved & notification queued."
    else
      redirect_to application_errors_path, alert: "Failed."
    end
  end

  def update
    @alt_list = application_error_params[:alt_list]
    @alternate_form = application_error_params[:alternate_form]

    @title = "Edit #{@application_error}"

    respond_to do |format|
      if @application_error.update(application_error_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'application_error'
            render partial: row_partial, locals: { "#{row_partial}": application_error }, status: 200
          else
            redirect_to edit_application_error_path(
              @application_error,
              alternate_form: @alternate_form
            ), notice: 'Application Error was successfully updated.'
          end
        end

        format.json { render json: { 'record_id': @application_error&.id } }

      else
        format.html do
          form_file = @alternate_form.present? ?
                      "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
          if request.xhr?
            render partial: form_file, status: 422
          else
            render action: :edit
          end
        end
        format.json { render json: @application_error.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@application_error, application_errors_path)
  end

  private

  # handle_exception ensures every unexpected error is logged, tracked, 
  # associated with the correct user/project, sent to Watchdog, 
  # and handled safely depending on the environment.
  def handle_exception(exception)

    # Save user and project to thread
    Thread.current[:current_user_id] = current_user&.id
    Thread.current[:current_project_id] = @project&.id if defined?(@project)

    # Log to console
    Rails.logger.error("[Watchdog] #{exception.class}: #{exception.message}")
    Rails.logger.error(exception.backtrace&.first(5)&.join("\n"))
    
    # Send errors to airbrake
    Airbrake.notify(exception, context: {
      controller: controller_name,
      action: action_name,
      url: request.url
    })

    if Rails.env.production?
      render file: Rails.root.join("public", "500.html"),
             status: :internal_server_error,
             layout: false
    else
      raise exception
    end
  end

  def index_setup
    @allow_create = true
    @full_edit_create = false
    @default_limit = 25
    @allow_filter = false
    @pdf_button = true
    @copy_button = true
    @csv_button = true
    @xls_button = true
    @print_button = true
    @main_list_screen = true
    @icon = 'bug'
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button
  end

  def application_error_params
    full_attributes = [
      :error_category_id,
      { error_review_ids: [] },
      :first_occurrence_at,
      :grouped_error,
      :last_occurrence_at,
      :message,
      { notification_ids: [] },
      :notified_at,
      { occurrence_ids: [] },
      :occurrences_count,
      :omega_task_id,
      :project_id,
      :severity,
      :user_id,
      :alt_list,
      :alternate_form
    ]

    params.require(:application_error)
          .permit(*strong_accessible_params(@application_error,
                                            ApplicationError,
                                            full_attributes))
  end
end
