class Subclass < ApplicationRecord
  belongs_to :character_class

  has_many :features, dependent: :destroy

  validates :name, presence: true, uniqueness: true

  # --- Conjuração concedida pela subclasse (ex.: Eldritch Knight) -----------
  # Dados em `spellcasting` (jsonb), ver migration AddSpellcastingToSubclasses.

  def spellcaster?
    spellcasting.present?
  end

  def spellcasting_ability
    spellcasting&.dig("ability")
  end

  # Tabela por nível (apenas níveis em que a subclasse já conjura).
  def spellcasting_levels
    Array(spellcasting&.dig("levels"))
  end

  def spell_row(level)
    spellcasting_levels.find { |r| r["level"] == level }
  end

  # A subclasse já conjura neste nível de personagem?
  def casting_at?(level)
    spell_row(level).present?
  end

  # Classe cuja lista de magias esta subclasse usa (ex.: Wizard).
  def spell_list_class
    name = spellcasting&.dig("spell_list")
    name.present? ? CharacterClass.find_by(name: name) : nil
  end

  # Slots no nível: { 1 => 2, 2 => 1 } (omite zeros), como ClassLevel#spell_slots.
  def spell_slots(level)
    slots = spell_row(level)&.dig("slots") || {}
    slots.to_h { |k, v| [ k.to_i, v.to_i ] }.select { |_, v| v.positive? }
  end

  def max_spell_level(level)
    spell_slots(level).keys.max.to_i
  end

  def cantrips_known(level)
    spell_row(level)&.dig("cantrips_known")
  end

  # Mesmo formato de CharacterClass#spell_limits. nil se não conjura no nível.
  def spell_limits(level)
    row = spell_row(level)
    return nil unless row

    {
      cantrips: row["cantrips_known"].to_i,
      spells: row["spells_known"],
      max_spell_level: max_spell_level(level),
      prepared: spellcasting["prepared"] ? true : false
    }
  end

  # Escolas em que a maioria das magias (nível >= 1) deve estar. [] = sem restrição.
  def restricted_schools
    Array(spellcasting&.dig("restricted_schools"))
  end

  # Quantas magias (nível >= 1) podem ser de QUALQUER escola neste nível.
  def unrestricted_spell_count(level)
    Array(spellcasting&.dig("unrestricted_levels")).count { |l| l <= level }
  end
end
