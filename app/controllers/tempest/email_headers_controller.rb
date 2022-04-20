##
# Controller for the Private AWS Image EmailHeaders
class Tempest::EmailHeadersController < ApplicationController

  def show
    if can?(:view_email_header)
      image_type = params[:type]
      @image = Setting.find(params[:id]).email_header
      data = open(@image.url(image_type&.to_sym))
      send_data data.read
    end
  end
end
