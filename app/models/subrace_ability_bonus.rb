class SubraceAbilityBonus < ApplicationRecord
  self.table_name = "subrace_ability_bonuses"

  belongs_to :subrace

  validates :ability, presence: true, inclusion: { in: Abilities::ALL }
  validates :bonus, presence: true
  validates :subrace_id, uniqueness: { scope: :ability }
end
