FactoryBot.define do
  factory :email_template do
    active { false }
    content { "MyText" }
    description { "MyText" }
    from_email { "MyString" }
    name { "MyString" }
    sort_order { 1 }
    subject { "MyString" }
    template_type { "MyString" }
                     sequence :token do |n|
                    "person#{n}"
                  end

  end
end
