##
# Controller for {Worker}
class Tempest::WorkersController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource :project
  load_and_authorize_resource through: [:project], shallow: true
  respond_to :html
  has_scope :query

  decorates_assigned :workers, :worker

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Workers'

    @workers = apply_scopes(@workers)
    respond_with(@workers) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @workers = @workers.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([@project, :workers])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @workers = Worker.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @workers = @workers
                   .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @workers.compact
      end
      format.js do
        @workers = @workers.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([@project, :workers])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @workers
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@worker}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Worker'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = worker_params[:alt_list]
    @alternate_form = worker_params[:alternate_form]

    respond_to do |format|
      if @worker.save
        @title = "Edit #{@worker}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'worker'
            render partial: row_partial, locals: { "#{row_partial}": worker },
                   status: 200
          else

            redirect_to edit_worker_path(@worker, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @worker&.id }
        end
      else
        @title = 'New Worker'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @worker&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@worker}"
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
    @alt_list = worker_params[:alt_list]
    @alternate_form = worker_params[:alternate_form]

    @title = "Edit #{@worker}"

    respond_to do |format|
      if @worker.update(worker_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'worker'
            render partial: row_partial, locals: { "#{row_partial}": worker },
                   status: 200
          else

            redirect_to edit_worker_path(@worker, alternate_form: @alternate_form),
                        notice: 'Worker was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @worker&.id }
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
        format.json { render json: @worker.errors, status: :unprocessable_entity }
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
    @full_edit_create = false
    @default_limit = 25
    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = true
    @print_button = false
    @main_list_screen = true
    @icon = ''
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    return unless @project

    @allow_create = false
    @full_edit_create = false
    @default_limit = 25
    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = false
    @print_button = false
    @icon = ''

    ## nested model setup ends ##
  end

  def worker_params
    full_attributes = %i[
      application_id
      arguments
      last_run
      name
      next_run
      status
      alt_list
      alternate_form
    ]

    params.require(:worker)
          .permit(*strong_accessible_params(@worker,
                                            Worker,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
