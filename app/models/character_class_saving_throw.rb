class CharacterClassSavingThrow < ApplicationRecord
  self.table_name = "character_class_saving_throws"

  belongs_to :character_class

  validates :ability, presence: true, inclusion: { in: Abilities::ALL }
  validates :character_class_id, uniqueness: { scope: :ability }
end
