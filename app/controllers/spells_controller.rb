class SpellsController < ApplicationController
  # GET /spells
  # Filtros opcionais: ?level=3  e/ou  ?class_id=:id
  def index
    spells = Spell.includes(:magic_school, :character_classes).order(:level, :name)
    spells = spells.where(level: params[:level]) if params[:level].present?

    if params[:class_id].present?
      spells = spells.joins(:character_classes).where(character_classes: { id: params[:class_id] })
    end

    render json: spells.map { |s| spell_json(s) }
  end

  # GET /spells/:id
  def show
    spell = Spell.includes(:magic_school, :character_classes).find(params[:id])
    render json: spell_json(spell)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Magia não encontrada" }, status: :not_found
  end

  private

  def spell_json(spell)
    {
      id: spell.id,
      name: spell.name,
      level: spell.level,
      school: spell.magic_school.name,
      casting_time: spell.casting_time,
      range: spell.range,
      duration: spell.duration,
      components: {
        verbal: spell.verbal,
        somatic: spell.somatic,
        material: spell.material,
        material_description: spell.material_description
      },
      ritual: spell.ritual,
      concentration: spell.concentration,
      description: spell.description,
      classes: spell.character_classes.map { |c| { id: c.id, name: c.name } }
    }
  end
end
