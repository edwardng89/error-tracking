##
# Controller for the Private AWS Image EmailFooters
class Tempest::EmailFootersController < ApplicationController
  def show
    @setting = Setting.find(params[:id])
    return unless authorize!(:view_email_footer, @setting)

    image_type = params[:type]
    @image = @setting.email_footer
    data = URI.open(@image.url(image_type&.to_sym))
    send_data data.read
  end
end
