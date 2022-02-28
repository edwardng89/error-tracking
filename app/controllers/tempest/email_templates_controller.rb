##
# Controller for {EmailTemplate}
class Tempest::EmailTemplatesController < ApplicationController
  decorates_assigned :email_templates, :email_template

  has_scope :in_order, as: :sort, allow_blank: true, default: 'sort_order'
  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  decorates_assigned :email_templates, :email_template

  def index
    index_setup
    @title = 'Email Templates'

    @email_templates = apply_scopes(@email_templates)
    respond_with(@email_templates) do |format|
      format.html do
        @email_templates =
          @email_templates.page(params[:page]).per(@default_limit)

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
        @email_templates = EmailTemplate.all.query(params[:query])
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
        @email_templates =
          @email_templates.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @email_templates.compact
      end
      format.js do
        @email_templates =
          @email_templates.page(params[:page]).per(@default_limit)
        render 'index.js.erb'
      end

      # -- index_formats_starts --
      format.xls { render xls: @email_templates }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @email_template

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

    @title = 'New Email Template'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@email_template}"

    respond_to do |format|
      if @email_template.save
        format.html do
          if request.xhr?
            row_partial =
              if email_template_params[:alt_list].present?
                email_template_params[:alt_list]
              else
                'email_template'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @email_template
                   },
                   status: 200
          else
            redirect_to [@email_template]
          end
        end
        format.json { render json: { 'record_id': @email_template&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Email Template'
            render action: :new
          end
        end

        format.json { render json: { 'record_id': @email_template&.id } }
      end
    end
  end

  def edit
    @title = "Edit #{@email_template}"
    @alt_list = params[:alt_list]
    if request.xhr?
      if params[:single_show_edit]
        render partial: 'form'
      else
        render partial: 'quick_edit_form'
      end
    end
  end

  def update
    @title = "Edit #{@email_template}"

    respond_to do |format|
      if @email_template.update(email_template_params)
        format.html do
          if request.xhr?
            row_partial =
              if email_template_params[:alt_list].present?
                email_template_params[:alt_list]
              else
                'email_template'
              end
            render partial: row_partial,
                   locals: {
                     "#{row_partial}": @email_template
                   },
                   status: 200
          else
            redirect_to [@email_template],
                        notice: 'Email Template was successfully updated.'
          end
        end

        format.json { render json: { 'record_id': @email_template&.id } }
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = "Edit #{@email_template}"
            render action: :edit
          end
        end
        format.json do
          render json: @email_template.errors, status: :unprocessable_entity
        end
      end
    end
  end

  def destroy
    destroy_common(@email_template, email_templates_path)
  end

  # -- custom_actions_starts --
  ##
  # Send individual test email using template
  def send_individual
    email_addresses = params[:email_addresses].split(',') if params[
      :email_addresses
    ].present?
    valid_chars = "[a-z0-9!#\$%&'*+\/=?^_`{|}~-]"
    email_regex = /^#{valid_chars}+(?:\.#{
      valid_chars
    }+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$/i

    sent_addresses = []
    if email_addresses.present?
      email_addresses.each do |address|
        address = address.gsub(' ', '')
        if address.match(email_regex).present?
          sent_addresses.push(address)
          TestEmailMailer.test_email(
            @email_template.id,
            params[:subject].presence || @email_template.subject,
            address
          ).deliver
        end
      end
      failed_to_send =
        email_addresses.reject { |e| sent_addresses.include?(e.gsub(' ', '')) }
      flash[:notice] =
        "Email was sent to #{sent_addresses.join(', ')} #{
          if failed_to_send.any?
            'failed to send to' << failed_to_send.join(', ')
          end
        }"
    else
      flash[:notice] =
        'Email failed to send, no valid addresses to send this email to'
    end
    redirect_to email_template_path(@email_template)
  end

  ##
  # Creates a copy of an email template
  def copy_template
    new_template = @email_template.dup
    new_template.name = 'Copy of ' + @email_template.name
    new_template.token = nil
    new_template.save!

    if @email_template.mosaico_project.present?
      content = @email_template.mosaico_project.dup
      content.email_template_id = new_template.id
      content.save!
    end

    flash[:notice] =
      'You are now editing the copy of the email template' if @email_template
      .template_type == 'simple_editor'
    redirect_to edit_email_template_path(new_template)
  end

  ##
  # Access the editor for mosaico templates
  def mosaico_editor
    if @email_template.mosaico_project
      redirect_to Mosaico.project_path(@email_template.mosaico_project)
    else
      redirect_to Mosaico.new_project_path(
                    template_name: 'versafix-1',
                    email_template_id: @email_template.id
                  )
    end
  end

  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = true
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

  def email_template_params
    params
      .require(:email_template)
      .permit(
        :active,
        :content,
        :description,
        :from_email,
        :name,
        :sort_order,
        :subject,
        :template_type,
        :token,
        :alt_list
      )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
