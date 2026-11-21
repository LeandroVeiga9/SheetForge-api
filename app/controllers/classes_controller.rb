class ClassesController < ApplicationController
  # GET /classes
  def index
    classes = CharacterClass.includes(:character_class_saving_throws, :proficiencies, :class_levels, subclasses: :features)
                            .order(:name)
    render json: classes.map { |klass| class_json(klass) }
  end

  # GET /classes/:id
  def show
    klass = CharacterClass.find(params[:id])
    render json: class_json(klass)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Classe não encontrada" }, status: :not_found
  end

  private

  def class_json(klass)
    {
      id: klass.id,
      name: klass.name,
      hit_die: klass.hit_die,
      spellcaster: klass.spellcaster?,
      spellcasting_ability: klass.spellcasting_ability,
      asi_levels: AsiRules.asi_levels_for(klass.name),
      saving_throws: klass.character_class_saving_throws.map(&:ability),
      proficiencies: klass.proficiencies.map { |p| { id: p.id, name: p.name } },
      skill_choices: {
        count: klass.skill_choice_count,
        options: klass.skill_options.order(:name).map { |s| { id: s.id, name: s.name } }
      },
      tool_choice_count: klass.tool_choice_count,
      spellcasting: spellcasting_json(klass),
      starting_equipment: klass.class_starting_equipments.includes(:equipment).map { |se|
        { equipment_id: se.equipment_id, name: se.equipment.name, quantity: se.quantity }
      },
      subclasses: klass.subclasses.map { |s|
        {
          id: s.id,
          name: s.name,
          spellcasting: subclass_spellcasting_json(s),
          # Subclasse não tem texto próprio; a descrição no app é composta
          # das suas features (ordenadas por nível).
          features: s.features.sort_by { |f| [ f.level.to_i, f.name ] }.map { |f|
            { level: f.level, name: f.name, description: f.description }
          }
        }
      }
    }
  end

  # Dados de conjuração para a tela de criação limitar a seleção de magias.
  # - prepared=true: o limite de magias é calculado no cliente como
  #   (mod do atributo + nível de conjuração); half_caster usa nível/2.
  # - prepared=false (known casters): usa spells_known da tabela por nível.
  # Retorna nil para classes não conjuradoras.
  def spellcasting_json(klass)
    return nil unless klass.spellcaster?

    levels = klass.class_levels.order(:level).map do |cl|
      {
        level: cl.level,
        cantrips_known: cl.cantrips_known.to_i,
        spells_known: cl.spells_known,
        max_spell_level: cl.max_spell_level
      }
    end
    {
      ability: klass.spellcasting_ability,
      prepared: SpellcastingRules.prepared?(klass.name),
      half_caster: SpellcastingRules::HALF_CASTERS.include?(klass.name),
      spell_list_class_id: klass.id,
      levels: levels
    }
  end

  # Conjuração concedida por uma subclasse (ex.: Eldritch Knight). Mesmo formato
  # de spellcasting_json; só lista os níveis em que a subclasse já conjura.
  # spell_list_class_id = classe de onde saem as magias (ex.: Wizard).
  # restricted_schools/unrestricted_levels: restrição de escolas (a maioria das
  # magias deve ser dessas escolas; +1 livre em cada nível de unrestricted_levels).
  def subclass_spellcasting_json(subclass)
    return nil unless subclass.spellcaster?

    {
      ability: subclass.spellcasting_ability,
      prepared: subclass.spellcasting["prepared"] ? true : false,
      half_caster: false,
      spell_list_class_id: subclass.spell_list_class&.id,
      restricted_schools: subclass.restricted_schools,
      unrestricted_levels: Array(subclass.spellcasting["unrestricted_levels"]),
      levels: subclass.spellcasting_levels.map { |r|
        {
          level: r["level"],
          cantrips_known: r["cantrips_known"].to_i,
          spells_known: r["spells_known"],
          max_spell_level: subclass.max_spell_level(r["level"])
        }
      }
    }
  end
end
