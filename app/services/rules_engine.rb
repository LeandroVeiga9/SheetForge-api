# Motor de regras de D&D 5e, desacoplado das controllers.
#
# Recebe um Character (com suas escolhas: raça, subraça, classe, nível,
# atributos base, ASI, perícias, itens equipados) e calcula os valores
# derivados da ficha. Não persiste nada — apenas lê e computa.
#
# Fórmulas (SRD 5e):
# - Valor final de atributo = base + ASI + bônus de raça/subraça.
# - Modificador = floor((valor - 10) / 2).
# - Bônus de proficiência: dos class_levels (fallback: 2 + floor((nível-1)/4)).
# - CA: com armadura equipada = base + DES(limitada) + escudo; sem armadura = 10 + DES.
# - PV: nível 1 = dado de vida + mod CON; demais níveis somam média do dado + mod CON.
# - Iniciativa = mod DES.
# - CD de magia = 8 + proficiência + mod do atributo de conjuração.
# - Ataque de magia = proficiência + mod do atributo de conjuração.
class RulesEngine
  ABILITIES = Abilities::ALL # %w[str dex con int wis cha]

  def initialize(character)
    @character = character
  end

  # Valores finais por atributo: { "str" => 16, "dex" => 14, ... }.
  def ability_scores
    @ability_scores ||= begin
      base = @character.final_scores # base + ASI, na ordem canônica
      racial = racial_bonuses
      ABILITIES.each_with_index.to_h do |ab, i|
        [ ab, base[i].to_i + racial.fetch(ab, 0) ]
      end
    end
  end

  # Modificadores por atributo: { "str" => 3, ... }.
  def modifiers
    ability_scores.transform_values { |v| modifier_for(v) }
  end

  def proficiency_bonus
    level_data = @character.character_class&.level_data(@character.level)
    return level_data.prof_bonus if level_data&.prof_bonus

    # Fallback pela fórmula padrão.
    2 + ((@character.level - 1) / 4)
  end

  def initiative
    modifiers.fetch("dex", 0)
  end

  # Deslocamento efetivo (em pés): base da raça + bônus de classe.
  # - Monge (Unarmored Movement): +10/+15/+20/+25/+30 por faixa de nível (nv 2+),
  #   apenas sem armadura e sem escudo.
  # - Bárbaro (Fast Movement): +10 a partir do nível 5, sem armadura pesada.
  # Retorna nil se a raça não define deslocamento.
  def speed
    base = @character.race&.speed
    return nil if base.nil?

    base + class_speed_bonus
  end

  def class_speed_bonus
    class_name = @character.character_class&.name
    level = @character.level.to_i
    equipped = equipped_armor
    body_armor = equipped.find { |e| e.armor? && !e.shield? }
    shield = equipped.find(&:shield?)

    case class_name
    when "Monk"
      # Unarmored Movement: só sem armadura corporal e sem escudo.
      return 0 if body_armor || shield || level < 2

      if level >= 18 then 30
      elsif level >= 14 then 25
      elsif level >= 10 then 20
      elsif level >= 6 then 15
      else 10
      end
    when "Barbarian"
      # Fast Movement: +10 a partir do nível 5, sem armadura PESADA.
      heavy = body_armor && body_armor.armor_category == "Heavy"
      (level >= 5 && !heavy) ? 10 : 0
    else
      0
    end
  end

  # Classe de Armadura considerando itens equipados.
  # Classe de Armadura considerando itens equipados e Unarmored Defense.
  #
  # - Com armadura corporal equipada: usa a CA da armadura (+ escudo).
  # - Sem armadura: aplica Unarmored Defense da classe quando houver:
  #     Monge   = 10 + DES + SAB  (apenas se também SEM escudo)
  #     Bárbaro = 10 + DES + CON  (escudo permitido)
  #   Demais classes = 10 + DES.
  def armor_class
    dex = modifiers.fetch("dex", 0)
    equipped = equipped_armor
    body = equipped.find(&:armor?)
    shield = equipped.find(&:shield?)

    base =
      if body && !body.shield?
        armor_ac(body, dex)
      else
        unarmored_defense(dex, shield.present?)
      end

    base += 2 if shield # escudo concede +2
    base
  end

  # CA base sem armadura corporal, considerando Unarmored Defense por classe.
  # `shield` indica se há escudo equipado (relevante só para o Monge, que perde
  # a característica ao usar escudo).
  def unarmored_defense(dex, shield)
    class_name = @character.character_class&.name

    case class_name
    when "Monk"
      # Monge: 10 + DES + SAB, somente sem escudo. Com escudo, cai para 10 + DES.
      shield ? 10 + dex : 10 + dex + modifiers.fetch("wis", 0)
    when "Barbarian"
      # Bárbaro: 10 + DES + CON (escudo permitido; o +2 é somado fora daqui).
      10 + dex + modifiers.fetch("con", 0)
    else
      10 + dex
    end
  end

  # Pontos de vida máximos (média fixa por nível + mod CON por nível).
  def max_hit_points
    die = @character.character_class&.hit_die.to_i
    return 0 if die.zero?

    con = modifiers.fetch("con", 0)
    level = @character.level
    first = die + con
    avg_per_level = (die / 2) + 1 # média "take average" do PHB
    rest = (level - 1) * (avg_per_level + con)
    [ first + rest, 1 ].max
  end

  # CD e ataque de magia (nil se a classe não conjura).
  def spell_save_dc
    ability = @character.spellcasting_ability_key
    return nil if ability.blank?

    8 + proficiency_bonus + modifiers.fetch(ability, 0)
  end

  def spell_attack_bonus
    ability = @character.spellcasting_ability_key
    return nil if ability.blank?

    proficiency_bonus + modifiers.fetch(ability, 0)
  end

  # Salvamentos: { "str" => { modifier: 5, proficient: true }, ... }.
  def saving_throws
    prof = proficiency_bonus
    proficient = Set.new(@character.character_class&.character_class_saving_throws&.map(&:ability) || [])
    ABILITIES.to_h do |ab|
      mod = modifiers.fetch(ab, 0)
      is_prof = proficient.include?(ab)
      [ ab, { modifier: mod + (is_prof ? prof : 0), proficient: is_prof } ]
    end
  end

  # Perícias: lista com atributo, modificador e se é proficiente.
  def skills
    prof = proficiency_bonus
    proficient = proficient_skill_ids
    Skill.order(:name).map do |skill|
      is_prof = proficient.include?(skill.id)
      ability_mod = modifiers.fetch(skill.ability, 0)
      {
        id: skill.id,
        name: skill.name,
        ability: skill.ability,
        proficient: is_prof,
        modifier: ability_mod + (is_prof ? prof : 0)
      }
    end
  end

  # IDs das perícias em que o personagem é proficiente, consolidando as fontes:
  # escolhidas (classe) + fixas da raça + fixas do background.
  def proficient_skill_ids
    @proficient_skill_ids ||= begin
      ids = Set.new(@character.skill_ids)
      @character.race&.skills&.each { |s| ids << s.id }
      @character.background&.skills&.each { |s| ids << s.id }
      ids
    end
  end

  # Todas as proficiências não-perícia consolidadas (armas, armaduras,
  # ferramentas), por fonte. Perícias e salvamentos têm seus próprios métodos.
  def all_proficiencies
    {
      saving_throws: @character.character_class&.character_class_saving_throws&.map(&:ability) || [],
      skills: Skill.where(id: proficient_skill_ids.to_a).order(:name).map(&:name),
      other: other_proficiencies
    }
  end

  # Proficiências de armas/armaduras/ferramentas de classe + raça + background.
  def other_proficiencies
    names = Set.new
    @character.character_class&.proficiencies&.each { |p| names << p.name }
    @character.race&.proficiencies&.each { |p| names << p.name }
    @character.background&.proficiencies&.each { |p| names << p.name }
    # Ferramentas/instrumentos escolhidos pelo jogador.
    @character.chosen_proficiencies.each { |p| names << p.name }
    names.to_a.sort
  end

  # Slots de magia do nível atual (ou {} se não houver).
  def spell_slots
    @character.casting_spell_slots
  end

  def cantrips_known
    @character.casting_cantrips_known
  end

  # Ataques das armas equipadas. Para cada arma:
  # - atributo de ataque: DES para armas à distância; para armas finesse, o
  #   maior entre FOR e DES; FOR para as demais corpo a corpo;
  # - bônus de acerto = modificador do atributo + (proficiência se proficiente);
  # - dano = dado(s) da arma + modificador do atributo (mesmo da acerto).
  # Retorna [] se não houver armas equipadas.
  def attacks
    equipped_weapons.map do |weapon|
      ability = attack_ability(weapon)
      mod = modifiers.fetch(ability, 0)
      proficient = proficient_with?(weapon)
      bonus = mod + (proficient ? proficiency_bonus : 0)

      {
        equipment_id: weapon.id,
        name: weapon.name,
        ability: ability,
        attack_bonus: bonus,
        damage_dice: weapon.damage_dice,
        damage_bonus: mod,
        damage_type: weapon.damage_type,
        versatile_damage_dice: weapon.versatile? ? weapon.versatile_damage_dice : nil,
        proficient: proficient,
        range: weapon.weapon_range,
        properties: weapon.weapon_properties
      }
    end
  end

  # Resumo completo dos valores derivados.
  def summary
    {
      ability_scores: ability_scores,
      modifiers: modifiers,
      proficiency_bonus: proficiency_bonus,
      armor_class: armor_class,
      max_hit_points: max_hit_points,
      initiative: initiative,
      speed: speed,
      spell_save_dc: spell_save_dc,
      spell_attack_bonus: spell_attack_bonus,
      spell_slots: spell_slots,
      # Quando os slots recarregam: "short" só no Warlock (Pact Magic), senão "long".
      spell_slots_recharge: @character.slots_recharge,
      cantrips_known: cantrips_known,
      saving_throws: saving_throws,
      skills: skills,
      attacks: attacks,
      resources: resources,
      proficiencies: all_proficiencies
    }
  end

  # Recursos de classe derivados (Ki, Fúrias, Canalizar Divindade, etc.).
  # NÃO inclui espaços de magia (ver spell_slots). Lista de { name, max, note }.
  def resources
    class_name = @character.character_class&.name
    return [] if class_name.blank?

    ClassResources.for_character(
      class_name: class_name,
      level: @character.level.to_i,
      mods: modifiers
    )
  end

  private

  def modifier_for(value)
    (value - 10).fdiv(2).floor
  end

  # Soma dos bônus de atributo de raça + subraça: { "str" => 2, ... }.
  def racial_bonuses
    bonuses = Hash.new(0)
    @character.race&.race_ability_bonuses&.each { |b| bonuses[b.ability] += b.bonus }
    @character.subrace&.subrace_ability_bonuses&.each { |b| bonuses[b.ability] += b.bonus }
    bonuses
  end

  def equipped_armor
    @character.character_items.includes(:equipment).select(&:equipped).map(&:equipment).select(&:armor?)
  end

  # Armas equipadas pelo personagem.
  def equipped_weapons
    @character.character_items.includes(:equipment).select(&:equipped).map(&:equipment).select(&:weapon?)
  end

  # Atributo usado para acerto/dano da arma (sigla: "str"/"dex").
  def attack_ability(weapon)
    return "dex" if weapon.ranged?

    if weapon.finesse?
      # Finesse: usa o atributo com o maior modificador entre FOR e DES.
      modifiers.fetch("dex", 0) >= modifiers.fetch("str", 0) ? "dex" : "str"
    else
      "str"
    end
  end

  # O personagem é proficiente com esta arma? Considera proficiências por
  # categoria ("Simple Weapons"/"Martial Weapons") e por nome específico
  # (ex.: "Longswords"), vindas de classe/raça/background.
  def proficient_with?(weapon)
    names = weapon_proficiency_names
    category = weapon.weapon_category.to_s # "Simple" / "Martial"

    return true if names.include?("#{category.downcase} weapons")
    # Proficiência pelo nome da arma (SRD costuma pluralizar: "Daggers").
    weapon_name = weapon.name.to_s.downcase
    names.any? { |n| n == weapon_name || n == "#{weapon_name}s" || n.chomp("s") == weapon_name }
  end

  # Conjunto (minúsculo) dos nomes de proficiência de arma do personagem.
  def weapon_proficiency_names
    @weapon_proficiency_names ||= begin
      names = Set.new
      [ @character.character_class, @character.race, @character.background ].compact.each do |source|
        source.proficiencies.each { |p| names << p.name.to_s.downcase } if source.respond_to?(:proficiencies)
      end
      names
    end
  end

  # CA de uma peça de armadura corporal considerando o modificador de DES.
  def armor_ac(armor, dex)
    base = armor.armor_base.to_i
    return base unless armor.armor_dex_bonus

    bonus = dex
    bonus = [ dex, armor.armor_max_dex_bonus ].min if armor.armor_max_dex_bonus
    base + bonus
  end
end
