##
# Controller for {Project}
class Tempest::ProjectsController < ApplicationController
  decorates_assigned :projects, :project

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :projects, :project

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
        else
          render partial: 'table' if request.xhr?
        end
      end
      format.json do
        unless params[:text_output].to_s.include?('select2-code-identifier')
          return nil
        end
        @projects = Project.all.query(params[:query])
        text_output =
          if (
               params[:text_output].to_s.include?('delete') ||
                 params[:text_output].to_s.include?('destroy')
             )
            'to_s'
          else
            params[:text_output].to_s.gsub('select2-code-identifier', '')
          end
        identifier = text_output.presence || 'to_s'
        @projects =
          @projects.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @projects.compact
      end
      format.js do
        @projects = @projects.page(params[:page]).per(@default_limit)
        render 'index.js.erb'
      end

      # -- index_formats_starts --
      format.xls { render xls: @projects }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @project

    if request.xhr?
      if params[:single_show_edit]
        render partial: 'show'
      else
        render partial: 'modal_show'
      end
    end
  end

  def new
    @alt_list = params[:alt_list]

    @title = 'New Project'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.save
        format.html do
          if request.xhr?
            row_partial =
              if project_params[:alt_list].present?
                project_params[:alt_list]
              else
                'project'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @project
                   },
                   status: 200
          else
            redirect_to [@project]
          end
        end
        format.json { render json: { 'record_id': @project&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Project'
            render action: :new
          end
        end

        format.json { render json: { 'record_id': @project&.id } }
      end
    end
  end

  def edit
    @title = "Edit #{@project}"
    @alt_list = params[:alt_list]
    if request.xhr?
      if params[:single_show_edit]
        render partial: 'form'
      else
        render partial: 'quick_edit_form'
      end
    end
  end

  def update
    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.update(project_params)
        format.html do
          if request.xhr?
            row_partial =
              if project_params[:alt_list].present?
                project_params[:alt_list]
              else
                'project'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @project
                   },
                   status: 200
          else
            redirect_to [@project], notice: 'Project was successfully updated.'
          end
        end

        format.json { render json: { 'record_id': @project&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = "Edit #{@project}"
            render action: :edit
          end
        end
        format.json do
          render json: @project.errors, status: :unprocessable_entity
        end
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
    @row_limit = 25

    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = true
    @print_button = false
    @main_list_screen = true
    @icon = 'sitemap'
    @show_buttons =
      @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def project_params
    params
      .require(:project)
      .permit(
        :active,
        :name,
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
