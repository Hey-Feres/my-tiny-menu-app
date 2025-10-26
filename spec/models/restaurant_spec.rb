# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Restaurant, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:menus) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name).with_message("can't be blank") }
  end
end
