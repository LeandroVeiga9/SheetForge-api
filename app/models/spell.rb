class Spell < ApplicationRecord
  belongs_to :magic_school

  has_and_belongs_to_many :character_classes, join_table: "character_classes_spells"

  validates :name, presence: true, uniqueness: true
  validates :level, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 9 }

  scope :cantrips, -> { where(level: 0) }
  scope :of_level, ->(n) { where(level: n) }

  def cantrip?
    level.zero?
  end
end
