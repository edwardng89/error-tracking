##
# Controller for {Project}
class Tempest::ProjectsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true, default:             lambda { |controller|
    sort_key = "order_#{controller.action_name}"
    if Project.respond_to?(:valid_sort_option?) && Project.valid_sort_option?(sort_key)
      sort_key
    else
      'name'
    end
  }

  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :projects, :project

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Projects'

    @projects = apply_scopes(@projects)
    respond_with(@projects) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @projects = @projects.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:projects])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @projects = Project.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @projects = @projects
                    .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @projects.compact
      end
      format.js do
        @projects = @projects.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:projects])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @projects
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@project}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Project'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = project_params[:alt_list]
    @alternate_form = project_params[:alternate_form]

    respond_to do |format|
      if @project.save
        @title = "Edit #{@project}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'project'
            render partial: row_partial, locals: { "#{row_partial}": project },
                   status: 200
          else

            redirect_to edit_project_path(@project, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @project&.id }
        end
      else
        @title = 'New Project'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @project&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@project}"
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
    @alt_list = project_params[:alt_list]
    @alternate_form = project_params[:alternate_form]

    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.update(project_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'project'
            render partial: row_partial, locals: { "#{row_partial}": project },
                   status: 200
          else

            redirect_to edit_project_path(@project, alternate_form: @alternate_form),
                        notice: 'Project was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @project&.id }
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
        format.json { render json: @project.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@project, projects_path)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = true
    @full_edit_create = false
    @default_limit = 25
    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = true
    @print_button = false
    @main_list_screen = true
    @icon = 'sitemap'
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def project_params
    full_attributes = [
      :active,
      { application_error_ids: [] },
      :application_hash,
      :connect_timeout,
      :consecutive_failures,
      :customer_mail,
      :issue_email_last_sent_at,
      :last_errors_reviewed_at,
      :leader_mail,
      :name,
      { notification_ids: [] },
      :server_status,
      :sidekiq_hash,
      :sidekiq_status,
      :status_url,
      :total_timeout,
      :watchdog_token,
      { worker_log_ids: [] },
      { worker_ids: [] },
      :alt_list,
      :alternate_form
    ]

    params.require(:project)
          .permit(*strong_accessible_params(@project,
                                            Project,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
