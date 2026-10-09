class CharacterProficiency < ApplicationRecord
  belongs_to :character
  belongs_to :proficiency

  validates :proficiency_id, uniqueness: { scope: :character_id }
end
