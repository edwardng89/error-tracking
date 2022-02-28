##
# Controller for {HelpText}
class HelpTextsController < ApplicationController
  load_and_authorize_resource

  has_scope :by_status, as: :status, default: 'active'
  has_scope :in_order, as: :sort
  has_scope :top_level, type: :boolean, default: true

  decorates_assigned :help_texts, :help_text

  before_action { add_breadcrumb 'Help Index', help_texts_path }

  def index
    @help_texts = apply_scopes(@help_texts)
    render layout: false
  end

  def show
    unless @help_text.active
      redirect_to help_texts_path(
                    token_to_add: @help_text.token,
                    context: params[:context]
                  )
      return
    end

    if params[:context] == 'modal' && can?(:edit, @help_text) && request.xhr?
      render partial: 'show_form'
      return
    end
  end

  def new
    render layout: false
  end

  def create
    if @help_text.update_attributes(help_text_params)
      context = params[:context]
      if context == 'modal' || context == 'tree'
        head :ok
      else
        flash[:notice] = 'Help was successfully created.'
      end
    else
      if request.xhr? && params[:context] == 'tree'
        render partial: 'form', status: 422
      else
        render :new
      end
    end
  end

  def edit
    render layout: false
  end

  def update
    if @help_text.update_attributes(help_text_params)
      context = params[:context]
      if context == 'modal' || context == 'tree'
        head :ok
      else
        flash[:notice] = 'Help was successfully updated.'
        redirect_to [:admin, @help_text]
      end
    else
      if request.xhr? && params[:context] == 'tree'
        render partial: 'form', status: 422
      else
        render :edit
      end
    end
  end

  def destroy
    @help_text.destroy!
    flash[:notice] = 'Help successfully removed'
    redirect_to help_maintenance_index_path
  end

  ##
  # Saves help modal attributes such as help window dimensions, position and pinned status within
  # redis
  def save_help_modal_attributes
    attributes =
      $redis.get("help_modal_store_#{current_user.id}")&.gsub('=>', ':')
    current_attributes = JSON.parse(attributes) unless attributes.blank?
    accepted_params = %w[width height left top pinned]
    saved_attributes =
      if attributes.present?
        current_attributes.merge!(params.permit(accepted_params))
      else
        params.permit(accepted_params)
      end
    $redis.set("help_modal_store_#{current_user.id}", saved_attributes)
  end

  ##
  # When a record is queried it could be referred to by its token instead of its ID.
  # If this is the case, we redirect to the record using the ID.
  # If not, this is an opportunity for the user to create a record so we display a message.
  rescue_from ActiveRecord::RecordNotFound do |_exception|
    if HelpText.exists?(token: params[:id])
      help_text_id = HelpText.where(token: params[:id]).pluck(:id).first
      redirect_to help_text_path(help_text_id, context: params[:context])
    else
      flash.now[:error] = 'Help does not yet exist in this context.'
      redirect_to help_texts_path(
                    token_to_add: params[:id],
                    context: params[:context]
                  )
    end
  end

  private

  def help_text_params
    params
      .require(:help_text)
      .permit(:name, :token, :permission, :content, :active, :parent_id)
  end
end
