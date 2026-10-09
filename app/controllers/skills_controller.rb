class SkillsController < ApplicationController
  # GET /skills
  # Filtro opcional: ?ability=dex
  def index
    skills = Skill.order(:name)
    skills = skills.where(ability: params[:ability]) if params[:ability].present?
    render json: skills.map { |s| skill_json(s) }
  end

  # GET /skills/:id
  def show
    skill = Skill.find(params[:id])
    render json: skill_json(skill)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Perícia não encontrada" }, status: :not_found
  end

  private

  def skill_json(skill)
    {
      id: skill.id,
      name: skill.name,
      ability: skill.ability,
      description: skill.description
    }
  end
end
