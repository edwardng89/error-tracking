##
# Controller for {Occurrences}
class Tempest::OccurrencesController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --

  has_scope :reverse_order, type: :boolean
  has_scope :query

  # Model là Occurrence (singular), params method cũng singular
  load_and_authorize_resource class: 'Occurrence', param_method: :occurrence_params

  respond_to :html

  # Decorate cả bản ghi lẻ và collection
  decorates_assigned :occurrence, :occurrences

  def index
    index_setup
    @title ||= 'Occurrences'

    @occurrences = apply_scopes(@occurrences.includes(:application_error))

    respond_with(@occurrences) do |format|
      format.html do
        @occurrences = @occurrences.page(params[:page]).per(@default_limit)

        if params[:commit] == 'Clear'
          redirect_to occurrences_path
        elsif request.xhr?
          render partial: 'table'
        end
      end

      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @occurrences = Occurrence.all.query(params[:query])

        text_output =
          if params[:text_output].to_s.include?('delete') ||
             params[:text_output].to_s.include?('destroy')
            'to_s'
          else
            params[:text_output].to_s.gsub('select2-code-identifier', '')
          end

        identifier = text_output.presence || 'to_s'

        @occurrences = @occurrences.map do |obj|
          { id: obj.id, text: obj&.decorate&.send(identifier) }
        end

        render json: @occurrences.compact
      end

      format.js do
        @occurrences = @occurrences.page(params[:page]).per(@default_limit)

        if params[:commit] == 'Clear'
          redirect_to occurrences_path
        else
          render 'index'
        end
      end

      # -- index_formats_starts --
      format.xls { render xls: @occurrences }
      format.csv { render csv: @occurrences }
      # -- index_formats_ends --
    end
  end

  def show
    @title = "View #{@occurrence}"
    render :edit
  end

  def new
    @occurrence ||= Occurrence.new
    @alt_list         = params[:alt_list]
    @alternate_form   = params[:alternate_form]
    @title            = 'New Occurrence'

    if request.xhr?
      form_partial =
        if @alternate_form.present?
          "#{@alternate_form}_quick_edit_form"
        else
          'quick_edit_form'
        end

      render partial: form_partial
    else
      render :new
    end
  end

  def create
    @alt_list       = occurrence_params[:alt_list]
    @alternate_form = occurrence_params[:alternate_form]

    respond_to do |format|
      if @occurrence.save
        @title = "Edit #{@occurrence}"

        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'occurrences'
            render partial: row_partial,
                   locals: { "#{row_partial}": @occurrence },
                   status: 200
          else
            redirect_to edit_occurrence_path(@occurrence,
                      alternate_form: @alternate_form)
          end
        end

        format.json { render json: { record_id: @occurrence&.id } }
      else
        @title = 'New Occurrence'

        format.html do
          if request.xhr?
            form_file =
              if @alternate_form.present?
                "#{@alternate_form}_quick_edit_form"
              else
                'quick_edit_form'
              end

            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json { render json: { record_id: @occurrence&.id } }
      end
    end
  end

  def edit
    @title          = "Edit #{@occurrence}"
    @alt_list       = params[:alt_list]
    @alternate_form = params[:alternate_form]

    return unless request.xhr?

    partial =
      if params[:single_show_edit]
        @alternate_form.present? ? "#{@alternate_form}_form" : 'form'
      else
        @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
      end

    render partial: partial
  end

  def update
    @alt_list       = occurrence_params[:alt_list]
    @alternate_form = occurrence_params[:alternate_form]
    @title          = "Edit #{@occurrence}"

    respond_to do |format|
      if @occurrence.update(occurrence_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'occurrences'
            render partial: row_partial,
                   locals: { "#{row_partial}": @occurrence },
                   status: 200
          else
            redirect_to edit_occurrence_path(@occurrence,
                      alternate_form: @alternate_form),
                      notice: 'Occurrence was successfully updated.'
          end
        end

        format.json { render json: { record_id: @occurrence&.id } }
      else
        format.html do
          form_file =
            if @alternate_form.present?
              "#{@alternate_form}_quick_edit_form"
            else
              'quick_edit_form'
            end

          if request.xhr?
            render partial: form_file, status: 422
          else
            render action: :edit
          end
        end

        format.json { render json: @occurrence.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@occurrence, occurrences_path)
  end

  private

  def index_setup
    @allow_create     = true
    @full_edit_create = false
    @default_limit    = 25
    @allow_filter     = false
    @pdf_button       = true
    @copy_button      = true
    @csv_button       = true
    @xls_button       = true
    @print_button     = true
    @main_list_screen = true
    @icon             = ''
    @show_buttons     = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def occurrence_params
    full_attributes = []

    params.require(:occurrence)
        .permit(
          :application_error_id,
          :environment,
          :occurred_at,
          :alt_list,
          :alternate_form, :full_attributes
        )
  end
end
