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
  end
end