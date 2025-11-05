##
# Controller for {Applicationerror}
class Tempest::ApplicationErrorsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :application_errors, :application_error

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Application Errors'

    @application_errors = apply_scopes(@application_errors.includes(:user, :project, :error_category))
    respond_with(@application_errors) do |format|
      # index html group content starts here
      # index html group content ends here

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

        @application_errors = ApplicationError.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @application_errors = @application_errors
                              .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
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
      # -- index_formats_starts --

      format.xls do
        render xls: @application_errors
      end

      format.csv do
        render csv: @application_errors
      end
      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@application_error}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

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
            render partial: row_partial, locals: { "#{row_partial}": application_error },
                   status: 200
          else

            redirect_to edit_application_error_path(@application_error, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @application_error&.id }
        end
      else
        @title = 'New Application Error'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @application_error&.id }
        end

      end
    end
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

  def update
    @alt_list = application_error_params[:alt_list]
    @alternate_form = application_error_params[:alternate_form]

    @title = "Edit #{@application_error}"

    respond_to do |format|
      if @application_error.update(application_error_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'application_error'
            render partial: row_partial, locals: { "#{row_partial}": application_error },
                   status: 200
          else

            redirect_to edit_application_error_path(@application_error, alternate_form: @alternate_form),
                        notice: 'Application Error was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @application_error&.id }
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
        format.json { render json: @application_error.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@application_error, application_errors_path)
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
    @icon = 'bug'
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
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

  # -- private_actions_starts --
  # -- private_actions_ends --
end
