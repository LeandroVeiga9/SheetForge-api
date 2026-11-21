class Character < ApplicationRecord
  ABILITY_COLUMNS = %i[strength dexterity constitution intelligence wisdom charisma].freeze
  ASI_COLUMNS = %i[asi_strength asi_dexterity asi_constitution asi_intelligence asi_wisdom asi_charisma].freeze

  belongs_to :user
  belongs_to :race
  belongs_to :subrace, optional: true
  belongs_to :character_class
  belongs_to :subclass, optional: true
  belongs_to :background, optional: true
  belongs_to :alignment, optional: true

  has_many :character_spells, dependent: :destroy
  has_many :spells, through: :character_spells

  has_many :character_feats, dependent: :destroy
  has_many :feats, through: :character_feats

  has_many :character_skills, dependent: :destroy
  has_many :skills, through: :character_skills

  # Proficiências não-perícia escolhidas (ferramentas/instrumentos).
  has_many :character_proficiencies, dependent: :destroy
  has_many :chosen_proficiencies, through: :character_proficiencies, source: :proficiency

  has_many :character_items, dependent: :destroy
  has_many :equipments, through: :character_items

  # Escolhas dentro de features de classe (ex.: Fighting Style, Expertise).
  has_many :character_feature_choices, dependent: :destroy
  has_many :chosen_feature_options, through: :character_feature_choices, source: :feature_option

  has_and_belongs_to_many :languages, join_table: "characters_languages"

  # Imagem (avatar) do personagem via Active Storage.
  has_one_attached :avatar

  validates :name, presence: true
  validates :level, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 20 }
  validates :ability_score_method, inclusion: { in: AbilityScoreRules::METHODS }

  validate :ability_scores_follow_method
  validate :subrace_belongs_to_race
  validate :subclass_belongs_to_class
  validate :spells_available_to_class
  validate :spell_counts_valid
  validate :subclass_spell_schools_valid
  validate :asi_distribution_valid
  validate :feat_prerequisites_met
  validate :skill_choices_valid
  validate :language_choices_valid
  validate :tool_choices_valid
  validate :feature_choices_valid
  validate :state_values_valid
  before_save :compact_spent

  # Valores base dos seis atributos, na ordem canônica.
  def ability_scores
    ABILITY_COLUMNS.map { |c| self[c] }
  end

  # Incrementos de ASI por atributo, na ordem canônica.
  def asi_scores
    ASI_COLUMNS.map { |c| self[c] }
  end

  # Valor final de cada atributo (base + ASI), na ordem canônica.
  def final_scores
    ABILITY_COLUMNS.zip(ASI_COLUMNS).map { |base, asi| self[base].to_i + self[asi].to_i }
  end

  # Valores finais mapeados por sigla de atributo: { "str" => 15, ... }.
  def final_scores_by_ability
    Abilities::ALL.zip(final_scores).to_h
  end

  # Features que o personagem possui, derivadas da classe (features base) e
  # da subclasse escolhida, limitadas ao nível atual. Read-only.
  def derived_features
    return Feature.none if character_class_id.blank?

    scope = Feature.where(character_class_id: character_class_id).up_to_level(level || 1)
    # Features de subclasse só valem se a subclasse foi escolhida; as de outras
    # subclasses são excluídas.
    scope.where(subclass_id: [ nil, subclass_id ].uniq).order(:level, :name)
  end

  # Subconjunto das features derivadas que exigem escolha do jogador
  # (ex.: Fighting Style, Expertise). Base para validar e exibir as opções.
  def selectable_features
    derived_features.selectable.includes(:feature_options)
  end

  # Total de pontos de ASI disponíveis para este personagem (classe + nível).
  def asi_points_available
    return 0 if character_class.blank? || level.blank?

    AsiRules.extra_points(character_class.name, level)
  end

  # HP máximo derivado (via motor de regras).
  def max_hit_points
    RulesEngine.new(self).max_hit_points
  end

  # --- Conjuração efetiva (classe OU subclasse) -----------------------------
  # Classes conjuradoras usam a própria tabela (class_levels). Subclasses que
  # concedem conjuração (Eldritch Knight) usam Subclass#spellcasting, a partir
  # do primeiro nível da tabela da subclasse.

  # Subclasse que concede conjuração e já está ativa no nível atual (ou nil).
  def casting_subclass
    return nil unless subclass&.spellcaster? && subclass.casting_at?(level || 1)

    subclass
  end

  def caster?
    character_class&.spellcaster? || casting_subclass.present?
  end

  # Sigla do atributo de conjuração ("int", "wis"...) ou nil se não conjura.
  def spellcasting_ability_key
    character_class&.spellcasting_ability.presence || casting_subclass&.spellcasting_ability
  end

  # IDs das magias disponíveis para escolha (lista da classe ou da subclasse).
  def spell_list_spell_ids
    return character_class.spell_ids if character_class&.spellcaster?

    casting_subclass&.spell_list_class&.spell_ids || []
  end

  # Limites de conjuração no nível (ver CharacterClass#spell_limits). nil se não conjura.
  def casting_limits(at_level, ability_modifier)
    if character_class&.spellcaster?
      character_class.spell_limits(at_level, ability_modifier)
    else
      casting_subclass&.spell_limits(at_level)
    end
  end

  # Slots de magia do nível atual: { 1 => 4, 2 => 2 } ({} se não conjura).
  def casting_spell_slots
    if character_class&.spellcaster?
      character_class.level_data(level)&.spell_slots || {}
    else
      casting_subclass&.spell_slots(level) || {}
    end
  end

  def casting_cantrips_known
    if character_class&.spellcaster?
      character_class.level_data(level)&.cantrips_known
    else
      casting_subclass&.cantrips_known(level)
    end
  end

  # --- Controle de gasto e descansos (Prioridade 2) --------------------------
  # resources_spent / spell_slots_spent guardam o que foi GASTO; o restante é
  # máximo (derivado, muda com o nível) − gasto.

  # Quando os slots de magia recarregam: Warlock (Pact Magic) no descanso curto.
  def slots_recharge
    character_class&.name == "Warlock" ? "short" : "long"
  end

  # Recursos de classe que podem ser gastos/recuperados (exclui passivos).
  def trackable_resources
    RulesEngine.new(self).resources.select { |r| r[:trackable] }
  end

  # Gasto de recursos limitado ao máximo atual, sem zeros: { "Pontos de Ki" => 2 }.
  def effective_resources_spent
    trackable_resources.each_with_object({}) do |r, acc|
      n = [ resources_spent[r[:name]].to_i, r[:max] ].min
      acc[r[:name]] = n if n.positive?
    end
  end

  # Gasto de slots limitado ao máximo atual, sem zeros: { "1" => 2 }.
  def effective_spell_slots_spent
    casting_spell_slots.each_with_object({}) do |(lvl, max), acc|
      n = [ spell_slots_spent[lvl.to_s].to_i, max ].min
      acc[lvl.to_s] = n if n.positive?
    end
  end

  # Aplica um descanso ("short"/"long") nos contadores de gasto (sem salvar).
  # - longo: recupera tudo (recursos e slots);
  # - curto: recupera os recursos com recharge "short" e, no Warlock, os slots.
  # Retorna false para um tipo de descanso inválido.
  def take_rest(kind)
    case kind.to_s
    when "long"
      self.resources_spent = {}
      self.spell_slots_spent = {}
    when "short"
      short_names = RulesEngine.new(self).resources.select { |r| r[:recharge] == "short" }.map { |r| r[:name] }
      self.resources_spent = resources_spent.except(*short_names)
      self.spell_slots_spent = {} if slots_recharge == "short"
    else
      return false
    end
    true
  end

  # HP atual efetivo: usa current_hp quando definido; senão, o máximo.
  def effective_current_hp
    current_hp.nil? ? max_hit_points : current_hp
  end

  private

  def ability_scores_follow_method
    return if ability_score_method.blank?

    AbilityScoreRules.validate(ability_score_method, ability_scores).each do |msg|
      errors.add(:base, msg)
    end
  end

  def subrace_belongs_to_race
    return if subrace.blank?

    errors.add(:subrace, "não pertence à raça escolhida") if subrace.race_id != race_id
  end

  def subclass_belongs_to_class
    return if subclass.blank?

    if subclass.character_class_id != character_class_id
      errors.add(:subclass, "não pertence à classe escolhida")
    end
  end

  # As magias escolhidas devem pertencer à lista de magias da classe (ou, para
  # subclasses conjuradoras, da lista de origem). Quem não conjura não pode ter magias.
  def spells_available_to_class
    return if spells.empty?

    unless caster?
      errors.add(:spells, "não podem ser atribuídas a uma classe/subclasse não conjuradora neste nível")
      return
    end

    allowed_ids = spell_list_spell_ids.to_set
    invalid = spells.reject { |s| allowed_ids.include?(s.id) }
    if invalid.any?
      errors.add(:spells, "incluem magias que não pertencem à lista de magias do personagem")
    end
  end

  # Modificador do atributo de conjuração da classe (final = base + ASI + racial
  # não entra aqui pois o racial é aplicado no motor; para limite de preparadas
  # o 5e usa o atributo final — usamos base+ASI, consistente com o restante das
  # validações do modelo que não conhecem o bônus racial).
  def spellcasting_ability_modifier
    ability = spellcasting_ability_key
    return 0 if ability.blank?

    score = final_scores_by_ability[ability].to_i
    (score - 10).fdiv(2).floor
  end

  # Valida a QUANTIDADE e o NÍVEL das magias escolhidas conforme a classe/nível:
  # - truques (nível 0): no máximo cantrips_known;
  # - magias (nível >= 1): no máximo o limite (known: spells_known; prepared:
  #   mod + nível de conjuração);
  # - nenhuma magia acima do maior nível de slot disponível.
  def spell_counts_valid
    return if spells.empty?
    return unless caster?

    limits = casting_limits(level || 1, spellcasting_ability_modifier)
    return if limits.nil?

    chosen = spells.to_a
    cantrips = chosen.select { |s| s.level.to_i.zero? }
    leveled = chosen.reject { |s| s.level.to_i.zero? }

    if cantrips.size > limits[:cantrips]
      errors.add(:base, "você escolheu #{cantrips.size} truque(s), mas o limite é #{limits[:cantrips]}")
    end

    if limits[:spells] && leveled.size > limits[:spells]
      verbo = limits[:prepared] ? "preparar" : "conhecer"
      errors.add(:base, "você escolheu #{leveled.size} magia(s), mas pode #{verbo} no máximo #{limits[:spells]}")
    end

    max_level = limits[:max_spell_level]
    too_high = leveled.select { |s| s.level.to_i > max_level }
    if too_high.any?
      errors.add(:base, "magias acima do nível #{max_level} não estão disponíveis neste nível: #{too_high.map(&:name).join(', ')}")
    end
  end

  # Subclasses conjuradoras com restrição de escola (Eldritch Knight): a maioria
  # das magias (nível >= 1) deve ser das escolas permitidas; só algumas ficam livres
  # (1 no nível 3, +1 nos níveis 8, 14 e 20). Truques não têm restrição.
  def subclass_spell_schools_valid
    sc = casting_subclass
    return if sc.nil? || spells.empty?

    restricted = sc.restricted_schools
    return if restricted.empty?

    off_school = spells.reject { |s| s.level.to_i.zero? || restricted.include?(s.magic_school&.name) }
    allowed = sc.unrestricted_spell_count(level || 1)
    return if off_school.size <= allowed

    errors.add(:base, "#{sc.name}: no máximo #{allowed} magia(s) podem ser de fora das escolas " \
                      "#{restricted.join(' e ')} (fora da escola: #{off_school.map(&:name).join(', ')})")
  end

  # Valida a distribuição de pontos de ASI:
  # - cada incremento não pode ser negativo;
  # - a soma dos incrementos não pode exceder os pontos disponíveis (classe+nível);
  # - o valor final de cada atributo (base + ASI) não pode passar de 20.
  def asi_distribution_valid
    return if character_class.blank? || level.blank?

    asi = asi_scores.map(&:to_i)

    if asi.any?(&:negative?)
      errors.add(:base, "os incrementos de atributo (ASI) não podem ser negativos")
      return
    end

    available = asi_points_available
    used = asi.sum
    if used > available
      errors.add(:base, "você distribuiu #{used} pontos de ASI, mas só tem #{available} disponíveis para o nível #{level}")
    end

    ABILITY_COLUMNS.each_with_index do |col, i|
      final = self[col].to_i + asi[i]
      if final > AsiRules::ABILITY_CAP
        errors.add(:base, "#{Abilities::FULL_NAMES[Abilities::ALL[i]]} ultrapassa o máximo de #{AsiRules::ABILITY_CAP}")
      end
    end
  end

  # Cada feat escolhido deve ter seu pré-requisito de atributo satisfeito
  # pelos valores finais (base + ASI) do personagem.
  def feat_prerequisites_met
    return if feats.empty?

    scores = final_scores_by_ability
    feats.each do |feat|
      # Pré-requisito de atributo.
      unless feat.prerequisite_met?(scores)
        ability = Abilities::FULL_NAMES[feat.prerequisite_ability] || feat.prerequisite_ability
        errors.add(:base, "o feat #{feat.name} exige #{ability} #{feat.prerequisite_min_score}+")
      end

      # Pré-requisito de raça (Talentos Raciais do Xanathar). Satisfeito se a
      # raça OU a subraça do personagem estiver na lista de raças aceitas.
      if feat.race_prerequisite?
        names = [ race&.name, subrace&.name ].compact
        unless names.any? { |n| feat.race_prerequisite_met?(n) }
          errors.add(:base, "o feat #{feat.name} exige raça: #{feat.prerequisite_text.presence || feat.prerequisite_races.join(', ')}")
        end
      end
    end
  end

  # As perícias escolhidas (character_skills) devem respeitar a lista permitida
  # da classe e a quantidade exata que a classe concede. Perícias fixas de
  # raça/background são derivadas (não escolhidas) e não contam aqui.
  def skill_choices_valid
    return if character_class.blank?

    allowed = character_class.skill_options.to_a
    # Sem lista de opções cadastrada: nada a validar.
    return if allowed.empty?

    allowed_ids = allowed.map(&:id).to_set
    chosen = skills.to_a

    invalid = chosen.reject { |s| allowed_ids.include?(s.id) }
    if invalid.any?
      errors.add(:base, "perícias escolhidas fora da lista da classe: #{invalid.map(&:name).join(', ')}")
    end

    expected = character_class.skill_choice_count
    if chosen.size != expected
      errors.add(:base, "a classe #{character_class.name} exige escolher exatamente #{expected} perícia(s) (escolhidas: #{chosen.size})")
    end
  end

  # Total de idiomas que o jogador pode escolher (raça + background).
  def language_choice_count
    (race&.language_choice_count.to_i) + (background&.language_choice_count.to_i)
  end

  # Idiomas escolhidos: quantidade deve bater com o total permitido e não
  # podem repetir os idiomas já concedidos pela raça (que são fixos/derivados).
  def language_choices_valid
    allowed = language_choice_count
    chosen = languages.to_a

    racial = race&.languages&.to_a || []
    duplicated = chosen.select { |l| racial.include?(l) }
    if duplicated.any?
      errors.add(:base, "idiomas já concedidos pela raça não precisam ser escolhidos: #{duplicated.map(&:name).join(', ')}")
    end

    if chosen.size != allowed
      errors.add(:base, "escolha exatamente #{allowed} idioma(s) adicional(is) (escolhidos: #{chosen.size})")
    end
  end

  # Ferramentas/instrumentos escolhidos: quantidade deve bater com o que a
  # classe concede (tool_choice_count).
  def tool_choices_valid
    return if character_class.blank?

    expected = character_class.tool_choice_count
    chosen = chosen_proficiencies.size
    return if expected.zero? && chosen.zero?

    if chosen != expected
      errors.add(:base, "a classe #{character_class.name} exige escolher exatamente #{expected} ferramenta(s)/instrumento(s) (escolhidos: #{chosen})")
    end
  end

  # Escolhas de feature (ex.: Fighting Style, Expertise):
  # - cada opção escolhida deve pertencer a uma feature que o personagem
  #   realmente possui (derivada por classe/subclasse/nível);
  # - a quantidade escolhida por feature deve bater com o choice_count dela.
  def feature_choices_valid
    return if character_class.blank?

    selectable = selectable_features.to_a
    chosen_options = chosen_feature_options.to_a

    # Mapeia feature_id -> opções escolhidas que pertencem a ela.
    allowed_option_ids = selectable.flat_map { |f| f.feature_options.map(&:id) }.to_set

    invalid = chosen_options.reject { |o| allowed_option_ids.include?(o.id) }
    if invalid.any?
      errors.add(:base, "escolhas de feature inválidas (não disponíveis para este personagem): #{invalid.map(&:name).join(', ')}")
    end

    # Valida a contagem por feature selecionável.
    chosen_by_feature = chosen_options.group_by { |o| o.feature_id }
    selectable.each do |feature|
      expected = feature.choice_count
      count = (chosen_by_feature[feature.id] || []).size
      next if count == expected

      errors.add(:base, "a feature #{feature.name} exige escolher exatamente #{expected} opção(ões) (escolhidas: #{count})")
    end
  end

  # Estado da ficha (Prioridade 2): HP atual não pode exceder o máximo nem ser
  # negativo; HP temporário >= 0; death saves entre 0 e 3.
  def state_values_valid
    if current_hp.present?
      if current_hp.negative?
        errors.add(:base, "o HP atual não pode ser negativo")
      elsif character_class.present? && current_hp > max_hit_points
        errors.add(:base, "o HP atual (#{current_hp}) não pode exceder o máximo (#{max_hit_points})")
      end
    end

    errors.add(:base, "o HP temporário não pode ser negativo") if temp_hp.to_i.negative?

    { copper: "cobre", silver: "prata", gold: "ouro" }.each do |attr, label|
      errors.add(:base, "moedas de #{label} não podem ser negativas") if self[attr].to_i.negative?
    end

    unless (0..3).cover?(death_save_successes.to_i)
      errors.add(:base, "sucessos em salvaguardas devem estar entre 0 e 3")
    end
    unless (0..3).cover?(death_save_failures.to_i)
      errors.add(:base, "falhas em salvaguardas devem estar entre 0 e 3")
    end
  end

  # Gasto de recursos de classe e de slots: inteiros >= 0, só de recursos/níveis
  # que o personagem realmente tem, e nunca acima do máximo atual. Chamado apenas
  # por CharactersController#update_state (não bloqueia edições como level up).
  def spent_values_valid
    resources = trackable_resources.to_h { |r| [ r[:name], r[:max] ] }
    check_spent(resources_spent, resources, "recurso") if resources_spent.present?

    slots = casting_spell_slots.to_h { |lvl, max| [ lvl.to_s, max ] }
    check_spent(spell_slots_spent, slots, "espaço de magia de nível") if spell_slots_spent.present?
  end

  def check_spent(spent, maxima, label)
    unless spent.is_a?(Hash)
      errors.add(:base, "gasto de #{label} inválido")
      return
    end

    spent.each do |key, value|
      max = maxima[key.to_s]
      if max.nil?
        errors.add(:base, "#{label} desconhecido: #{key}")
      elsif !value.is_a?(Integer) || value.negative?
        errors.add(:base, "gasto inválido para #{label} #{key}")
      elsif value > max
        errors.add(:base, "gasto de #{label} #{key} (#{value}) excede o máximo (#{max})")
      end
    end
  end

  # Remove zeros dos contadores de gasto (mantém o JSON enxuto).
  def compact_spent
    self.resources_spent = (resources_spent || {}).reject { |_, v| v.to_i <= 0 }
    self.spell_slots_spent = (spell_slots_spent || {}).reject { |_, v| v.to_i <= 0 }
  end
end
