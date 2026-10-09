class MagicSchool < ApplicationRecord
  has_many :spells, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
