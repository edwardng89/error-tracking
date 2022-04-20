##
# Controller for the Private AWS Image EmailFooters
class Tempest::EmailFootersController < ApplicationController

  def show
    if can?(:view_email_footer)
      image_type = params[:type]
      @image = Setting.find(params[:id]).email_footer
      data = open(@image.url(image_type&.to_sym))
      send_data data.read
    end
  end
end
