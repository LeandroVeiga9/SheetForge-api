# Recursos de classe DERIVADOS (quantidade máxima e quando recarregam).
# O GASTO fica em characters.resources_spent (ver Character#take_rest e
# CharactersController#update_state); aqui só calculamos o máximo no nível atual.
#
# Cada recurso: { name:, max:, note:, recharge: "short"|"long", trackable: Boolean }
# - recharge: descanso que o recupera ("short" = curto OU longo; "long" = só longo);
# - trackable: false para valores passivos (ex.: Dano de Fúria) ou ilimitados.
#
# Observação sobre "mana": D&D 5e não usa mana. Conjuradores usam ESPAÇOS DE
# MAGIA (spell slots), já calculados em RulesEngine#spell_slots. Warlock usa
# Pact Magic (também spell slots, recarregam no descanso curto). Aqui tratamos
# recursos NÃO-slot (Ki, Rage, Channel Divinity, Bardic Inspiration, etc.).
module ClassResources
  module_function

  # Retorna uma lista de recursos (ver formato acima).
  # `mods` é o hash de modificadores { "str" => 3, ... }.
  def for_character(class_name:, level:, mods:)
    list =
      case class_name
      when "Monk"
        monk(level)
      when "Barbarian"
        barbarian(level)
      when "Bard"
        bard(level, mods)
      when "Sorcerer"
        sorcerer(level)
      when "Cleric"
        [ channel_divinity_cleric(level) ].compact
      when "Paladin"
        paladin(level, mods)
      when "Fighter"
        fighter(level)
      when "Druid"
        [ { name: "Transformação Selvagem", max: 2, note: "usos por descanso curto/longo", recharge: "short" } ]
      when "Artificer"
        artificer(level, mods)
      else
        []
      end

    # Controlável por padrão quando a quantidade é numérica.
    list.map { |r| { trackable: r[:max].is_a?(Integer) }.merge(r) }
  end

  # --- Fórmulas por classe (SRD/PHB) ---

  def monk(level)
    return [] if level < 2 # Ki começa no nível 2

    [ { name: "Pontos de Ki", max: level, note: "= nível de monge", recharge: "short" } ]
  end

  def barbarian(level)
    rages =
      if level >= 20 then "ilimitado"
      elsif level >= 17 then 6
      elsif level >= 12 then 5
      elsif level >= 6 then 4
      elsif level >= 3 then 3
      else 2
      end
    rage_dmg = level >= 16 ? 4 : (level >= 9 ? 3 : 2)
    [
      { name: "Fúrias (Rage)", max: rages, note: "usos por descanso longo", recharge: "long" },
      { name: "Dano de Fúria", max: rage_dmg, note: "bônus de dano corpo a corpo", recharge: "long", trackable: false }
    ]
  end

  def bard(level, mods)
    uses = [ mods.fetch("cha", 0), 1 ].max
    # Font of Inspiration (nível 5): a Inspiração de Bardo passa a recarregar no descanso curto.
    [ { name: "Inspiração de Bardo", max: uses, note: "= mod. de Carisma (mín. 1)", recharge: level >= 5 ? "short" : "long" } ]
  end

  def sorcerer(level)
    return [] if level < 2 # Pontos de Feitiçaria começam no nível 2

    [ { name: "Pontos de Feitiçaria", max: level, note: "= nível de feiticeiro", recharge: "long" } ]
  end

  def channel_divinity_cleric(level)
    return nil if level < 2

    uses = level >= 18 ? 3 : (level >= 6 ? 2 : 1)
    { name: "Canalizar Divindade", max: uses, note: "usos por descanso curto/longo", recharge: "short" }
  end

  def paladin(level, mods)
    res = []
    # Lay on Hands: pool de 5 × nível de PV (recarrega no descanso longo).
    res << { name: "Impor as Mãos (PV)", max: 5 * level, note: "pool de pontos de vida", recharge: "long" }
    # Channel Divinity a partir do nível 3.
    res << { name: "Canalizar Divindade", max: 1, note: "usos por descanso curto/longo", recharge: "short" } if level >= 3
    res
  end

  def fighter(level)
    res = []
    res << { name: "Surto de Ação", max: (level >= 17 ? 2 : 1), note: "usos por descanso curto/longo", recharge: "short" } if level >= 2
    res << { name: "Indomável", max: (level >= 17 ? 3 : (level >= 13 ? 2 : 1)), note: "usos por descanso longo", recharge: "long" } if level >= 9
    res
  end

  def artificer(level, mods)
    res = []
    # Flash of Genius a partir do nível 7: INT mod usos (descanso longo).
    res << { name: "Lampejo de Genialidade", max: [ mods.fetch("int", 0), 1 ].max, note: "= mod. de Inteligência", recharge: "long" } if level >= 7
    res
  end
end
