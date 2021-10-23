source 'https://rubygems.org'
# HTML code formatter (*.html, *.erb)
gem 'htmlbeautifier'
# Ruby code formatter (*.rb)
gem 'prettier'
gem 'sidekiq-scheduler'
gem 'ckeditor', '~> 4.2.0'
gem 'carrierwave'
gem 'fog-aws'
gem 'mini_magick'
gem 'dropzonejs-rails'
gem 'carrierwave'
gem 'fog-aws'
gem 'mini_magick'
gem 'mosaico', '~> 1.0', github: 'vidishaweddy/mosaico-rails', branch: 'master'
gem 'devise'
gem 'devise_invitable'
gem 'devise_zxcvbn'
gem 'cancancan'
gem 'classy_enum'
gem 'database_cleaner'
gem 'rspec-rails'
gem 'quick_edit', git: 'ssh://gerrit.mindvision.com.au/lib/mvi-admin/quick-edit'
gem 'factory_bot_rails'
gem 'simple_form'
gem 'nested_form'
gem 'has_scope'
gem 'faker'
gem 'activerecord-userstamp', github: 'lowjoel/activerecord-userstamp', branch: 'master'
gem 'paranoia', '~> 2.2'
gem 'sidekiq', '< 6.0'
gem 'jquery-turbolinks'
gem 'draper'
gem 'rails_sortable' #TODO situational
gem 'phonelib'
# gem 'fog-aws' # Was getting a duplicate in Elite
gem 'mvi_validators', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_validators'
gem 'spinjs-rails' #TODO change to CDN
gem 'momentjs-rails' #TODO change to CDN
gem 'crummy', github: 'blaknite/crummy', branch: 'master'

##
# allows for better handling of messages in validations
gem 'dynamic_form'

# Excel
gem 'axlsx', github: 'randym/axlsx', branch: 'master'

##
# pagination & styling
# Kaminari needs to be on this specific version as the new version ignores custom SQL fetch with grouping
# The result is Kaminari tries to compile the custom fetch and an error shows up
# due to missing id during grouping on main object
# EXAMPLE: id must appear in the GROUP BY clause or be used in an aggregate function on list with sub total
gem 'kaminari', '~> 1.1.0'
gem 'mvi_kaminari_ext', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_kaminari_extentions', branch: 'rails5'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'rails-controller-testing'
end

group :development do
  gem "letter_opener"
  gem 'xray-rails'
end

group :production, :preview do
  gem 'mvi_production', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_production', branch: 'rails-5'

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
# For memory profiling on html page
# FIXME: Set to version 1.1.x as the 2.0 causing stack level too deep on HTTP Request
gem 'rack-mini-profiler', '~> 1.1.0'

##
# For snippet overriding
gem 'deface'

##
# For redis related storage
gem 'redis'
gem 'redis-namespace'

# Use CoffeeScript for .coffee assets and views
gem 'coffee-rails', '~> 4.2'

# Used for accessing private S3 buckets
gem 'aws-sdk-s3'
gem 'client_side_validations-simple_form'
# To read config/application.yml for environment variables
gem 'figaro'
gem 'client_side_validations'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '2.6.5'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 5.2.4', '>= 5.2.4.4'
# Use postgresql as the database for Active Record
gem 'pg', '>= 0.18', '< 2.0'
# Use Puma as the app server
gem 'puma', '~> 3.11'
# Use SCSS for stylesheets
gem 'sass-rails', '~> 5.0'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# See https://github.com/rails/execjs#readme for more supported runtimes
# gem 'mini_racer', platforms: :ruby

# Use CoffeeScript for .coffee assets and views
gem 'coffee-rails', '~> 4.2'
# Turbolinks makes navigating your web application faster. Read more: https://github.com/turbolinks/turbolinks
gem 'turbolinks', '~> 5'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.5'
# Use Redis adapter to run Action Cable in production
# gem 'redis', '~> 4.0'
# Use ActiveModel has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Use ActiveStorage variant
# gem 'mini_magick', '~> 4.8'

# Use Capistrano for deployment
# gem 'capistrano-rails', group: :development

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.1.0', require: false

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'web-console', '>= 3.3.0'
  gem 'listen', '>= 3.0.5', '< 3.2'
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.0.0'
end


# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]

# gem 'mvi-tempest-builder', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_tempest_builder'
gem 'mvi-tempest-builder', path: '~/src/lib/mvi_tempest_builder'

gem 'curb'
