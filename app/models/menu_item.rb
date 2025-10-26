# frozen_string_literal: true

class MenuItem < ApplicationRecord
  belongs_to :menu

  delegate :restaurant_id, to: :menu, allow_nil: true

  validates :name,
            presence: true,
            allow_blank: false,
            uniqueness: { scope: :menu_id, case_sensitive: false }

  validates :price_cents,
            presence: true,
            numericality: { greater_than_or_equal_to: 0, only_integer: true }

  validate :unique_name_within_restaurant

  private

  def unique_name_within_restaurant
    return if name.blank? || restaurant_id.blank?

    exists = self.class
               .joins(:menu)
               .where('LOWER(menu_items.name) = ?', name.downcase)
               .where(menus: { restaurant_id: restaurant_id })
               .where.not(id: id)
               .exists?
    errors.add(:name, 'has already been taken in this restaurant') if exists
  end
end
