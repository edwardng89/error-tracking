FactoryBot.define do
  factory :project do
    active { false }
    name { "MyString" }
   
sidekiq_status { "started" }
    status_url { "MyString" }
    watchdog_token { "MyString" }
  end
end
