##
# Controller for {Setting}
class Tempest::SettingsController < ApplicationController
  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :settings, :setting

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title = 'Settings'

    @settings = apply_scopes(@settings)
    respond_with(@settings) do |format|
      format.html do
        @settings = @settings.page(params[:page]).per(@default_limit)
        # index html group content starts here
        # index html group content ends here
        if params[:commit] == 'Clear'
          redirect_back(fallback_location: root_path)
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @settings = Setting.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @settings = @settings
                    .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @settings.compact
      end
      format.js do
        @settings = @settings.page(params[:page]).per(@default_limit)
        render 'index'
      end
      # -- index_formats_starts --
      format.xls do
        render xls: @settings
      end
      # -- index_formats_ends --
    end
  end

  def show
    @title = @setting

    return unless request.xhr?

    if params[:single_show_edit]
      render partial: 'show'
    else
      render partial: 'modal_show'
    end
  end

  def new
    @alt_list = params[:alt_list]

    @title = 'New Setting'
  end

  def create
    @title = "Edit #{@setting}"

    respond_to do |format|
      if @setting.save
        format.html do
          redirect_to edit_setting_path(@setting)
        end

        format.json do
          render json: { 'record_id': @setting&.id }
        end

      else
        format.html do
          @title = 'New Setting'
          render action: :new
        end
      end
    end
  end

  def edit
    @title = "Edit #{@setting}"
    render partial: 'form' if request.xhr? && params[:single_show_edit]
  end

  def update
    @title = "Edit #{@setting}"

    respond_to do |format|
      if @setting.update(setting_params)
        format.html do
          redirect_to edit_setting_path(@setting), notice: 'Setting was successfully updated.'
        end
      else
        format.html do
          @title = "Edit #{@setting}"
          render action: :edit
        end
      end
    end
  end

  def destroy
    destroy_common(@setting, settings_path)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = false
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

  def setting_params
    params.require(:setting).permit(
      :email_footer,
      :remove_email_footer,
      :email_header,
      :remove_email_header,
      :email_signature,
      :email_template_id,
      :sender_address,
      :alt_list
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
