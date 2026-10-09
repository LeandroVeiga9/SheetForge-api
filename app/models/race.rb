class Race < ApplicationRecord
  has_many :subraces, dependent: :destroy

  has_many :race_ability_bonuses, class_name: "RaceAbilityBonus", dependent: :destroy

  has_and_belongs_to_many :languages, join_table: "races_languages"
  has_and_belongs_to_many :traits, join_table: "races_traits"
  # Perícias fixas da raça (quando houver, ex.: Elf = Perception).
  has_and_belongs_to_many :skills, join_table: "races_skills"
  # Proficiências não-perícia fixas da raça (armas/ferramentas).
  has_and_belongs_to_many :proficiencies, join_table: "races_proficiencies"

  validates :name, presence: true, uniqueness: true
end
