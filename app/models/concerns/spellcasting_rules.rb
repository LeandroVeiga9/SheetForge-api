# Regras de conjuração de D&D 5e para LIMITAR a seleção de magias na criação
# da ficha. Não lida com uso/gasto de slots (isso é Prioridade 2).
#
# Dois modelos de aquisição de magias:
# - "known casters": conhecem um número fixo de magias por nível (vem do SRD
#   em class_levels.spells_known). Classes: Bard, Sorcerer, Warlock, Ranger.
# - "prepared casters": preparam diariamente uma quantidade calculada a partir
#   do modificador do atributo de conjuração + nível. Classes: Cleric, Druid,
#   Paladin (metade do nível), Wizard (também mantém grimório, simplificado aqui
#   para o número de preparadas).
module SpellcastingRules
  # Classes que PREPARAM magias (limite calculado por atributo + nível).
  PREPARED = %w[Cleric Druid Paladin Wizard Artificer].freeze
  # Classes com nível de conjuração = metade do nível de classe (arredonda p/ baixo).
  # Obs.: o Artificer é meio-conjurador, mas arredonda PARA CIMA e conjura já no
  # nível 1. Como o limite de preparadas usa max(mod + nível_conj, 1) e os slots
  # vêm da tabela class_levels, tratamos o arredondamento do Artificer à parte.
  HALF_CASTERS = %w[Paladin Ranger Artificer].freeze
  # Meio-conjuradores que arredondam o nível de conjuração PARA CIMA (Artificer).
  HALF_CASTERS_ROUND_UP = %w[Artificer].freeze

  module_function

  # O nome da classe prepara magias (em vez de conhecer uma lista fixa)?
  def prepared?(class_name)
    PREPARED.include?(class_name)
  end

  # Quantidade de magias (nível >= 1) que a classe permite escolher na criação.
  #
  # - prepared caster: max(1, mod_atributo + nível_de_conjuração)
  #   (nível de conjuração = nível para full casters; nível/2 para meio-casters)
  # - known caster: usa spells_known do SRD (passado como known_from_table)
  #
  # Retorna nil quando não há limite aplicável (ex.: classe não conjuradora).
  def spells_limit(class_name:, level:, ability_modifier:, known_from_table:)
    if prepared?(class_name)
      caster_level =
        if HALF_CASTERS_ROUND_UP.include?(class_name)
          (level / 2.0).ceil           # Artificer: metade arredondada p/ cima
        elsif HALF_CASTERS.include?(class_name)
          level / 2                      # Paladino/Ranger: metade p/ baixo
        else
          level                          # full caster
        end
      [ ability_modifier + caster_level, 1 ].max
    else
      known_from_table
    end
  end
end
