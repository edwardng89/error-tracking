class UserDecorator < ApplicationDecorator
  delegate_all
  # Methods Start
  # Methods End

  ##
  # @return [Hash] A hash of data we want in the XLSX export
  def as_xls
    {
      # Columns Start
      first_name: first_name,
            created: created,
      created_at: created_at,
      creator: creator,
      deleter: deleter,
      email: email,
      last_name: last_name,
      password: password,
      role: role,
      updated: updated,
      updated_at: updated_at,
      updater: updater,
# Columns End
    }
  end

end
