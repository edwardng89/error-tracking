FactoryBot.define do
  factory :help_text do
    active { false }
    content { "MyText" }
    help_text 
    name { "MyString" }
                     sequence :token do |n|
                    "person#{n}"
                  end

  end
end
