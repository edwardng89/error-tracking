##
# Controller for {EmailTemplate}
class Tempest::EmailTemplatesController < ApplicationController
  # -- additional_custom_code_start --
  # -- additional_custom_code_end --
  has_scope :in_order, as: :sort, allow_blank: true, default:             lambda { |controller|
    sort_key = "order_#{controller.action_name}"
    if EmailTemplate.respond_to?(:valid_sort_option?) && EmailTemplate.valid_sort_option?(sort_key)
      sort_key
    else
      'sort_order'
    end
  }

  has_scope :reverse_order, type: :boolean

  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :email_templates, :email_template

  # filter_scopes_start_here
  # filter_scopes_end_here

  def index
    index_setup
    @title ||= 'Email Templates'

    @email_templates = apply_scopes(@email_templates)
    respond_with(@email_templates) do |format|
      # index html group content starts here
      # index html group content ends here

      format.html do
        @email_templates = @email_templates.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:email_templates])
        elsif request.xhr?
          render partial: 'table'
        end
      end
      format.json do
        return nil unless params[:text_output].to_s.include?('select2-code-identifier')

        @email_templates = EmailTemplate.all.query(params[:query])
        text_output = if params[:text_output].to_s.include?('delete') ||
                         params[:text_output].to_s.include?('destroy')
                        'to_s'
                      else
                        params[:text_output].to_s.gsub('select2-code-identifier', '')
                      end
        identifier = text_output.presence || 'to_s'
        @email_templates = @email_templates
                           .map { |obj| { 'id': obj.id, 'text': obj&.decorate&.send(identifier) } }
        render json: @email_templates.compact
      end
      format.js do
        @email_templates = @email_templates.page(params[:page]).per(@default_limit)
        if params[:commit] == 'Clear'
          redirect_to polymorphic_path([:email_templates])
        else
          render 'index'
        end
      end
      # -- index_formats_starts --

      format.xls do
        render xls: @email_templates
      end

      # -- index_formats_ends --
    end
  end

  ##
  # Renders the edit screen instead of the show view to prevent rendering issues.
  # The edit view already includes user permission checks.
  def show
    @title = "View #{@email_template}"

    render :edit
  end

  def new
    @alt_list = params[:alt_list]
    @alternate_form = params[:alternate_form]

    @title = 'New Email Template'
    return unless request.xhr?

    if @alternate_form.present?
      render partial: "#{@alternate_form}_quick_edit_form"
    else
      render partial: 'quick_edit_form'
    end
  end

  def create
    @alt_list = email_template_params[:alt_list]
    @alternate_form = email_template_params[:alternate_form]

    respond_to do |format|
      if @email_template.save
        @title = "Edit #{@email_template}"
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'email_template'
            render partial: row_partial, locals: { "#{row_partial}": email_template },
                   status: 200
          else

            redirect_to edit_email_template_path(@email_template, alternate_form: @alternate_form)

          end
        end
        format.json do
          render json: { 'record_id': @email_template&.id }
        end
      else
        @title = 'New Email Template'
        format.html do
          if request.xhr?
            form_file = @alternate_form.present? ? "#{@alternate_form}_quick_edit_form" : 'quick_edit_form'
            render partial: form_file, status: 422
          else
            render action: :new
          end
        end

        format.json do
          render json: { 'record_id': @email_template&.id }
        end

      end
    end
  end

  def edit
    @title = "Edit #{@email_template}"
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
    @alt_list = email_template_params[:alt_list]
    @alternate_form = email_template_params[:alternate_form]

    @title = "Edit #{@email_template}"

    respond_to do |format|
      if @email_template.update(email_template_params)
        format.html do
          if request.xhr?
            row_partial = @alt_list.present? ? @alt_list : 'email_template'
            render partial: row_partial, locals: { "#{row_partial}": email_template },
                   status: 200
          else

            redirect_to edit_email_template_path(@email_template, alternate_form: @alternate_form),
                        notice: 'Email Template was successfully updated.'

          end
        end

        format.json do
          render json: { 'record_id': @email_template&.id }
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
        format.json { render json: @email_template.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroy_common(@email_template, email_templates_path)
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
    @icon = ''
    @show_buttons = @pdf_button || @copy_button || @csv_button || @xls_button || @print_button

    ## nested model setup starts ##
    ## nested model setup ends ##
  end

  def email_template_params
    full_attributes = %i[
      active
      content
      description
      from_email
      name
      sort_order
      subject
      template_type
      token
      alt_list
      alternate_form
    ]

    params.require(:email_template)
          .permit(*strong_accessible_params(@email_template,
                                            EmailTemplate,
                                            full_attributes))
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
