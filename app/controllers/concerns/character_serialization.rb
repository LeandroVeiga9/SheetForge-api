# Serialização compartilhada de Character em JSON, usada por CharactersController
# e CharacterItemsController. Depende de `request` (do controller) para montar a
# URL absoluta do avatar.
module CharacterSerialization
  extend ActiveSupport::Concern

  private

  def character_json(c)
    {
      id: c.id,
      name: c.name,
      level: c.level,
      ability_score_method: c.ability_score_method,
      race_id: c.race_id,
      subrace_id: c.subrace_id,
      character_class_id: c.character_class_id,
      subclass_id: c.subclass_id,
      background_id: c.background_id,
      alignment_id: c.alignment_id,
      speed: RulesEngine.new(c).speed,
      size: c.race&.size,
      # Estado da ficha (Prioridade 2).
      current_hp: c.effective_current_hp,
      temp_hp: c.temp_hp,
      death_save_successes: c.death_save_successes,
      death_save_failures: c.death_save_failures,
      copper: c.copper,
      silver: c.silver,
      gold: c.gold,
      # Gasto (não o restante): restante = derived máximo − gasto.
      resources_spent: c.effective_resources_spent,
      spell_slots_spent: c.effective_spell_slots_spent,
      spell_ids: c.spell_ids,
      spells: character_spells(c),
      feat_ids: c.feat_ids,
      avatar_url: avatar_url_for(c),
      asi_points_available: c.asi_points_available,
      ability_scores: {
        strength: c.strength,
        dexterity: c.dexterity,
        constitution: c.constitution,
        intelligence: c.intelligence,
        wisdom: c.wisdom,
        charisma: c.charisma
      },
      asi_scores: {
        strength: c.asi_strength,
        dexterity: c.asi_dexterity,
        constitution: c.asi_constitution,
        intelligence: c.asi_intelligence,
        wisdom: c.asi_wisdom,
        charisma: c.asi_charisma
      },
      final_scores: {
        strength: c.strength + c.asi_strength,
        dexterity: c.dexterity + c.asi_dexterity,
        constitution: c.constitution + c.asi_constitution,
        intelligence: c.intelligence + c.asi_intelligence,
        wisdom: c.wisdom + c.asi_wisdom,
        charisma: c.charisma + c.asi_charisma
      },
      features: c.derived_features.map { |f|
        { id: f.id, name: f.name, level: f.level, subclass_id: f.subclass_id, description: f.description }
      },
      selectable_features: c.selectable_features.map { |f|
        {
          id: f.id,
          name: f.name,
          level: f.level,
          choice_count: f.choice_count,
          options: f.feature_options.map { |o| { id: o.id, name: o.name, description: o.description } }
        }
      },
      feature_option_ids: c.chosen_feature_option_ids,
      skill_ids: c.skill_ids,
      language_ids: c.language_ids,
      proficiency_ids: c.chosen_proficiency_ids,
      languages: character_languages(c),
      racial_traits: (c.race&.traits || []).map { |t| { id: t.id, name: t.name, description: t.description } },
      items: c.character_items.includes(:equipment).map { |ci|
        { equipment_id: ci.equipment_id, name: ci.equipment.name, quantity: ci.quantity, equipped: ci.equipped }
      },
      derived: RulesEngine.new(c).summary,
      created_at: c.created_at,
      updated_at: c.updated_at
    }
  end

  # Magias escolhidas do personagem, com dados completos (nome, nível, escola,
  # descrição, etc.), ordenadas por nível e nome. Inclui truques (nível 0).
  def character_spells(c)
    c.spells.includes(:magic_school).order(:level, :name).map do |s|
      {
        id: s.id,
        name: s.name,
        level: s.level,
        school: s.magic_school&.name,
        casting_time: s.casting_time,
        range: s.range,
        duration: s.duration,
        components: {
          verbal: s.verbal,
          somatic: s.somatic,
          material: s.material,
          material_description: s.material_description
        },
        ritual: s.ritual,
        concentration: s.concentration,
        description: s.description
      }
    end
  end

  def character_languages(c)
    racial = c.race&.languages || []
    (c.languages.to_a + racial).uniq.map { |l| { id: l.id, name: l.name } }
  end

  def avatar_url_for(character)
    return nil unless character.avatar.attached?

    rails_blob_url(character.avatar, host: request.base_url)
  end
end
