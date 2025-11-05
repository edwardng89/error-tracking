##
# Controller for {WorkerLog}
class Tempest::WorkerLogsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true, default:             lambda { |controller|
    sort_key = "order_#{controller.action_name}"
    if WorkerLog.respond_to?(:valid_sort_option?) && WorkerLog.valid_sort_option?(sort_key)
      sort_key
    else
      'by_created'
    end
  }

  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource :project
  load_and_authorize_resource through: [:project], shallow: true
  respond_to :html
  has_scope :query

  decorates_assigned :worker_logs, :worker_log

  # filter_scopes_start_here
  has_scope :date_from, only: [:index]

  has_scope :date_to, only: [:index]

  has_scope :by_worker_status, only: [:index]

  has_scope :by_sidekiq_status, only: [:index]

  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Worker Logs'

    @worker_logs = apply_scopes(@worker_logs)
    respond_with(@worker_logs) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @worker_logs = @worker_logs.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([@project, :worker_logs])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @worker_logs = WorkerLog.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @worker_logs = @worker_logs
                       .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @worker_logs.compact
      end
      format.js do
        @worker_logs = @worker_logs.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([@project, :worker_logs])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @worker_logs
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@worker_log}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Worker Log'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = worker_log_params[:alt_list]
    @alternate_form = worker_log_params[:alternate_form]

    respond_to do |format|
      if @worker_log.save
        @title = "Edit #{@worker_log}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'worker_log'
            render partial: row_partial, locals: { "#{row_partial}": worker_log },
                   status: 200
          else

            redirect_to edit_worker_log_path(@worker_log, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @worker_log&.id }
        end
      else
        @title = 'New Worker Log'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @worker_log&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@worker_log}"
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
    @alt_list = worker_log_params[:alt_list]
    @alternate_form = worker_log_params[:alternate_form]

    @title = "Edit #{@worker_log}"

    respond_to do |format|
      if @worker_log.update(worker_log_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'worker_log'
            render partial: row_partial, locals: { "#{row_partial}": worker_log },
                   status: 200
          else

            redirect_to edit_worker_log_path(@worker_log, alternate_form: @alternate_form),
                        notice: 'Worker Log was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @worker_log&.id }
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
        format.json { render json: @worker_log.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@worker_log, worker_logs_path)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = false
    @full_edit_create = false
    @default_limit = 25
    @allow_filter = true
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = true
    @print_button = false
    @main_list_screen = true
    @icon = ''
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    index_store_name = "watchdog_worker_logs_index_#{current_user.id}"

    ## nested model setup starts ##
    if @project
      @allow_create = false
      @full_edit_create = false
      @default_limit = 25
      @allow_filter = true
      @pdf_button = true
      @copy_button = true
      @csv_button = true
      @xls_button = true
      @print_button = true
      @icon = ''

      index_store_name = "watchdog_project_#{@project.id}_worker_logs_index_#{current_user.id}"

    end
    ## nested model setup ends ##

    fetch_store(index_store_name) if params[:action] == 'index'
  end

  def worker_log_params
    full_attributes = %i[
      application_git
      arguments
      last_run
      message
      next_run
      overall_project_status
      project_id
      server_status
      sidekiq_git
      sidekiq_status
      worker_name
      worker_status
      alt_list
      alternate_form
    ]

    params.require(:worker_log)
          .permit(*strong_accessible_params(@worker_log,
                                            WorkerLog,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
