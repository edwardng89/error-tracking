source 'https://rubygems.org'
gem 'cancancan', '~> 3.5.0'
gem 'classy_enum'
gem 'database_cleaner'
gem 'devise'
gem 'devise_invitable'
gem 'devise_zxcvbn'
gem 'draper'
gem 'dropzonejs-rails'
gem 'factory_bot_rails', '~> 6.2.0'
gem 'faker'
gem 'fog-aws'
gem 'froala-editor-sdk', github: 'mindvision/wysiwyg-editor-ruby-sdk', branch: 'master'
gem 'has_scope'
gem 'jquery-turbolinks'
gem 'mini_magick'
gem 'mosaico', github: 'mindvision/mosaico-rails', branch: 'master'
gem 'nested_form'
gem 'paranoia'
gem 'phonelib'
gem 'quick_edit', git: 'ssh://gerrit.mindvision.com.au/lib/mvi-admin/quick-edit'
gem 'rails_sortable' # TODO: situational
gem 'rspec-rails'
gem 'sidekiq', '< 7'
gem 'simple_form'
gem 'userstamper', github: 'mindvision/userstamper'
# gem 'fog-aws' # Was getting a duplicate in Elite
gem 'awesome_nested_set'
gem 'country_select'
gem 'momentjs-rails' # TODO: change to CDN
gem 'mvi_validators', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_validators'
gem 'spinjs-rails' # TODO: change to CDN

# used for breadcrumbs in replacement of crummy
gem 'breadcrumbs_on_rails'

# Excel
gem 'axlsx', github: 'randym/axlsx', branch: 'master'

gem 'kaminari'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'rack-mini-profiler', '~> 2.0'
  gem 'rails-controller-testing'

  # Help limit n+1 in development and testing
  # If we get false positives switch to Prosopite which handles false postives better but isn't as descriptive
  gem 'bullet' # rails g bullet:install
  # gem 'prosopite'
  # gem 'pg_query'
end

group :development do
  gem 'letter_opener'
  gem 'xray-rails', git: 'https://github.com/brentd/xray-rails.git', branch: 'bugs/ruby-3.0.0'
end

group :production, :preview do
  gem 'mvi_production', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_production', branch: 'rails-6'

  gem 'rack-mini-profiler', '~> 2.0'

  # Graylog for production server logs
  gem 'gelf'
  gem 'lograge'
end

gem 'ruby-progressbar'

##
# Required for boolean label handling
gem 'human_attributes', git: 'https://github.com/mindvision/human_attributes.git', branch: 'master'

##
# For inline editing
gem 'bootstrap-editable-rails'

##
# For snippet overriding
gem 'deface'

##
# For redis related storage
gem 'redis'
gem 'redis-namespace'

# Use CoffeeScript for .coffee assets and views
gem 'coffee-rails'

# Used for accessing private S3 buckets
gem 'aws-sdk-s3'

# Restrict Sprockets version until ready to change over to webpacker for rails 6
gem 'sprockets', '< 4'

# For emails tokens used within the letter templates
gem 'liquid'

# Used for image/file uploading
gem 'carrierwave'

gem 'net-smtp', require: false

# HTML code formatters
gem 'htmlbeautifier'
gem 'rubocop'
gem 'rubocop-rails', require: false

# Needed for seeds
gem 'faraday'
gem 'roo'

# Methods to define a calendar
gem 'simple_calendar'

# Code Editor Syntax Highlighting
gem 'ace-rails-ap'

# For watchdog
gem 'listen'

# API Gems
# FIXME update builder build_gemfile method to handle what gems to include based on project settings
gem 'active_model_serializers'
gem 'rswag'

gem 'client_side_validations-simple_form'
gem 'sidekiq-scheduler'
# To read config/application.yml for environment variables
gem 'client_side_validations'
gem 'figaro', git: 'https://github.com/ffdd/figaro.git', branch: 'main'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.2.2'

gem 'observer'
gem 'benchmark'
gem 'mutex_m'

gem 'airbrake'
gem 'dotenv-rails', groups: [:development, :test]

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails', branch: 'main'
gem 'rails', '~> 6.1.4', '>= 6.1.4.6'
# Use postgresql as the database for Active Record
gem 'pg', '~> 1.1'
# Use Puma as the app server
gem 'puma', '~> 5.0'
# Use SCSS for stylesheets
gem 'sass-rails', '>= 6'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# See https://github.com/rails/execjs#readme for more supported runtimes
# gem 'mini_racer', platforms: :ruby

# Turbolinks makes navigating your web application faster. Read more: https://github.com/turbolinks/turbolinks
gem 'turbolinks', '~> 5'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.7'
# Use Redis adapter to run Action Cable in production
# gem 'redis', '~> 4.0'
# Use ActiveModel has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Use ActiveStorage variant
# gem 'mini_magick', '~> 4.8'

# Use Capistrano for deployment
# gem 'capistrano-rails', group: :development

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.4.4', require: false

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', platforms: %i[mri mingw x64_mingw]
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'web-console', '>= 4.1.0'
  # Display performance information such as SQL time and flame graphs for each request in your browser.
  # Can be configured to work on production as well see: https://github.com/MiniProfiler/rack-mini-profiler/blob/master/README.md
  gem 'rack-mini-profiler', '~> 2.0'
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.0.0'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]

gem 'mvi-tempest-builder', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_tempest_builder'

gem 'curb'
