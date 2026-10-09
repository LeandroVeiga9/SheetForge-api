class LanguagesController < ApplicationController
  # GET /languages
  def index
    render json: Language.order(:name).map { |l| { id: l.id, name: l.name } }
  end
end
