FactoryBot.define do
  factory :project do
    active { false }
    name { 'MyString' }

    server_status { 'online' }

    sidekiq_status { 'stopped' }
    status_url { 'MyString' }
    watchdog_token { 'MyString' }
  end
end
