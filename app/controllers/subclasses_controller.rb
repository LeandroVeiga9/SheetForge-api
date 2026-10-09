class SubclassesController < ApplicationController
  # GET /classes/:class_id/subclasses
  def index
    klass = CharacterClass.find(params[:class_id])
    render json: klass.subclasses.order(:name).map { |s| subclass_json(s) }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Classe não encontrada" }, status: :not_found
  end

  # GET /classes/:class_id/subclasses/:id
  def show
    klass = CharacterClass.find(params[:class_id])
    subclass = klass.subclasses.find(params[:id])
    render json: subclass_json(subclass)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Subclasse não encontrada" }, status: :not_found
  end

  private

  def subclass_json(subclass)
    {
      id: subclass.id,
      name: subclass.name,
      character_class_id: subclass.character_class_id
    }
  end
end
