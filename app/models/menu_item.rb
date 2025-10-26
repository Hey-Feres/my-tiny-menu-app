# frozen_string_literal: true

class MenuItem < ApplicationRecord
  belongs_to :menu

  validates :name, presence: true, allow_blank: false
  validates :price_cents, presence: true,
                          numericality: { greater_than_or_equal_to: 0, only_integer: true }
end
