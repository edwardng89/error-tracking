FactoryBot.define do
  factory :worker do
    application_id { 1 }
    arguments { 'MyString' }
    last_run { '2023-03-03 17:25:10' }
    name { 'MyString' }
    next_run { '2023-03-03 17:25:10' }
    status { 'MyString' }
  end
end
