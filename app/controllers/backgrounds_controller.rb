class BackgroundsController < ApplicationController
  # GET /backgrounds
  def index
    backgrounds = Background.order(:name)
    render json: backgrounds.map { |b| background_json(b) }
  end

  # GET /backgrounds/:id
  def show
    background = Background.find(params[:id])
    render json: background_json(background)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Antecedente não encontrado" }, status: :not_found
  end

  private

  def background_json(b)
    {
      id: b.id,
      name: b.name,
      feature_name: b.feature_name,
      feature_description: b.feature_description,
      skills: b.skills.map { |s| { id: s.id, name: s.name } },
      proficiencies: b.proficiencies.map { |p| { id: p.id, name: p.name } },
      language_choice_count: b.language_choice_count
    }
  end
end
