FactoryBot.define do
  factory :worker do
    application 
    applications_id { 1 }
    arguments { "MyString" }
    last_run { "2021-04-20 15:28:41" }
    name { "MyString" }
    next_run { "2021-04-20 15:28:41" }
    status { "MyString" }
  end
end
