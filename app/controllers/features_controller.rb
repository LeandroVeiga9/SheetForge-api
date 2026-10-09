class FeaturesController < ApplicationController
  # GET /features
  # Filtros opcionais: ?class_id=:id  e/ou  ?level=:n  (até o nível informado).
  def index
    features = Feature.includes(:character_class, :subclass, :feature_options).order(:level, :name)
    features = features.for_class(params[:class_id]) if params[:class_id].present?
    features = features.up_to_level(params[:level]) if params[:level].present?

    render json: features.map { |f| feature_json(f) }
  end

  # GET /features/:id
  def show
    feature = Feature.includes(:character_class, :subclass, :feature_options).find(params[:id])
    render json: feature_json(feature)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Característica não encontrada" }, status: :not_found
  end

  private

  def feature_json(f)
    {
      id: f.id,
      name: f.name,
      level: f.level,
      description: f.description,
      character_class: { id: f.character_class.id, name: f.character_class.name },
      subclass: f.subclass && { id: f.subclass.id, name: f.subclass.name },
      # Quantas opções o jogador deve escolher (0 = feature não selecionável).
      choice_count: f.choice_count,
      options: f.feature_options.map { |o| { id: o.id, name: o.name, description: o.description } }
    }
  end
end
