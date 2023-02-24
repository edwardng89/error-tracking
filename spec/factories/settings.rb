FactoryBot.define do
  factory :setting do
    email_footer { 'MyString' }
    email_header { 'MyString' }
    email_signature { 'MyText' }
    email_template_id { 1 }
    sender_address { 'MyString' }
  end
end
