##
# Controller for Email Template
class EmailTemplatesController < ApplicationController
  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource

  has_scope :in_order, as: :sort, allow_blank: true, default: 'sort_order'
  has_scope :filter_search, as: :search
  has_scope :filter_active, as: :active_status, default: 'true'
  respond_to :html

  def index
    @title = 'Email Templates'

    @email_templates = apply_scopes(@email_templates)
    index_setup
    respond_with(@email_templates) do |format|
      format.html do
        @email_templates =
          @email_templates.page(params[:page]).per(@default_limit)
        render partial: 'table' if request.xhr?
      end
    end
  end

  def show
    if @email_template.template_type == 'template_editor'
      if @email_template.mosaico_project
        redirect_to Mosaico.project_path(@email_template.mosaico_project)
      else
        redirect_to Mosaico.new_project_path(
                      template_name: 'versafix-1',
                      email_template_id: @email_template.id
                    )
      end
    else
      @title = @email_template
      render partial: 'show' if request.xhr?
    end
  end

  def new
    @title = 'New Email Template'
    render partial: 'quick_edit_form' if request.xhr?
  end

  def create
    @title = "Edit #{@email_template}"

    respond_to do |format|
      if @email_template.save(email_template_params)
        format.html do
          if request.xhr?
            render js:
                     "window.location.href = '#{
                       url_for [:edit, @email_template]
                     }';"
          else
            redirect_to edit_polymorphic_path([@email_template])
          end
        end
      else
        format.html do
          if request.xhr?
            render partial: 'quick_edit_form', status: 422
          else
            @title = 'New Email Template'
            render action: :new
          end
        end
      end
    end
  end

  def edit
    if request.xhr?
      render partial: 'quick_edit_form'
    else
      @title = "Edit #{@email_template}"
    end
  end

  def update
    @title = "Edit #{@email_template}"

    respond_to do |format|
      if @email_template.update(email_template_params)
        format.html { render action: :show }
      else
        format.html do
          @title = "Edit #{@email_template}"
          render action: :edit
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
    if params[:email_addresses].present?
      email_addresses = params[:email_addresses].split(',')
    end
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

    if @email_template.template_type == 'simple_editor'
      flash[:notice] = 'You are now editing the copy of the email template'
    end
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
    records_per_page(@row_limit)
    @allow_filter = false
    @pdf_button = false
    @copy_button = false
    @csv_button = false
    @xls_button = false
    @print_button = false
    @main_list_screen = true
    @icon = ''
    @show_buttons =
      @pdf_button || @copy_button || @csv_button || @xls_button || @print_button
  end

  def email_template_params
    params.require(:email_template).permit(
      :name,
      :content,
      :active,
      :token,
      :from_email,
      :template_type
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
