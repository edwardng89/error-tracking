FactoryBot.define do
  factory :worker do
    application_id { 1 }
    arguments { "MyString" }
    last_run { "2022-04-20 11:53:13" }
    name { "MyString" }
    next_run { "2022-04-20 11:53:13" }
    status { "MyString" }
  end
end
