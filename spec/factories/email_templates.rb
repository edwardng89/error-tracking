FactoryBot.define do
  factory :email_template do
    name { 'MyString' }
    sequence :token do |n|
      "token#{n}"
    end
  end
end
