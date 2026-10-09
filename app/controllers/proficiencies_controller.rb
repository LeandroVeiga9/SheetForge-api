class ProficienciesController < ApplicationController
  # GET /proficiencies
  def index
    render json: Proficiency.order(:name).map { |p| { id: p.id, name: p.name } }
  end
end
