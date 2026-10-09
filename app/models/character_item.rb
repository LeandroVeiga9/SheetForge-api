class CharacterItem < ApplicationRecord
  belongs_to :character
  belongs_to :equipment

  validates :equipment_id, uniqueness: { scope: :character_id }
  validates :quantity, numericality: { greater_than_or_equal_to: 1 }
end
