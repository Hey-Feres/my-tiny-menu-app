# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:menu) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name).with_message("can't be blank") }
    it { is_expected.to_not allow_value('   ').for(:name) }

    it { is_expected.to validate_presence_of(:price_cents) }
    it { is_expected.to validate_numericality_of(:price_cents).only_integer.is_greater_than_or_equal_to(0) }

    describe 'unique_name_within_restaurant' do
     it 'is invalid when another menu item with the same name exists in the same restaurant' do
        restaurant = create(:restaurant)
        menu_a = create(:menu, restaurant:)
        menu_b = create(:menu, restaurant:)
        create(:menu_item, menu: menu_a, name: 'Burger', price_cents: 1000)

        duplicate = described_class.new(menu: menu_b, name: 'Burger', price_cents: 1200)
        expect(duplicate).not_to be_valid
      end

      it 'adds an error on name when duplicated within the same restaurant' do
        restaurant = create(:restaurant)
        menu_a = create(:menu, restaurant:)
        menu_b = create(:menu, restaurant:)
        create(:menu_item, menu: menu_a, name: 'Burger', price_cents: 1000)

        duplicate = described_class.new(menu: menu_b, name: 'Burger', price_cents: 1200)
        duplicate.validate
        expect(duplicate.errors[:name]).to include('has already been taken in this restaurant')
      end

      it 'is invalid in a case-insensitive manner within the same restaurant' do
        restaurant = create(:restaurant)
        menu_a = create(:menu, restaurant:)
        menu_b = create(:menu, restaurant:)
        create(:menu_item, menu: menu_a, name: 'Burger', price_cents: 1000)

        dup_case = described_class.new(menu: menu_b, name: 'burger', price_cents: 1200)
        expect(dup_case).not_to be_valid
      end

      it 'allows the same name in a different restaurant' do
        r1 = create(:restaurant)
        r2 = create(:restaurant)
        menu_r1 = create(:menu, restaurant: r1)
        menu_r2 = create(:menu, restaurant: r2)
        create(:menu_item, menu: menu_r1, name: 'Water', price_cents: 500)

        same_name_other_restaurant = described_class.new(menu: menu_r2, name: 'Water', price_cents: 500)
        expect(same_name_other_restaurant).to be_valid
      end
    end
  end
end