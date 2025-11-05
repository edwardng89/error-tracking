##
# Controller for {ErrorCategory}
class Tempest::ErrorCategoriesController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :error_categories, :error_category

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Error Categories'

    @error_categories = apply_scopes(@error_categories)
    respond_with(@error_categories) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @error_categories = @error_categories.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:error_categories])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @error_categories = ErrorCategory.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @error_categories = @error_categories
                            .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @error_categories.compact
      end
      format.js do
        @error_categories = @error_categories.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:error_categories])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @error_categories
      end

      format.csv do
        render csv: @error_categories
      end
      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@error_category}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Error Category'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = error_category_params[:alt_list]
    @alternate_form = error_category_params[:alternate_form]

    respond_to do |format|
      if @error_category.save
        @title = "Edit #{@error_category}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'error_category'
            render partial: row_partial, locals: { "#{row_partial}": error_category },
                   status: 200
          else

            redirect_to edit_error_category_path(@error_category, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @error_category&.id }
        end
      else
        @title = 'New Error Category'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @error_category&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@error_category}"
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
    @alt_list = error_category_params[:alt_list]
    @alternate_form = error_category_params[:alternate_form]

    @title = "Edit #{@error_category}"

    respond_to do |format|
      if @error_category.update(error_category_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'error_category'
            render partial: row_partial, locals: { "#{row_partial}": error_category },
                   status: 200
          else

            redirect_to edit_error_category_path(@error_category, alternate_form: @alternate_form),
                        notice: 'Error Category was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @error_category&.id }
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
        format.json { render json: @error_category.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@error_category, error_categories_path)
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
    @icon = ''
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def error_category_params
    full_attributes = [
      { application_error_ids: [] },
      :name,
      :alt_list,
      :alternate_form
    ]

    params.require(:error_category)
          .permit(*strong_accessible_params(@error_category,
                                            ErrorCategory,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
