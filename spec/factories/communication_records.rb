FactoryBot.define do
  factory :communication_record do
    body { "MyText" }
    communication_recordable_id { 1 }
    communication_recordable_type { "MyString" }
    from { "MyString" }
    received_at { "2021-04-20 15:28:39" }
    sent_at { "2021-04-20 15:28:39" }
    subject { "MyString" }
    to { "MyString" }
  end
end
