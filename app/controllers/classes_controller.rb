class ClassesController < ApplicationController
  # GET /classes
  def index
    classes = CharacterClass.includes(:character_class_saving_throws, :proficiencies, :subclasses, :class_levels)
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
      subclasses: klass.subclasses.map { |s| { id: s.id, name: s.name } }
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
      levels: levels
    }
  end
end
