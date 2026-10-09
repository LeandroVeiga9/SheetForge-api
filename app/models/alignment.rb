class Alignment < ApplicationRecord
  has_many :characters, dependent: :nullify

  validates :name, presence: true, uniqueness: true
  validates :abbreviation, presence: true, uniqueness: true
end
