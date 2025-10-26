# frozen_string_literal: true

class Menu < ApplicationRecord
  belongs_to :restaurant

  has_many :menu_items

  validates :name, presence: true, allow_blank: false
end
