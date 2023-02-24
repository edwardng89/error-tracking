##
# Controller for the Private AWS Image EmailHeaders
class Tempest::EmailHeadersController < ApplicationController
  def show
    @setting = Setting.find(params[:id])
    return unless authorize!(:view_email_header, @setting)

    image_type = params[:type]
    @image = @setting.email_header
    data = URI.open(@image.url(image_type&.to_sym))
    send_data data.read
  end
end
