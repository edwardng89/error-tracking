##
# Controller for {Notification}
class Tempest::NotificationsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :notifications, :notification

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Notifications'

    @notifications = apply_scopes(@notifications.includes(:application_error, :project))
    respond_with(@notifications) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @notifications = @notifications.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:notifications])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @notifications = Notification.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @notifications = @notifications
                         .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @notifications.compact
      end
      format.js do
        @notifications = @notifications.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:notifications])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @notifications
      end

      format.csv do
        render csv: @notifications
      end
      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@notification}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Notification'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = notification_params[:alt_list]
    @alternate_form = notification_params[:alternate_form]

    respond_to do |format|
      if @notification.save
        @title = "Edit #{@notification}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'notification'
            render partial: row_partial, locals: { "#{row_partial}": notification },
                   status: 200
          else

            redirect_to edit_notification_path(@notification, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @notification&.id }
        end
      else
        @title = 'New Notification'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @notification&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@notification}"
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    return unless request.xhr?

    if params[:single_show_edit]
      render partial: (@alternate_form.present? ? "#{@alternate_form}_form" : 'form')
    else
      render partial: (@alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form')
    end
  end

  def update
    @alt_list = notification_params[:alt_list]
    @alternate_form = notification_params[:alternate_form]

    @title = "Edit #{@notification}"

    respond_to do |format|
      if @notification.update(notification_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'notification'
            render partial: row_partial, locals: { "#{row_partial}": notification },
                   status: 200
          else

            redirect_to edit_notification_path(@notification, alternate_form: @alternate_form),
                        notice: 'Notification was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @notification&.id }
        end

      else
        format.html do
          form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
          if request.xhr?
            render partial: form_file, status: 422
          else
            render action: :edit
          end
        end
        format.json { render json: @notification.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@notification, notifications_path)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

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
    @icon = ''
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def notification_params
    full_attributes = %i[
      application_error_id
      notify_email
      project_id
      severity
      alt_list
      alternate_form
    ]

    params.require(:notification)
          .permit(*strong_accessible_params(@notification,
                                            Notification,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
