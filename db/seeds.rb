# Popula os dados de regras (raças) a partir do SRD 5e (licença aberta / CC-BY-4.0),
# usando os JSON em db/seed_data/ extraídos do repositório 5e-bits/5e-database.
#
# Importa apenas dados MECÂNICOS (nomes, deslocamento, tamanho, bônus de atributo,
# idiomas e traços por nome). Textos descritivos não são importados.
#
# Idempotente: pode rodar várias vezes com `bin/rails db:seed`.

require "json"

SEED_DIR = Rails.root.join("db", "seed_data")

def load_json(file)
  JSON.parse(File.read(SEED_DIR.join(file)))
end

ActiveRecord::Base.transaction do
  # --- Raças ---
  races_data = load_json("races.json")
  race_by_index = {}

  # Descrições de traços raciais (SRD), indexadas por index e por nome.
  traits_data = load_json("5e-SRD-Traits.json")
  trait_desc_by_index = {}
  trait_desc_by_name = {}
  traits_data.each do |t|
    desc = Array(t["desc"]).join("\n\n")
    trait_desc_by_index[t["index"]] = desc
    trait_desc_by_name[t["name"]] = desc
  end

  races_data.each do |r|
    race = Race.find_or_initialize_by(name: r["name"])
    race.speed = r["speed"]
    race.size = r["size"]
    race.save!
    race_by_index[r["index"]] = race

    # Bônus de atributo (atributo como sigla string: str/dex/con/int/wis/cha)
    (r["ability_bonuses"] || []).each do |ab|
      ability = ab.dig("ability_score", "index")
      next unless Abilities::ALL.include?(ability)

      bonus = RaceAbilityBonus.find_or_initialize_by(race: race, ability: ability)
      bonus.bonus = ab["bonus"]
      bonus.save!
    end

    # Idiomas (catálogo único + junção N→N)
    race.languages = (r["languages"] || []).map do |l|
      Language.find_or_create_by!(name: l["name"])
    end

    # Traços (catálogo único + junção N→N). A descrição vem do SRD de traits.
    race.traits = (r["traits"] || []).map do |t|
      trait = Trait.find_or_initialize_by(name: t["name"])
      desc = trait_desc_by_index[t["index"]] || trait_desc_by_name[t["name"]]
      trait.description = desc if desc.present?
      trait.save!
      trait
    end
  end
  puts "Races: #{Race.count} | Languages: #{Language.count} | Traits: #{Trait.count}"

  # --- Subraças ---
  subraces_data = load_json("subraces.json")
  subraces_data.each do |s|
    parent = race_by_index[s.dig("race", "index")]
    next unless parent

    subrace = Subrace.find_or_initialize_by(name: s["name"])
    subrace.race = parent
    subrace.save!

    (s["ability_bonuses"] || []).each do |ab|
      ability = ab.dig("ability_score", "index")
      next unless Abilities::ALL.include?(ability)

      bonus = SubraceAbilityBonus.find_or_initialize_by(subrace: subrace, ability: ability)
      bonus.bonus = ab["bonus"]
      bonus.save!
    end
  end
  puts "Subraces: #{Subrace.count}"

  # --- Classes ---
  classes_data = load_json("classes.json")
  class_by_index = {}

  classes_data.each do |c|
    klass = CharacterClass.find_or_initialize_by(name: c["name"])
    klass.hit_die = c["hit_die"]
    # Atributo de conjuração (str/dex/con/int/wis/cha) quando a classe é
    # conjuradora; NULL para classes sem magia.
    klass.spellcasting_ability = c.dig("spellcasting", "spellcasting_ability", "index")
    klass.save!
    class_by_index[c["index"]] = klass

    # Salvamentos (atributos como sigla string)
    (c["saving_throws"] || []).each do |st|
      ability = st["index"]
      next unless Abilities::ALL.include?(ability)

      CharacterClassSavingThrow.find_or_create_by!(character_class: klass, ability: ability)
    end

    # Proficiências fixas (catálogo único + junção N→N)
    klass.proficiencies = (c["proficiencies"] || []).map do |p|
      Proficiency.find_or_create_by!(name: p["name"])
    end
  end
  puts "Classes: #{CharacterClass.count} | Proficiencies: #{Proficiency.count}"

  # --- Subclasses ---
  subclasses_data = load_json("subclasses_data.json")
  subclasses_data.each do |s|
    parent = class_by_index[s.dig("class", "index")]
    next unless parent

    subclass = Subclass.find_or_initialize_by(name: s["name"])
    subclass.character_class = parent
    subclass.save!
  end
  puts "Subclasses: #{Subclass.count}"

  # --- Spells ---
  # Lê o JSON do SRD (db/seed_data/spells.json) e popula as magias, incluindo
  # a descrição (campo "desc", parágrafos unidos). Escola como catálogo,
  # componentes como booleanos, relação N→N com classes.
  spells_data = load_json("spells.json")
  spells_data.each do |sp|
    school = MagicSchool.find_or_create_by!(name: sp.dig("school", "name"))

    components = sp["components"] || []
    spell = Spell.find_or_initialize_by(name: sp["name"])
    spell.magic_school = school
    spell.level = sp["level"]
    spell.casting_time = sp["casting_time"]
    spell.range = sp["range"]
    spell.duration = sp["duration"]
    spell.verbal = components.include?("V")
    spell.somatic = components.include?("S")
    spell.material = components.include?("M")
    spell.material_description = sp["material"]
    spell.ritual = sp["ritual"] || false
    spell.concentration = sp["concentration"] || false
    spell.description = Array(sp["desc"]).join("\n\n")
    spell.save!

    # Classes que podem conjurar a magia (N→N)
    classes = (sp["classes"] || []).filter_map { |c| class_by_index[c["index"]] }
    spell.character_classes = classes
  end
  puts "Spells: #{Spell.count} | MagicSchools: #{MagicSchool.count}"

  # --- Skills ---
  # Lê o JSON do SRD (db/seed_data/skills.json): nome, atributo associado
  # (enum string) e descrição (campo "desc", parágrafos unidos).
  skills_data = load_json("skills.json")
  skill_by_index = {}
  skills_data.each do |sk|
    ability = sk.dig("ability_score", "index")
    next unless Abilities::ALL.include?(ability)

    skill = Skill.find_or_initialize_by(name: sk["name"])
    skill.ability = ability
    skill.description = Array(sk["desc"]).join("\n\n")
    skill.save!
    skill_by_index[sk["index"]] = skill
  end
  puts "Skills: #{Skill.count}"

  # --- Alignments ---
  # Lista fixa dos 9 alinhamentos de D&D 5e (não vem de JSON externo).
  alignments = [
    [ "Lawful Good", "LG" ], [ "Neutral Good", "NG" ], [ "Chaotic Good", "CG" ],
    [ "Lawful Neutral", "LN" ], [ "True Neutral", "N" ], [ "Chaotic Neutral", "CN" ],
    [ "Lawful Evil", "LE" ], [ "Neutral Evil", "NE" ], [ "Chaotic Evil", "CE" ]
  ]
  alignments.each do |name, abbr|
    a = Alignment.find_or_initialize_by(name: name)
    a.abbreviation = abbr
    a.save!
  end
  puts "Alignments: #{Alignment.count}"

  # --- Backgrounds ---
  # SRD: apenas Acolyte. Importa nome e a feature de background (nome + desc).
  backgrounds_data = load_json("5e-SRD-Backgrounds.json")
  backgrounds_data.each do |b|
    bg = Background.find_or_initialize_by(name: b["name"])
    bg.feature_name = b.dig("feature", "name")
    bg.feature_description = Array(b.dig("feature", "desc")).join("\n\n")
    bg.save!
  end
  puts "Backgrounds: #{Background.count}"

  # --- Backgrounds extras (planilha importada) ---
  # Nome + perícias fixas (quando concretas) + ferramentas/proficiências fixas +
  # language_choice_count. Perícias/ferramentas "à escolha" não são fixadas
  # (o modelo não tem camada de escolha de background). feature_description é um
  # texto curto de RP (genérico) — a história real é do jogador. Idempotente.
  backgrounds_extra = load_json("backgrounds_extra.json")
  bg_extra_count = 0
  backgrounds_extra.each do |b|
    # Acolyte já vem do SRD com a feature oficial; não sobrescrever.
    next if b["name"] == "Acolyte"

    bg = Background.find_or_initialize_by(name: b["name"])
    bg.feature_name = b["feature_name"]
    bg.feature_description = b["feature_description"]
    bg.language_choice_count = b["language_choice_count"].to_i
    bg.save!

    bg.skills = (b["skills"] || []).filter_map { |n| Skill.find_by(name: n) }.uniq
    bg.proficiencies = (b["proficiencies"] || [])
      .map { |n| Proficiency.find_or_create_by!(name: n) }.uniq
    bg_extra_count += 1
  end
  puts "Backgrounds extras: #{bg_extra_count} (Backgrounds total: #{Background.count})"

  # --- Feats ---
  # SRD: apenas Grappler (pré-requisito Força >= 13). Pré-requisito de atributo
  # modelado como (ability, min_score); demais pré-requisitos ignorados.
  feats_data = load_json("5e-SRD-Feats.json")
  feats_data.each do |f|
    feat = Feat.find_or_initialize_by(name: f["name"])
    feat.description = Array(f["desc"]).join("\n\n")
    prereq = (f["prerequisites"] || []).find { |p| p["ability_score"] }
    feat.prerequisite_ability = prereq&.dig("ability_score", "index")
    feat.prerequisite_min_score = prereq&.dig("minimum_score")
    feat.save!
  end
  puts "Feats: #{Feat.count}"

  # --- Features ---
  # Catálogo derivado de classe/subclasse/nível (read-only). Mapeia a classe e
  # a subclasse pelos índices do SRD.
  subclass_by_index = {}
  load_json("subclasses_data.json").each do |s|
    sub = Subclass.find_by(name: s["name"])
    subclass_by_index[s["index"]] = sub if sub
  end

  features_data = load_json("5e-SRD-Features.json")
  features_data.each do |f|
    klass = class_by_index[f.dig("class", "index")]
    next unless klass

    subclass = f["subclass"] ? subclass_by_index[f.dig("subclass", "index")] : nil

    # A chave inclui a subclasse (igual ao índice único name+classe+subclasse).
    # Buscar só por nome+classe fazia o SRD "roubar" features homônimas de
    # subclasses do Xanathar/extras (ex.: Domain Spells, Oath Spells, Channel
    # Divinity), zerando o subclass_id delas e gerando duplicatas a cada seed.
    feature = Feature.find_or_initialize_by(name: f["name"], character_class: klass, subclass: subclass)
    feature.description = Array(f["desc"]).join("\n\n")
    feature.level = f["level"]
    feature.subclass = subclass
    feature.save!
  end
  puts "Features: #{Feature.count}"

  # --- Opções de feature (escolhas do jogador) ---
  # O SRD modela o "Fighting Style" como uma feature-pai ("Fighting Style") e as
  # variantes como features irmãs ("Fighting Style: Archery", etc.). Aqui
  # convertemos: a feature-pai vira selecionável (choice_count = 1) e cada
  # variante vira uma FeatureOption, reaproveitando sua descrição.
  Feature.where(name: "Fighting Style").find_each do |parent|
    variants = Feature.where(character_class_id: parent.character_class_id)
                      .where("name LIKE ?", "Fighting Style: %")
    next if variants.empty?

    parent.update!(choice_count: 1)
    variants.each do |variant|
      option_name = variant.name.sub(/\AFighting Style:\s*/, "")
      opt = FeatureOption.find_or_initialize_by(feature: parent, name: option_name)
      opt.description = variant.description
      opt.save!
    end
  end
  puts "FeatureOptions: #{FeatureOption.count} (features selecionáveis: #{Feature.selectable.count})"

  # --- Guia de Xanathar: subclasses + features ---
  # Fonte: dados estruturados do PCGen (xgte), convertidos para JSON em
  # db/seed_data/xanathar_subclasses.json. Cada subclasse vincula-se à classe
  # existente (por nome em inglês) e cria uma Feature por nível (recebe tudo;
  # não há escolha). Idempotente: find_or_initialize_by por nome.
  xanathar_subclasses = load_json("xanathar_subclasses.json")
  xgte_sub_count = 0
  xgte_feat_count = 0
  xanathar_subclasses.each do |s|
    klass = CharacterClass.find_by(name: s["character_class"])
    unless klass
      puts "  [Xanathar] classe não encontrada: #{s["character_class"]} (pulando #{s["name"]})"
      next
    end

    # Casa por nome SEM diferenciar caixa: bancos antigos tinham "DIVINE SOUL"
    # (corrigido pela migration TitleCaseXanatharNames). Assim o seed nunca
    # duplica se rodar antes da migration; ele também normaliza o nome.
    subclass = Subclass.where("lower(name) = ?", s["name"].downcase).first_or_initialize
    subclass.name = s["name"]
    subclass.character_class = klass
    subclass.save!
    xgte_sub_count += 1

    (s["features"] || []).each do |ft|
      next if ft["level"].blank?

      feature = Feature.where(character_class: klass, subclass: subclass)
                       .where("lower(name) = ?", ft["name"].downcase)
                       .first_or_initialize
      feature.name = ft["name"]
      feature.level = ft["level"]
      feature.description = ft["description"]
      feature.save!
      xgte_feat_count += 1
    end
  end
  puts "Xanathar subclasses: #{xgte_sub_count} | features: #{xgte_feat_count}"

  # --- Subclasses extras (Bladesinger, Eldritch Knight) ---
  # db/seed_data/extra_subclasses.json. A classe é resolvida por NOME
  # ("character_class"), nunca por id. Cria uma Feature por nível (recebe tudo;
  # não há escolha). Idempotente: find_or_initialize_by.
  extra_subclasses = load_json("extra_subclasses.json")
  extra_sub_count = 0
  extra_feat_count = 0
  extra_subclasses.each do |s|
    klass = CharacterClass.find_by(name: s["character_class"])
    unless klass
      puts "  [Extras] classe não encontrada: #{s["character_class"]} (pulando #{s["name"]})"
      next
    end

    subclass = Subclass.find_or_initialize_by(name: s["name"])
    subclass.character_class = klass
    subclass.save!
    extra_sub_count += 1

    (s["features"] || []).each do |ft|
      next if ft["level"].blank?

      feature = Feature.find_or_initialize_by(
        name: ft["name"], character_class: klass, subclass: subclass
      )
      feature.level = ft["level"]
      feature.description = ft["description"]
      feature.save!
      extra_feat_count += 1
    end
  end
  puts "Subclasses extras: #{extra_sub_count} | features: #{extra_feat_count}"

  # --- Conjuração por subclasse (Eldritch Knight) ---
  # db/seed_data/subclass_spellcasting.json → subclasses.spellcasting (jsonb).
  # Tabela por nível (truques, magias conhecidas, slots), atributo, lista de
  # magias de origem e restrição de escolas. Idempotente (sobrescreve o jsonb).
  subclass_casting_count = 0
  load_json("subclass_spellcasting.json").each do |entry|
    klass = CharacterClass.find_by(name: entry["character_class"])
    subclass = klass && Subclass.find_by(name: entry["subclass"], character_class_id: klass.id)
    unless subclass
      puts "  [Conjuração] subclasse não encontrada: #{entry["subclass"]} (pulando)"
      next
    end

    subclass.update!(spellcasting: entry["spellcasting"])
    subclass_casting_count += 1
  end
  puts "Subclasses conjuradoras: #{subclass_casting_count}"

  # --- Guia de Xanathar: feats (Talentos Raciais) ---
  # Todos têm pré-requisito de RAÇA. O modelo Feat só valida pré-requisito de
  # ATRIBUTO (prerequisite_ability/min_score), então o pré-requisito de raça é
  # preservado apenas no texto da descrição (prefixo "Prerequisite: ...") e NÃO
  # é validado pelo motor. Idempotente por nome.
  xanathar_feats = load_json("xanathar_feats.json")
  xgte_feat_total = 0
  xanathar_feats.each do |ft|
    feat = Feat.find_or_initialize_by(name: ft["name"])
    desc = ft["description"].to_s
    if ft["prerequisite_text"].present?
      desc = "Pré-requisito: #{ft["prerequisite_text"]}\n\n#{desc}"
    end
    feat.description = desc
    # Pré-requisito de raça: lista de raças aceitas (OR) + texto original.
    feat.prerequisite_races = ft["prerequisite_races"] || []
    feat.prerequisite_text = ft["prerequisite_text"]
    # Pré-requisito de atributo: não se aplica aos Talentos Raciais (todos são
    # de raça). Mantém nil.
    feat.save!
    xgte_feat_total += 1
  end
  puts "Xanathar feats: #{xgte_feat_total}"

  # --- Guia de Xanathar: magias ---
  # 95 magias novas do livro. Escola como catálogo (MagicSchool), componentes
  # V/S/M como booleanos, relação N→N com classes (quando a fonte informa).
  # Idempotente por nome. Marcadas com ⚠️ na revisão: magias cujo campo de
  # componentes veio corrompido na fonte (assumidas como Somáticas).
  xanathar_spells = load_json("xanathar_spells.json")
  xgte_spell_total = 0
  xanathar_spells.each do |sp|
    school = MagicSchool.find_or_create_by!(name: sp["school"].presence || "Unknown")

    spell = Spell.find_or_initialize_by(name: sp["name"])
    spell.magic_school = school
    spell.level = sp["level"]
    spell.casting_time = sp["casting_time"]
    spell.range = sp["range"]
    spell.duration = sp["duration"]
    spell.verbal = sp["verbal"]
    spell.somatic = sp["somatic"]
    spell.material = sp["material"]
    spell.material_description = sp["material_description"]
    spell.ritual = sp["ritual"]
    spell.concentration = sp["concentration"]
    spell.description = sp["description"]
    spell.save!

    # Associação N→N com classes (nomes em inglês batem com os nossos).
    classes = (sp["classes"] || []).filter_map { |cn| CharacterClass.find_by(name: cn) }
    spell.character_classes = classes if classes.any?

    xgte_spell_total += 1
  end
  puts "Xanathar spells: #{xgte_spell_total}"

  # --- Volo's Guide to Monsters: raças + subraças + traços ---
  # Fonte: PCGen (.lst) convertido para db/seed_data/volo_races.json.
  # Cria Race (speed/size), bônus de atributo (inclui negativos, ex.: Kobold
  # STR -2), idiomas fixos (races_languages), traços raciais (Trait + races_traits)
  # e subraças (ex.: Aasimar Protector/Scourge/Fallen) com seus bônus/traços.
  # Idempotente por nome.
  volo_races = load_json("volo_races.json")
  volo_race_count = 0
  volo_races.each do |r|
    race = Race.find_or_initialize_by(name: r["name"])
    race.speed = r["speed"]
    race.size = r["size"]
    race.save!
    volo_race_count += 1

    # Bônus de atributo (recria o conjunto para idempotência).
    race.race_ability_bonuses.destroy_all
    (r["ability_bonuses"] || []).each do |b|
      race.race_ability_bonuses.create!(ability: b["ability"], bonus: b["bonus"])
    end

    # Idiomas fixos concedidos pela raça.
    race.languages = (r["languages"] || []).map { |ln| Language.find_or_create_by!(name: ln) }

    # Traços raciais (catálogo Trait + junção).
    race.traits = (r["traits"] || []).map do |t|
      trait = Trait.find_or_initialize_by(name: t["name"])
      trait.description = t["description"]
      trait.save!
      trait
    end

    # Subraças.
    (r["subraces"] || []).each do |s|
      sub = Subrace.find_or_initialize_by(name: s["name"])
      sub.race = race
      sub.save!
      sub.subrace_ability_bonuses.destroy_all
      (s["ability_bonuses"] || []).each do |b|
        sub.subrace_ability_bonuses.create!(ability: b["ability"], bonus: b["bonus"])
      end
    end
  end
  puts "Volo races: #{volo_race_count} (Races total: #{Race.count}, Subraces: #{Subrace.count})"

  # --- Volo's Guide: magias ---
  # ⚠️ Wall of Water: a fonte não traz a escola; definida como Evocation (PHB/VGM).
  volo_spells = load_json("volo_spells.json")
  volo_spell_count = 0
  volo_spells.each do |sp|
    school = MagicSchool.find_or_create_by!(name: sp["school"].presence || "Unknown")
    spell = Spell.find_or_initialize_by(name: sp["name"])
    spell.magic_school = school
    spell.level = sp["level"]
    spell.casting_time = sp["casting_time"]
    spell.range = sp["range"]
    spell.duration = sp["duration"]
    spell.verbal = sp["verbal"]
    spell.somatic = sp["somatic"]
    spell.material = sp["material"]
    spell.material_description = sp["material_description"]
    spell.ritual = sp["ritual"]
    spell.concentration = sp["concentration"]
    spell.description = sp["description"]
    spell.save!
    classes = (sp["classes"] || []).filter_map { |cn| CharacterClass.find_by(name: cn) }
    spell.character_classes = classes if classes.any?
    volo_spell_count += 1
  end
  puts "Volo spells: #{volo_spell_count}"

  # --- Tasha's Cauldron: classe Artificer ---
  # Meio-conjurador por Inteligência que PREPARA magias e conjura já no nível 1.
  # class_levels (prof bonus, cantrips, slots) montados a partir da tabela oficial
  # (TCoE); features base + subclasses (Alchemist/Armorer/Artillerist/Battle Smith)
  # com descrição da fonte. Idempotente.
  art = load_json("tasha_artificer.json")
  artificer = CharacterClass.find_or_initialize_by(name: art["name"])
  artificer.hit_die = art["hit_die"]
  artificer.spellcasting_ability = art["spellcasting_ability"]
  artificer.skill_choice_count = art["skill_choice_count"]
  artificer.save!

  # Salvamentos.
  (art["saving_throws"] || []).each do |ab|
    CharacterClassSavingThrow.find_or_create_by!(character_class: artificer, ability: ab)
  end
  # Perícias à escolha.
  artificer.skill_options = (art["skill_options"] || []).filter_map { |n| Skill.find_by(name: n) }
  # Proficiências fixas.
  artificer.proficiencies = (art["proficiencies"] || []).map { |n| Proficiency.find_or_create_by!(name: n) }
  artificer.save!

  # Tabela de níveis (prof bonus + cantrips + slots).
  (art["class_levels"] || []).each do |cl|
    rec = ClassLevel.find_or_initialize_by(character_class: artificer, level: cl["level"])
    rec.prof_bonus = cl["prof_bonus"]
    rec.cantrips_known = cl["cantrips_known"]
    rec.spells_known = nil # Artificer prepara (não "conhece" lista fixa)
    (1..9).each { |n| rec.public_send("spell_slots_level_#{n}=", cl.dig("spell_slots", n.to_s).to_i) }
    rec.save!
  end

  # Features base da classe.
  (art["features"] || []).each do |ft|
    feature = Feature.find_or_initialize_by(name: ft["name"], character_class: artificer, subclass: nil)
    feature.level = ft["level"]
    feature.description = ft["description"]
    feature.save!
  end

  # Subclasses (especialistas) + suas features por nível.
  (art["subclasses"] || []).each do |s|
    sub = Subclass.find_or_initialize_by(name: s["name"])
    sub.character_class = artificer
    sub.save!
    (s["features"] || []).each do |ft|
      next if ft["level"].blank?

      feature = Feature.find_or_initialize_by(name: ft["name"], character_class: artificer, subclass: sub)
      feature.level = ft["level"]
      feature.description = ft["description"]
      feature.save!
    end
  end
  puts "Artificer: níveis=#{artificer.class_levels.count} features=#{Feature.where(character_class: artificer).count} subclasses=#{artificer.subclasses.count}"

  # --- Tasha's Cauldron: magias novas + spell list do Artificer ---
  tasha_spells = load_json("tasha_spells.json")
  tasha_spell_count = 0
  tasha_spells.each do |sp|
    school = MagicSchool.find_or_create_by!(name: sp["school"].presence || "Unknown")
    spell = Spell.find_or_initialize_by(name: sp["name"])
    spell.magic_school = school
    spell.level = sp["level"]
    spell.casting_time = sp["casting_time"]
    spell.range = sp["range"]
    spell.duration = sp["duration"]
    spell.verbal = sp["verbal"]
    spell.somatic = sp["somatic"]
    spell.material = sp["material"]
    spell.material_description = sp["material_description"]
    spell.ritual = sp["ritual"]
    spell.concentration = sp["concentration"]
    spell.description = sp["description"]
    spell.save!
    classes = (sp["classes"] || []).filter_map { |cn| CharacterClass.find_by(name: cn) }
    spell.character_classes = (spell.character_classes + classes).uniq if classes.any?
    tasha_spell_count += 1
  end
  puts "Tasha spells (novas): #{tasha_spell_count}"

  # Spell list do Artificer: associações a magias JÁ existentes (nome → classe).
  artificer_spell_list = load_json("tasha_artificer_spelllist.json")
  art_assoc = 0
  artificer_spell_list.each do |name|
    spell = Spell.where("LOWER(name) = ?", name.downcase).first
    next unless spell

    unless spell.character_classes.include?(artificer)
      spell.character_classes << artificer
      art_assoc += 1
    end
  end
  puts "Artificer spell list: #{art_assoc} magias associadas (não encontradas são ignoradas)"

  # --- Tasha's Cauldron: feats ---
  # Pré-requisitos (quando houver) são de FEATURE/proficiência (não raça nem
  # atributo), preservados no texto da descrição e NÃO validados pelo motor.
  tasha_feats = load_json("tasha_feats.json")
  tasha_feat_count = 0
  tasha_feats.each do |ft|
    feat = Feat.find_or_initialize_by(name: ft["name"])
    desc = ft["description"].to_s
    if ft["prerequisite_text"].present?
      desc = "Pré-requisito: #{ft["prerequisite_text"]}\n\n#{desc}"
      feat.prerequisite_text = ft["prerequisite_text"]
    end
    feat.description = desc
    feat.save!
    tasha_feat_count += 1
  end
  puts "Tasha feats: #{tasha_feat_count}"

  # --- Equipment ---
  # Catálogo de equipamentos do SRD (armas, armaduras, equipamento de aventura,
  # ferramentas, montarias). Importa campos mecânicos usados no motor de regras.
  equipment_data = load_json("5e-SRD-Equipment.json")
  equipment_by_index = {}
  equipment_data.each do |e|
    eq = Equipment.find_or_initialize_by(name: e["name"])
    eq.category = e.dig("equipment_category", "index")
    eq.cost_quantity = e.dig("cost", "quantity")
    eq.cost_unit = e.dig("cost", "unit")
    eq.weight = e["weight"]

    # Arma
    eq.weapon_category = e["weapon_category"]
    eq.weapon_range = e["weapon_range"]
    eq.damage_dice = e.dig("damage", "damage_dice")
    eq.damage_type = e.dig("damage", "damage_type", "name")
    eq.properties = (e["properties"] || []).filter_map { |p| p["index"] }
    eq.versatile_damage_dice = e.dig("two_handed_damage", "damage_dice")

    # Armadura
    eq.armor_category = e["armor_category"]
    eq.armor_base = e.dig("armor_class", "base")
    eq.armor_dex_bonus = e.dig("armor_class", "dex_bonus") || false
    eq.armor_max_dex_bonus = e.dig("armor_class", "max_bonus")
    eq.str_minimum = e["str_minimum"]
    eq.stealth_disadvantage = e["stealth_disadvantage"] || false

    eq.save!
    equipment_by_index[e["index"]] = eq
  end

  # Arma customizada (fora do SRD): Guandao — arma marcial corpo a corpo,
  # 1d10 cortante (polearm no estilo glaive).
  guandao = Equipment.find_or_initialize_by(name: "Guandao")
  guandao.category = "weapon"
  guandao.weapon_category = "Martial"
  guandao.weapon_range = "Melee"
  guandao.damage_dice = "1d10"
  guandao.damage_type = "Slashing"
  guandao.cost_quantity = 20
  guandao.cost_unit = "gp"
  guandao.weight = 6
  guandao.save!
  equipment_by_index["guandao"] = guandao

  puts "Equipment: #{Equipment.count}"

  # --- Equipamento inicial fixo por classe ---
  # Usa o campo "starting_equipment" do classes.json (itens garantidos; as
  # escolhas "starting_equipment_options" não são aplicadas automaticamente).
  classes_data.each do |c|
    klass = class_by_index[c["index"]]
    next unless klass

    (c["starting_equipment"] || []).each do |se|
      idx = se.dig("equipment", "index")
      eq = equipment_by_index[idx]
      next unless eq

      cse = ClassStartingEquipment.find_or_initialize_by(character_class: klass, equipment: eq)
      cse.quantity = se["quantity"] || 1
      cse.save!
    end
  end
  puts "ClassStartingEquipment: #{ClassStartingEquipment.count}"

  # --- Progressão por nível (prof bonus + slots de magia) ---
  levels_data = load_json("5e-SRD-Levels.json")
  levels_data.each do |l|
    klass = class_by_index[l.dig("class", "index")]
    next unless klass
    # O SRD inclui entradas específicas de subclasse (ex.: Bardo níveis 3/6/14)
    # SEM dados de conjuração. A tabela class_levels é por classe, então
    # ignoramos as entradas de subclasse para não zerar cantrips/spells/slots
    # dos níveis base.
    next if l["subclass"].present?

    cl = ClassLevel.find_or_initialize_by(character_class: klass, level: l["level"])
    cl.prof_bonus = l["prof_bonus"]
    sc = l["spellcasting"] || {}
    cl.cantrips_known = sc["cantrips_known"]
    cl.spells_known = sc["spells_known"]
    (1..9).each do |n|
      cl.public_send("spell_slots_level_#{n}=", sc["spell_slots_level_#{n}"] || 0)
    end
    cl.save!
  end
  puts "ClassLevels: #{ClassLevel.count}"

  # --- Proficiências: escolhas de perícia da classe ---
  # Resolve "skill-athletics" -> Skill pelo índice ("athletics").
  resolve_skill = ->(prof_index) {
    return nil unless prof_index&.start_with?("skill-")

    skill_by_index[prof_index.sub(/\Askill-/, "")]
  }

  classes_data.each do |c|
    klass = class_by_index[c["index"]]
    next unless klass

    # Primeiro bloco de proficiency_choices cujas opções são perícias.
    skill_block = (c["proficiency_choices"] || []).find do |block|
      (block.dig("from", "options") || []).any? { |o| o.dig("item", "index").to_s.start_with?("skill-") }
    end
    next unless skill_block

    klass.skill_choice_count = skill_block["choose"] || 0
    options = (skill_block.dig("from", "options") || []).filter_map { |o| resolve_skill.call(o.dig("item", "index")) }
    klass.skill_options = options.uniq
    klass.save!
  end
  puts "Class skill options: #{CharacterClass.where("skill_choice_count > 0").count} classes com escolha"

  # Escolha de ferramentas/instrumentos da classe (blocos não-perícia).
  classes_data.each do |c|
    klass = class_by_index[c["index"]]
    next unless klass

    tool_block = (c["proficiency_choices"] || []).find do |block|
      opts = block.dig("from", "options") || []
      opts.any? && opts.none? { |o| o.dig("item", "index").to_s.start_with?("skill-") }
    end
    klass.update!(tool_choice_count: tool_block ? (tool_block["choose"] || 0) : 0)
  end
  puts "Class tool choices: #{CharacterClass.where("tool_choice_count > 0").count} classes"

  # --- Proficiências fixas de background (perícias + ferramentas/instrumentos) ---
  backgrounds_data.each do |b|
    bg = Background.find_by(name: b["name"])
    next unless bg

    sp = b["starting_proficiencies"] || []
    bg.skills = sp.filter_map { |p| resolve_skill.call(p["index"]) }.uniq
    # Não-perícia vira Proficiency (catálogo por nome).
    non_skills = sp.reject { |p| p["index"].to_s.start_with?("skill-") }
    bg.proficiencies = non_skills.map { |p| Proficiency.find_or_create_by!(name: p["name"]) }.uniq
    bg.language_choice_count = b.dig("language_options", "choose") || 0
    bg.save!
  end
  puts "Background skills vinculadas"

  # --- Proficiências fixas de raça (perícias + armas/ferramentas) ---
  races_data.each do |r|
    race = race_by_index[r["index"]]
    next unless race

    sp = r["starting_proficiencies"] || []
    race.skills = sp.filter_map { |p| resolve_skill.call(p["index"]) }.uniq
    non_skills = sp.reject { |p| p["index"].to_s.start_with?("skill-") }
    race.proficiencies = non_skills.map { |p| Proficiency.find_or_create_by!(name: p["name"]) }.uniq
    race.language_choice_count = r.dig("language_options", "choose") || 0
    race.save!
  end
  puts "Race skills/proficiencies vinculadas"

  # --- Perícias FIXAS de raça (SRD + Volo) ---
  # O races.json do SRD não traz starting_proficiencies, então as perícias
  # automáticas de raça (ex.: Elfo → Perception, Meio-Orc → Intimidation) não
  # eram populadas. Este mapa garante as perícias fixas (não as "à escolha",
  # que o modelo não suporta). Mescla com o que já houver. Idempotente.
  race_fixed_skills = load_json("race_fixed_skills.json")
  rfs_count = 0
  race_fixed_skills.each do |race_name, skill_names|
    race = Race.find_by(name: race_name)
    next unless race

    skills = skill_names.filter_map { |n| Skill.find_by(name: n) }
    race.skills = (race.skills + skills).uniq
    race.save!
    rfs_count += skills.size
  end
  puts "Race perícias fixas: #{rfs_count} vínculos"
end

puts "Seed concluído."
