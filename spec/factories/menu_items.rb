FactoryBot.define do
  factory :menu_item do
    name { "MyString" }
    price_cents { 1 }
    menu { nil }
  end
end
