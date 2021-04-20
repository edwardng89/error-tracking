##
# Controller for {CommunicationRecord}
class CommunicationRecordsController < ApplicationController
  decorates_assigned :communication_records, :communication_record

  has_scope :reverse_order, type: :boolean
  load_and_authorize_resource
  respond_to :html
  has_scope :query

  def index
    index_setup
    @title = 'Communication Records'

    @communication_records = apply_scopes(@communication_records)
    respond_with(@communication_records) do |format|
      format.html do
        @communication_records =
          @communication_records.page(params[:page]).per(@default_limit)
        # index html group content starts here
        # index html group content ends here
        render partial: 'table' if request.xhr?
      end
      format.json do
        unless params[:text_output].to_s.include?('select2-code-identifier')
          return nil
        end
        @communication_records = CommunicationRecord.all.query(params[:query])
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
        @communication_records =
          @communication_records.map do |obj|
            { 'id': obj.id, 'text': obj&.decorate&.send(identifier) }
          end
        render json: @communication_records.compact
      end
      # -- index_formats_starts --
      format.xls { render xls: @communication_records }
      # -- index_formats_ends --
    end
  end

  def show
    @title = @communication_record

    if request.xhr?
      if params[:single_show_edit]
        render partial: 'show'
      else
        render partial: 'modal_show'
      end
    end
  end

  def new
    @title = 'New Communication Record'
  end

  def create
    @title = "Edit #{@communication_record}"

    respond_to do |format|
      if @communication_record.save(communication_record_params)
        format.html do
          redirect_to [@communication_record],
                      notice: 'Communication Record was successfully created.'
        end
      else
        format.html do
          @title = 'New Communication Record'
          render action: :new
        end
      end
    end
  end

  def edit
    @title = "Edit #{@communication_record}"
    render partial: 'form' if request.xhr? && params[:single_show_edit]
  end

  def update
    @title = "Edit #{@communication_record}"

    respond_to do |format|
      if @communication_record.update(communication_record_params)
        format.html do
          redirect_to [@communication_record],
                      notice: 'Communication Record was successfully updated.'
        end
      else
        format.html do
          @title = "Edit #{@communication_record}"
          render action: :edit
        end
      end
    end
  end

  def destroy
    destroy_common(@communication_record)
  end

  # -- custom_actions_starts --
  # -- custom_actions_ends --

  private

  def index_setup
    @allow_create = false
    @row_limit = 25
    records_per_page(@row_limit)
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

  def communication_record_params
    params.require(:communication_record).permit(
      :body,
      :communication_recordable_id,
      :communication_recordable_type,
      :from,
      :received_at,
      :sent_at,
      :subject,
      :to
    )
  end

  # -- private_actions_starts --
  # -- private_actions_ends --
end
