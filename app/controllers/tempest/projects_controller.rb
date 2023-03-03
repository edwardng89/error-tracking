##
# Controller for {Project}
class Tempest::ProjectsController < ApplicationController
  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :projects, :project

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title = 'Projects'

    @projects = apply_scopes(@projects)
    respond_with(@projects) do |format|
      format.html do
        @projects = @projects.page(params[:page]).per(@default_limit)
        # index html group content starts here
        # index html group content ends here
        if params[:commit] == 'Clear'
          redirect_back(fallback_location: root_path)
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
        render 'index'
      end
      # -- index_formats_starts --
      format.xls do
        render xls: @projects
      end
      # -- index_formats_ends --
    end
  end

  def show
    @title = @project

    return unless request.xhr?

    if params[:single_show_edit]
      render partial: 'show'
    else
      render partial: 'modal_show'
    end
  end

  def new
    @alt_list = params[:alt_list]

    @title = 'New Project'
    return unless request.xhr?

    render partial: 'quick_edit_form'
  end

  def create
    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.save
        format.html do
          if request.xhr?
            row_partial = project_params[:alt_list].present? ? project_params[:alt_list] : 'project'
            render partial: row_partial, locals: { "#{row_partial}": @project }, status: 200
          else

            redirect_to edit_project_path(@project)

          end
        end
        format.json do
          render json: { 'record_id': @project&.id }
        end
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Project'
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
    return unless request.xhr?

    if params[:single_show_edit]
      render partial: 'form'
    else
      render partial: 'quick_edit_form'
    end
  end

  def update
    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.update(project_params)
        format.html do
          if request.xhr?
            row_partial = project_params[:alt_list].present? ? project_params[:alt_list] : 'project'
            render partial: row_partial, locals: { "#{row_partial}": @project }, status: 200
          else

            redirect_to edit_project_path(@project), notice: 'Project was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @project&.id }
        end

      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = "Edit #{@project}"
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
    params.require(:project).permit(
      :active,
      :application_hash,
      :issue_email_last_sent_at,
      :name,
      :server_status,
      :sidekiq_hash,
      :sidekiq_status,
      :status_url,
      :watchdog_token,
      { worker_ids: [] },
      :alt_list
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
