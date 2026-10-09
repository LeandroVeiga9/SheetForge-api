class Skill < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :ability, presence: true, inclusion: { in: Abilities::ALL }
end
