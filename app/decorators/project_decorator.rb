class ProjectDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      'Customer Email' => customer_mail,
      'Leader Email' => leader_mail
      # Columns End
    }
  end
end
