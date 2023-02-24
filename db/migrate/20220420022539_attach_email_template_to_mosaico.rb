class AttachEmailTemplateToMosaico < ActiveRecord::Migration[6.1]
  def change
    add_reference :mosaico_projects, :email_template, index: true
  end
end
