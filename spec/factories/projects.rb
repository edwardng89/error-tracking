FactoryBot.define do
  factory :project do
    active { false }
    application_hash { 'MyString' }
    issue_email_last_sent_at { '2023-03-03 17:25:05' }
    name { 'MyString' }

    server_status { 'online' }
    sidekiq_hash { 'MyString' }

    sidekiq_status { 'stopped' }
    status_url { 'MyString' }
    watchdog_token { 'MyString' }
  end
end
