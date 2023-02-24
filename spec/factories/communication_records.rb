FactoryBot.define do
  factory :communication_record do
    body { 'MyText' }
    communication_recordable_id { 1 }
    communication_recordable_type { 'MyString' }
    from { 'MyString' }
    received_at { '2023-02-24 13:52:04' }
    sent_at { '2023-02-24 13:52:04' }
    subject { 'MyString' }
    to { 'MyString' }
  end
end
