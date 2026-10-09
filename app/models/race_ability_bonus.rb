class RaceAbilityBonus < ApplicationRecord
  self.table_name = "race_ability_bonuses"

  belongs_to :race

  validates :ability, presence: true, inclusion: { in: Abilities::ALL }
  validates :bonus, presence: true
  validates :race_id, uniqueness: { scope: :ability }
end
