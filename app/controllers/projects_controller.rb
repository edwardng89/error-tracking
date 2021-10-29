##
# Controller for {Project}
class ProjectsController < ApplicationController
  decorates_assigned :projects, :project

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  def index
    index_setup
    @title = 'Projects'

    @projects = apply_scopes(@projects)
    respond_with(@projects) do |format|
      format.html do
        @projects = @projects.page(params[:page]).per(@default_limit)
        # index html group content starts here
        # index html group content ends here
        render partial: 'table' if request.xhr?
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
    @title = 'New Project'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@project}"

    respond_to do |format|
      if @project.save(project_params)
        format.html do
          if request.xhr?
            render partial: @project, status: 200
          else
            redirect_to [@project],
                        notice: 'Project was successfully created.'
          end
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
                   locals: { "#{row_partial}": @project },
                   status: 200
          else
            redirect_to [@project],
                        notice: 'Project was successfully updated.'
          end
        end
        format.json { head :no_content }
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
          render json: @project.errors.full_messages.join(', '),
                 status: :unprocessable_entity
        end
      end
    end
  end

  def destroy
    destroy_common(@project)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = true
    @row_limit = 25
    records_per_page(@row_limit)
    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = true
    @print_button = false
    @main_list_screen = true
    @icon = ''
    @show_buttons =
      @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def project_params
    params.require(:project).permit(
      :name,
      :sidekiq_status,
      :watchdog_token,
      :status_url,
      :active,
      { worker_ids: [] }
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
