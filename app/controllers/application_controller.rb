class ApplicationController < ActionController::Base
  include LabelHelper
  include ApplicationHelper

  protect_from_forgery with: :exception, prepend: true # with: anything will do, note `prepend: true`!
  check_authorization unless: :devise_controller?

  skip_authorization_check only: %i[cleanup_dropzone_upload destroy_uploads action_modal]

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :create_settings

  ##
  # Adds the current user into the payload for lograge output in greylog
  # @return [Hash]
  def append_info_to_payload(payload)
    return unless Rails.env.production?

    super
    payload[:uid] = current_user.id if current_user.present?
    payload[:current_user] = current_user.to_s if current_user.present?
    payload[:parameters] = request.filtered_parameters if request.filtered_parameters.present?
  end

  ##
  # create_settings when none exist
  def create_settings
    return unless can?(:manage, Setting)

    Setting.create if Setting.all.first.nil?
  end

  before_action :set_help_token

  before_action do
    @quick_edit = true
  end

  before_action do
    @presigner = Aws::S3::Presigner.new if ENV['AWS_REGION'].present?
  end

  before_action do
    Rack::MiniProfiler.authorize_request if current_user && can?(:manage, :all)
  end

  # NOTE: Uncomment this if mvi deployment is used
  # Set the last_accessed for auto shutdown tracking
  # before_action do
  #   MviDeployment::System.set_last_accessed if Rails.env.production?
  # end

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_url, alert: exception.message
  end

  before_action :set_base_crumb, :set_controller_crumb, unless: :devise_controller?

  def destroy_common(record, path = nil)
    if record.destroy
      success_text = "#{record.class.model_name.human} was successfully removed."
      if path.present? && !request.xhr?
        flash[:notice] = success_text
        redirect_to path
      else
        render json: ['notice', success_text], status: :ok
      end
    elsif path.present? && !request.xhr?
      flash[:error] = record.errors
      redirect_to path
    else
      render json: { 'error': record.errors }, status: :unprocessable_entity
    end
  end

  ##
  # Deletes dropzone uploads
  def cleanup_dropzone_upload
    associated_class = params['attribute_param'].scan(/\[(.*)\]/).flatten.first.gsub('_attributes', '')

    records =
      params['class_name'].titleize.tr(' ', '').constantize
                          .find_by(id: params['record_id'])
                          .send(associated_class)
                          .map do |a|
        next unless a.file.identifier ==
                    (
                        params['record_name'].gsub(' ', '_') &&
                          a.created_at.to_date == Date.current
                      )

        { id: a.id, name: a.file.identifier }
      end
    records = records.reject(&:nil?)

    success = Attachment.find(records.last[:id]).destroy
    render json: { success: success }
  end

  ##
  # deletes the uploaded file though dropzone & clears the display
  def destroy_uploads
    @file_id = params['file_id']
    params['record_class'].constantize.find_by(id: @file_id).destroy
    respond_to do |format|
      format.js { render template: '/application/destroy_uploads' }
    end
  end

  private

  ##
  # Set the current help token based on the action name and grab associated attributes such as help
  # window dimensions, position and pinned status
  def set_help_token
    return unless current_user.present?

    @help_token = "#{controller_name}_#{action_name.sub(/new|create|update/, 'edit')}"
    attributes = $redis.get("help_modal_store_#{current_user.id}")&.gsub('=>', ':')
    @help_modal_attributes = attributes.present? ? JSON.parse(attributes) : []
  end

  ##
  # Set a store for a controller action
  # @param store_name (String)
  def fetch_store(store_name, extra_ignored_params = nil)
    if params[:commit] == 'Clear'
      $redis.set(store_name, {}.to_json)
    else
      action_cache = $redis.get(store_name)

      if action_cache.present?
        action_cache = JSON.parse($redis.get(store_name).gsub('=>', ':'))
        params.merge!(action_cache.merge!(params.dup.to_unsafe_h))
      end
      params[:page] = 1 if params[:page].blank?
      ignored_params = %w[controller action sort query format page]
      ignored_params += extra_ignored_params if extra_ignored_params.present?
      saved_params =
        params.dup.to_unsafe_h.delete_if { |k, _v| ignored_params.include? k }
      $redis.set(store_name, saved_params.to_json)
    end
  end

  # There is always a Home crumb
  # FIXME: Need control over this in Tempest as it may be referred to as Home or Dashboard or something else
  def set_base_crumb
    add_breadcrumb controller_label('dashboard'), '/admin'
  end

  # If the controller has an index action, we can automagically generate a crumb
  def set_controller_crumb
    if controller_name != 'home' and respond_to?("#{controller_name}_index_path")
      add_breadcrumb controller_label, send("#{controller_name}_index_path")
    elsif controller_name != 'home' and respond_to?("#{controller_name}_path")
      add_breadcrumb controller_label, send("#{controller_name}_path")
    end
  end

  # CRUD actions have standard crumbs that we can magic into existance
  def self.crud_crumbs(actions = [])
    actions.each do |crud_action|
      crumb_method = "crumb_for_#{crud_action}".to_sym

      before_action crumb_method, only: [crud_action.to_sym]
    end
  end

  def crumb_for_index
    name = controller_name.humanize.titleize.pluralize
    add_breadcrumb "All #{name}"
  end

  def crumb_for_new
    name = controller_name.humanize.titleize.singularize
    add_breadcrumb "New #{name}"
  end

  def crumb_for_edit
    object = send(controller_name.singularize)
    add_breadcrumb "Edit #{object.name}"
  end

  def crumb_for_show
    object = send(controller_name.singularize)
    add_breadcrumb "#{object.name}"
  end

  ##
  # method to return accessible url to private files within s3
  # @param key[String]
  # @return [String]
  def s3_url(key)
    @presigner.presigned_url(:get_object, bucket: ENV['S3_BUCKET'], key: key,
                                          expires_in: 60.minute.to_i).to_s
  end

  ##
  # Renders the content of the action button modal before opening it
  def action_modal
    @source_model = params[:source_model]

    respond_to do |format|
      format.js { render template: '/application/action_modal' }
    end
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[first_name last_name email password
                                                         password_confirmation role])
  end
end
