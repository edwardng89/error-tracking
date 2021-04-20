class AttachEmailTemplateToMosaico < ActiveRecord::Migration[5.2]
  def change
add_reference :mosaico_projects, :email_template, index: true  end
end
