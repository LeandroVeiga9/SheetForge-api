class FeatsController < ApplicationController
  # GET /feats
  def index
    feats = Feat.order(:name)
    render json: feats.map { |f| feat_json(f) }
  end

  # GET /feats/:id
  def show
    feat = Feat.find(params[:id])
    render json: feat_json(feat)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Feat não encontrado" }, status: :not_found
  end

  private

  def feat_json(f)
    {
      id: f.id,
      name: f.name,
      description: f.description,
      prerequisite: prerequisite_json(f),
      prerequisite_races: f.prerequisite_races,
      prerequisite_text: f.prerequisite_text
    }
  end

  # Pré-requisito de atributo (ou nil quando não há).
  def prerequisite_json(f)
    return nil if f.prerequisite_ability.blank?

    { ability: f.prerequisite_ability, min_score: f.prerequisite_min_score }
  end
end
