# frozen_string_literal: true

class Restaurant < ApplicationRecord
  has_many :menus

  validates :name, presence: true, allow_blank: false
end
