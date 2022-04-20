FactoryBot.define do
  factory :project do
    active { false }
    name { "MyString" }
   
sidekiq_status { "running" }
    status_url { "MyString" }
    watchdog_token { "MyString" }
  end
end
