class AlignmentsController < ApplicationController
  # GET /alignments
  def index
    alignments = Alignment.order(:name)
    render json: alignments.map { |a| alignment_json(a) }
  end

  # GET /alignments/:id
  def show
    alignment = Alignment.find(params[:id])
    render json: alignment_json(alignment)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Alinhamento não encontrado" }, status: :not_found
  end

  private

  def alignment_json(a)
    { id: a.id, name: a.name, abbreviation: a.abbreviation }
  end
end
