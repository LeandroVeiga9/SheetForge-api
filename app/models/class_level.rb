class ClassLevel < ApplicationRecord
  belongs_to :character_class

  validates :level, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 20 }

  SPELL_SLOT_COLUMNS = (1..9).map { |n| :"spell_slots_level_#{n}" }.freeze

  # Hash dos slots por nível de magia, omitindo zeros: { 1 => 4, 2 => 2 }.
  def spell_slots
    SPELL_SLOT_COLUMNS.each_with_index.each_with_object({}) do |(col, i), acc|
      value = self[col].to_i
      acc[i + 1] = value if value.positive?
    end
  end

  # Maior nível de magia que o personagem pode conjurar neste nível de classe
  # (= maior nível com pelo menos 1 slot). 0 se não houver slots.
  def max_spell_level
    slots = spell_slots
    slots.keys.max || 0
  end
end
