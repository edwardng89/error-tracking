FactoryBot.define do
  factory :user do
    sequence :email do |n|
      "user#{n}@example.com"
    end
    password { 'Rand*mPa$$w0rd12345' }
    first_name { 'MyString' }
    role { 'super_user' }
  end
end
