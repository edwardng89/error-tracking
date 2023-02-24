FactoryBot.define do
  factory :worker do
    application_id { 1 }
    arguments { 'MyString' }
    last_run { '2023-02-24 13:52:14' }
    name { 'MyString' }
    next_run { '2023-02-24 13:52:14' }
    status { 'MyString' }
  end
end
