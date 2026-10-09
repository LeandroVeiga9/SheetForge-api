class Background < ApplicationRecord
  has_many :characters, dependent: :nullify

  # Perícias fixas concedidas pelo background (automáticas).
  has_and_belongs_to_many :skills, join_table: "backgrounds_skills"
  # Proficiências não-perícia (ferramentas, instrumentos) fixas.
  has_and_belongs_to_many :proficiencies, join_table: "backgrounds_proficiencies"

  validates :name, presence: true, uniqueness: true
end
