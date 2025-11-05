##
# Controller for {ErrorReview}
class Tempest::ErrorReviewsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :error_reviews, :error_review

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Error Reviews'

    @error_reviews = apply_scopes(@error_reviews.includes(:application_error, :user_id, :user))
    respond_with(@error_reviews) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @error_reviews = @error_reviews.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:error_reviews])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @error_reviews = ErrorReview.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @error_reviews = @error_reviews
                         .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @error_reviews.compact
      end
      format.js do
        @error_reviews = @error_reviews.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:error_reviews])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @error_reviews
      end

      format.csv do
        render csv: @error_reviews
      end
      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@error_review}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Error Review'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = error_review_params[:alt_list]
    @alternate_form = error_review_params[:alternate_form]

    respond_to do |format|
      if @error_review.save
        @title = "Edit #{@error_review}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'error_review'
            render partial: row_partial, locals: { "#{row_partial}": error_review },
                   status: 200
          else

            redirect_to edit_error_review_path(@error_review, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @error_review&.id }
        end
      else
        @title = 'New Error Review'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @error_review&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@error_review}"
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
    @alt_list = error_review_params[:alt_list]
    @alternate_form = error_review_params[:alternate_form]

    @title = "Edit #{@error_review}"

    respond_to do |format|
      if @error_review.update(error_review_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'error_review'
            render partial: row_partial, locals: { "#{row_partial}": error_review },
                   status: 200
          else

            redirect_to edit_error_review_path(@error_review, alternate_form: @alternate_form),
                        notice: 'Error Review was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @error_review&.id }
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
        format.json { render json: @error_review.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@error_review, error_reviews_path)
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

  def error_review_params
    full_attributes = %i[
      application_error_id
      duration_time
      ended_at
      started_at
      user_id
      user_id_id
      alt_list
      alternate_form
    ]

    params.require(:error_review)
          .permit(*strong_accessible_params(@error_review,
                                            ErrorReview,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
