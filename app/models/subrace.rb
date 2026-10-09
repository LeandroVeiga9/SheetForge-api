class Subrace < ApplicationRecord
  belongs_to :race

  has_many :subrace_ability_bonuses, class_name: "SubraceAbilityBonus", dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
