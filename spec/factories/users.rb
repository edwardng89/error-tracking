FactoryBot.define do
  factory :user do
              sequence :email do |n|
                "person#{n}@example.com"
              end
              password { '*Azhwaagkb12142521' }
    first_name { "MyString" }
    last_name { "MyString" }
role { "super_user" }
  end
end
