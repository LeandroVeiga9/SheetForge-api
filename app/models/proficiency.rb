class Proficiency < ApplicationRecord
  has_and_belongs_to_many :character_classes, join_table: "character_classes_proficiencies"

  validates :name, presence: true, uniqueness: true
end
