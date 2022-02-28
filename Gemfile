source 'https://rubygems.org'
# HTML code formatter (*.html, *.erb)
gem 'htmlbeautifier'
# Ruby code formatter (*.rb)
gem 'prettier'
gem 'sidekiq-scheduler'
gem 'dropzonejs-rails'
gem 'carrierwave'
gem 'fog-aws'
gem 'mini_magick'
gem 'mosaico', github: 'mindvision/mosaico-rails', branch: 'master'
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
gem 'userstamper', github: 'mindvision/userstamper'
gem 'paranoia'
gem 'sidekiq'
gem 'jquery-turbolinks'
gem 'draper'
gem 'rails_sortable' #TODO situational
gem 'phonelib'
# gem 'fog-aws' # Was getting a duplicate in Elite
gem 'mvi_validators', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_validators'
gem 'spinjs-rails' #TODO change to CDN
gem 'momentjs-rails' #TODO change to CDN
gem 'country_select'

# used for breadcrumbs in replacement of crummy
gem "breadcrumbs_on_rails"

# Excel
gem 'axlsx', github: 'randym/axlsx', branch: 'master'

gem 'kaminari'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'rails-controller-testing'
end

group :development do
  gem "letter_opener"
  gem "xray-rails", git: "https://github.com/brentd/xray-rails.git", branch: "bugs/ruby-3.0.0"
end

gem 'rack-mini-profiler', '~> 2.0'

group :production, :preview do
  gem 'mvi_production', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_production', branch: 'rails-6'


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
gem 'client_side_validations-simple_form'
# To read config/application.yml for environment variables
gem 'figaro'
gem 'client_side_validations'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.0.1'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 6'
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

gem 'mvi-tempest-builder', git: 'ssh://gerrit.mindvision.com.au/lib/mvi_tempest_builder'

gem 'curb'