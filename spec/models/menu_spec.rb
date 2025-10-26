# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Menu, type: :model do
  it 'is valid with a name' do
    menu = Menu.new(name: 'Main Menu')
    expect(menu).to be_valid
  end

  it 'is invalid without a name' do
    menu = Menu.new(name: nil)
    expect(menu).not_to be_valid
    expect(menu.errors[:name]).to include("can't be blank")
  end

  it 'is invalid with blank name' do
    menu = Menu.new(name: '   ')
    expect(menu).not_to be_valid
    expect(menu.errors[:name]).to include("can't be blank")
  end
end