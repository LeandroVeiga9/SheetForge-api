class Subclass < ApplicationRecord
  belongs_to :character_class

  has_many :features, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
