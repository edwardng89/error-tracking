##
# Controller for {Application}
class ApplicationsController < ApplicationController
  decorates_assigned :applications, :application

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  def index
    index_setup
    @title = 'Applications'

    @applications = apply_scopes(@applications)
    respond_with(@applications) do |format|
      format.html do
        @applications = @applications.page(params[:page]).per(@default_limit)
        # index html group content starts here
        # index html group content ends here
        render partial: 'table' if request.xhr?
      end
      format.json do
        unless params[:text_output].to_s.include?('select2-code-identifier')
          return nil
        end
        @applications = Application.all.query(params[:query])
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
        @applications =
          @applications.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @applications.compact
      end
      # -- index_formats_starts --
      format.xls { render xls: @applications }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @application

    if request.xhr?
      if params[:single_show_edit]
        render partial: 'show'
      else
        render partial: 'modal_show'
      end
    end
  end

  def new
    @title = 'New Application'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@application}"

    respond_to do |format|
      if @application.save(application_params)
        format.html do
          if request.xhr?
            render partial: @application, status: 200
          else
            redirect_to [@application],
                        notice: 'Application was successfully created.'
          end
        end
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Application'
            render action: :new
          end
        end
      end
    end
  end

  def edit
    @title = "Edit #{@application}"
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
    @title = "Edit #{@application}"

    respond_to do |format|
      if @application.update(application_params)
        format.html do
          if request.xhr?
            row_partial =
              if application_params[:alt_list].present?
                application_params[:alt_list]
              else
                'application'
              end
            render partial: row_partial,
                   locals: { "#{row_partial}": @application },
                   status: 200
          else
            redirect_to [@application],
                        notice: 'Application was successfully updated.'
          end
        end
        format.json { head :no_content }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = "Edit #{@application}"
            render action: :edit
          end
        end
        format.json do
          render json: @application.errors.full_messages.join(', '),
                 status: :unprocessable_entity
        end
      end
    end
  end

  def destroy
    destroy_common(@application)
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

  def application_params
    params.require(:application).permit(
      :name,
      :sidekiq_status,
      :watchdog_token,
      { worker_ids: [] }
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
