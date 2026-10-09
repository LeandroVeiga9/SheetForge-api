class CharacterFeatureChoice < ApplicationRecord
  belongs_to :character
  belongs_to :feature_option

  validates :feature_option_id, uniqueness: { scope: :character_id }

  # Feature à qual esta escolha pertence (atalho via option).
  def feature
    feature_option&.feature
  end
end
