class RacesController < ApplicationController
  # GET /races
  def index
    races = Race.includes(:race_ability_bonuses, :languages, :traits, subraces: :subrace_ability_bonuses)
                .order(:name)
    render json: races.map { |race| race_json(race) }
  end

  # GET /races/:id
  def show
    race = Race.find(params[:id])
    render json: race_json(race)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Raça não encontrada" }, status: :not_found
  end

  private

  def race_json(race)
    {
      id: race.id,
      name: race.name,
      speed: race.speed,
      size: race.size,
      ability_bonuses: race.race_ability_bonuses.map { |b| { ability: b.ability, bonus: b.bonus } },
      languages: race.languages.map { |l| { id: l.id, name: l.name } },
      language_choice_count: race.language_choice_count,
      skills: race.skills.map { |s| { id: s.id, name: s.name } },
      proficiencies: race.proficiencies.map { |p| { id: p.id, name: p.name } },
      traits: race.traits.map { |t| { id: t.id, name: t.name, description: t.description } },
      subraces: race.subraces.map do |sr|
        {
          id: sr.id,
          name: sr.name,
          ability_bonuses: sr.subrace_ability_bonuses.map { |b| { ability: b.ability, bonus: b.bonus } }
        }
      end
    }
  end
end
