FactoryBot.define do
  factory :application do
    name { "MyString" }
   
sidekiq_status { "started" }
    watchdog_token { "MyString" }
  end
end
