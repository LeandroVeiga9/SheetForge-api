class Feat < ApplicationRecord
  has_many :character_feats, dependent: :destroy
  has_many :characters, through: :character_feats

  validates :name, presence: true, uniqueness: true

  # Verifica se um conjunto de atributos finais satisfaz o pré-requisito.
  # `final_scores_by_ability` é um Hash tipo { "str" => 15, "dex" => 12, ... }.
  def prerequisite_met?(final_scores_by_ability)
    return true if prerequisite_ability.blank?

    score = final_scores_by_ability[prerequisite_ability].to_i
    score >= prerequisite_min_score.to_i
  end

  # Este feat tem pré-requisito de raça?
  def race_prerequisite?
    prerequisite_races.present?
  end

  # Verifica se a raça (nome) satisfaz o pré-requisito de raça do feat.
  # Sem pré-requisito de raça => sempre satisfeito.
  def race_prerequisite_met?(race_name)
    return true unless race_prerequisite?

    prerequisite_races.include?(race_name)
  end
end
