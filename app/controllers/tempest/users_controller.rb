##
# Controller for {User}
class Tempest::UsersController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true, default:             lambda { |controller|
    sort_key = "order_#{controller.action_name}"
    if User.respond_to?(:valid_sort_option?) && User.valid_sort_option?(sort_key)
      sort_key
    else
      'first_name'
    end
  }

  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :users, :user

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Users'

    @users = apply_scopes(@users)
    respond_with(@users) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @users = @users.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:users])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @users = User.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @users = @users
                 .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @users.compact
      end
      format.js do
        @users = @users.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:users])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @users
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@user}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New User'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = user_params[:alt_list]
    @alternate_form = user_params[:alternate_form]

    respond_to do |format|
      @user.skip_password_validation = true
      if @user.save
        @user.invite!(current_user)
        @title = "Edit #{@user}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'user'
            render partial: row_partial, locals: { "#{row_partial}": user },
                   status: 200
          else

            redirect_to edit_user_path(@user, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @user&.id }
        end
      else
        @title = 'New User'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @user&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@user}"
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
    @alt_list = user_params[:alt_list]
    @alternate_form = user_params[:alternate_form]

    @title = "Edit #{@user}"

    respond_to do |format|
      if @user.update(user_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'user'
            render partial: row_partial, locals: { "#{row_partial}": user },
                   status: 200
          else

            redirect_to edit_user_path(@user, alternate_form: @alternate_form), notice: 'User was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @user&.id }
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
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@user, users_path)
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
    @icon = 'user'
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def user_params
    full_attributes = [
      { application_error_ids: [] },
      :email,
      { error_review_ids: [] },
      :first_name,
      :last_name,
      :password,
      :role,
      :alt_list,
      :alternate_form
    ]

    params.require(:user)
          .permit(*strong_accessible_params(@user,
                                            User,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
