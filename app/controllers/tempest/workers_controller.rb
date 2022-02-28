##
# Controller for {Worker}
class Tempest::WorkersController < ApplicationController
  decorates_assigned :workers, :worker

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource :project
  load_and_authorize_resource through: [:project], shallow: true

  respond_to :html
  has_scope :query

  decorates_assigned :workers, :worker

  def index
    index_setup
    @title = 'Workers'

    @workers = apply_scopes(@workers)
    @title = 'Workers' if @project
    respond_with(@workers) do |format|
      format.html do
        @workers = @workers.page(params[:page]).per(@default_limit)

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
        @workers = Worker.all.query(params[:query])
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
        @workers =
          @workers.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @workers.compact
      end
      format.js do
        @workers = @workers.page(params[:page]).per(@default_limit)
        render 'index.js.erb'
      end

      # -- index_formats_starts --
      format.xls { render xls: @workers }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @worker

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

    @title = 'New Worker'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@worker}"

    respond_to do |format|
      if @worker.save
        format.html do
          if request.xhr?
            row_partial =
              if worker_params[:alt_list].present?
                worker_params[:alt_list]
              else
                'worker'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @worker
                   },
                   status: 200
          else
            redirect_to [@worker]
          end
        end
        format.json { render json: { 'record_id': @worker&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Worker'
            render action: :new
          end
        end

        format.json { render json: { 'record_id': @worker&.id } }
      end
    end
  end

  def edit
    @title = "Edit #{@worker}"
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
    @title = "Edit #{@worker}"

    respond_to do |format|
      if @worker.update(worker_params)
        format.html do
          if request.xhr?
            row_partial =
              if worker_params[:alt_list].present?
                worker_params[:alt_list]
              else
                'worker'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @worker
                   },
                   status: 200
          else
            redirect_to [@worker], notice: 'Worker was successfully updated.'
          end
        end

        format.json { render json: { 'record_id': @worker&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = "Edit #{@worker}"
            render action: :edit
          end
        end
        format.json do
          render json: @worker.errors, status: :unprocessable_entity
        end
      end
    end
  end

  def destroy
    destroy_common(@worker, workers_path)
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
    @icon = ''
    @show_buttons =
      @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    if @project
      @allow_create = false
      @row_limit = 25
      @allow_filter = false
      @pdf_button = false
      @copy_button = false
      @csv_button = false
      @xls_button = false
      @print_button = false
      @icon = ''
    end
    ## nested model setup ends ##
  end

  def worker_params
    params
      .require(:worker)
      .permit(
        :application_id,
        :arguments,
        :last_run,
        :name,
        :next_run,
        :status,
        :alt_list
      )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
