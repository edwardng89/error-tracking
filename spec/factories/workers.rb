FactoryBot.define do
  factory :worker do
    application_id { 1 }
    arguments { "MyString" }
    last_run { "2022-02-28 16:43:13" }
    name { "MyString" }
    next_run { "2022-02-28 16:43:13" }
    status { "MyString" }
  end
end
