class Feature < ApplicationRecord
  belongs_to :character_class
  belongs_to :subclass, optional: true

  has_many :feature_options, dependent: :destroy

  validates :name, presence: true
  validates :level, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 20 }

  scope :for_class, ->(class_id) { where(character_class_id: class_id) }
  scope :up_to_level, ->(level) { where("level <= ?", level) }
  # Features base de classe (sem subclasse).
  scope :base, -> { where(subclass_id: nil) }
  # Features que exigem uma escolha do jogador (ex.: Fighting Style).
  scope :selectable, -> { where("choice_count > 0") }

  # Esta feature exige que o jogador escolha opções?
  def selectable?
    choice_count.to_i.positive?
  end
end
