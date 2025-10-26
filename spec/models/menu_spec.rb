# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Menu, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:restaurant) }
    it { is_expected.to have_many(:menu_items) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name).with_message("can't be blank") }
  end
end