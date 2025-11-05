# frozen_string_literal: true

require 'rails_helper'

describe ApplicationController, type: :controller do
  # No render_views here because we don't have views defined for dummy controller

  controller do
    skip_authorization_check
    # Defining a dummy action for an anonymous controller which inherits from the described class.
    def index
      puts controller_name
    end
  end
end
