class FeatureOption < ApplicationRecord
  belongs_to :feature

  has_many :character_feature_choices, dependent: :destroy

  validates :name, presence: true
end
