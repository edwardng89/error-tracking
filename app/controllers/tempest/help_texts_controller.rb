##
# Controller for {HelpText}
class Tempest::HelpTextsController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :help_texts, :help_text

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Help Texts'

    @help_texts = apply_scopes(@help_texts)
    respond_with(@help_texts) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @help_texts = @help_texts.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:help_texts])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @help_texts = HelpText.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @help_texts = @help_texts
                      .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @help_texts.compact
      end
      format.js do
        @help_texts = @help_texts.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:help_texts])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @help_texts
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@help_text}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Help Text'
  end

  def create
    @alt_list = help_text_params[:alt_list]
    @alternate_form = help_text_params[:alternate_form]

    respond_to do |format|
      if @help_text.save
        format.html do
          redirect_to edit_help_text_path(@help_text)
        end

        format.json do
          render json: { 'record_id': @help_text&.id }
        end

      else
        format.html do
          @title = 'New Help Text'
          render action: :new
        end
      end
    end
  end

  def edit
    @title = "Edit #{@help_text}"
    return unless request.xhr? && params[:single_show_edit]

    render partial: (@alternate_form.present? ? "#{@alternate_form}_form" : 'form')
  end

  def update
    @alt_list = help_text_params[:alt_list]
    @alternate_form = help_text_params[:alternate_form]

    @title = "Edit #{@help_text}"

    respond_to do |format|
      if @help_text.update(help_text_params)
        format.html do
          redirect_to edit_help_text_path(@help_text, alternate_form: @alternate_form),
                      notice: 'Help Text was successfully updated.'
        end
      else
        format.html do
          render action: :edit
        end
      end
    end
  end

  def destroy
    destroy_common(@help_text, help_texts_path)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  ##
  # Saves modal size, position and pinned status
  def save_help_modal_attributes
    attributes = $redis.get("help_modal_store_#{current_user.id}")&.gsub('=>', ':')
    current_attributes = JSON.parse(attributes) unless attributes.blank?
    accepted_params = %w[width height left top pinned]
    saved_attributes = attributes.present? ? current_attributes.merge!(params.permit(accepted_params)) : params.permit(accepted_params)
    $redis.set("help_modal_store_#{current_user.id}", saved_attributes)
  end

  private

  def index_setup
    @allow_create = false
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
    ## nested model setup ends ##
  end

  def help_text_params
    full_attributes = [
      :active,
      { child_ids: [] },
      :content,
      :help_text_id,
      :name,
      :token,
      :alt_list,
      :alternate_form
    ]

    params.require(:help_text)
          .permit(*strong_accessible_params(@help_text,
                                            HelpText,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
