FactoryBot.define do
  factory :help_text do
    active { false }
    content { "MyText" }
    help_text_id { 1 }
    name { "MyString" }
                     sequence :token do |n|
                    "person#{n}"
                  end

  end
end
