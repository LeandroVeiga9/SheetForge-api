class CharacterClass < ApplicationRecord
  has_many :subclasses, dependent: :destroy

  has_many :character_class_saving_throws, dependent: :destroy

  has_and_belongs_to_many :proficiencies, join_table: "character_classes_proficiencies"
  has_and_belongs_to_many :spells, join_table: "character_classes_spells"
  # Perícias que o jogador pode escolher (quantidade em skill_choice_count).
  has_and_belongs_to_many :skill_options, class_name: "Skill",
                          join_table: "character_classes_skill_options"

  has_many :features, dependent: :destroy
  has_many :class_levels, dependent: :destroy
  has_many :class_starting_equipments, dependent: :destroy
  has_many :starting_equipments, through: :class_starting_equipments, source: :equipment

  validates :name, presence: true, uniqueness: true

  # Classe é conjuradora quando possui um atributo de conjuração definido
  # (str/dex/con/int/wis/cha). NULL = não conjuradora.
  def spellcaster?
    spellcasting_ability.present?
  end

  # Dados de progressão (prof bonus, slots) para um nível específico.
  def level_data(level)
    class_levels.find_by(level: level)
  end

  # Limites de conjuração para um nível e um modificador do atributo de
  # conjuração. Retorna nil se a classe não for conjuradora.
  # {
  #   cantrips: Integer,        # truques que pode conhecer (0 se não usa)
  #   spells: Integer | nil,    # magias (nível>=1) que pode escolher
  #   max_spell_level: Integer, # maior nível de magia conjurável
  #   prepared: Boolean         # true = prepara; false = conhece lista fixa
  # }
  def spell_limits(level, ability_modifier)
    return nil unless spellcaster?

    data = level_data(level)
    cantrips = data&.cantrips_known.to_i
    spells = SpellcastingRules.spells_limit(
      class_name: name,
      level: level,
      ability_modifier: ability_modifier,
      known_from_table: data&.spells_known
    )
    {
      cantrips: cantrips,
      spells: spells,
      max_spell_level: data&.max_spell_level.to_i,
      prepared: SpellcastingRules.prepared?(name)
    }
  end
end
