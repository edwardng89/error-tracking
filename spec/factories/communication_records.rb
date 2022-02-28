FactoryBot.define do
  factory :communication_record do
    body { "MyText" }
    communication_recordable_id { 1 }
    communication_recordable_type { "MyString" }
    from { "MyString" }
    received_at { "2022-02-28 16:42:59" }
    sent_at { "2022-02-28 16:42:59" }
    subject { "MyString" }
    to { "MyString" }
  end
end
