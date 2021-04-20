##
# Need to override the whole thing as decorator seems to get confused
module Mosaico
  # a project is created from a mosaico template
  class Project < ActiveRecord::Base
    belongs_to :email_template
    def template
      @template ||= Mosaico.find_template(template_name)
    end

    def template=(new_template)
      template_name = new_template.name
      @template = new_template
    end
  end
end
