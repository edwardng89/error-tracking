##
# Controller for {HelpText}
class Tempest::HelpTextsController < ApplicationController
  decorates_assigned :help_texts, :help_text

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :help_texts, :help_text

  def index
    index_setup
    @title = 'Help Texts'

    @help_texts = apply_scopes(@help_texts)
    respond_with(@help_texts) do |format|
      format.html do
        @help_texts = @help_texts.page(params[:page]).per(@default_limit)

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
        @help_texts = HelpText.all.query(params[:query])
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
        @help_texts =
          @help_texts.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @help_texts.compact
      end
      format.js do
        @help_texts = @help_texts.page(params[:page]).per(@default_limit)
        render 'index.js.erb'
      end

      # -- index_formats_starts --
      format.xls { render xls: @help_texts }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @help_text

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

    @title = 'New Help Text'
  end

  def create
    @title = "Edit #{@help_text}"

    respond_to do |format|
      if @help_text.save
        format.html { redirect_to [@help_text] }

        format.json { render json: { 'record_id': @help_text&.id } }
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
    render partial: 'form' if request.xhr? && params[:single_show_edit]
  end

  def update
    @title = "Edit #{@help_text}"

    respond_to do |format|
      if @help_text.update(help_text_params)
        format.html do
          redirect_to [@help_text],
                      notice: 'Help Text was successfully updated.'
        end
      else
        format.html do
          @title = "Edit #{@help_text}"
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
    attributes =
      $redis.get("help_modal_store_#{current_user.id}")&.gsub('=>', ':')
    current_attributes = JSON.parse(attributes) unless attributes.blank?
    accepted_params = %w[width height left top pinned]
    saved_attributes =
      if attributes.present?
        current_attributes.merge!(
          params.permit(
            :active,
            { child_ids: [] },
            :content,
            :help_text_id,
            :name,
            :token,
            :alt_listaccepted_params
          )
        )
      else
        params.permit(
          :active,
          { child_ids: [] },
          :content,
          :help_text_id,
          :name,
          :token,
          :alt_listaccepted_params
        )
      end
    $redis.set("help_modal_store_#{current_user.id}", saved_attributes)
  end

  private

  def index_setup
    @allow_create = false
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
    ## nested model setup ends ##
  end

  def help_text_params
    params
      .require(:help_text)
      .permit(
        :active,
        { child_ids: [] },
        :content,
        :help_text_id,
        :name,
        :token,
        :alt_list
      )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
