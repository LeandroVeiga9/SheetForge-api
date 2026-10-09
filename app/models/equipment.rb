class Equipment < ApplicationRecord
  self.table_name = "equipments"

  has_many :character_items, dependent: :destroy
  has_many :class_starting_equipments, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :category, presence: true

  scope :weapons, -> { where(category: "weapon") }
  scope :armor, -> { where(category: "armor") }

  def weapon?
    category == "weapon"
  end

  def armor?
    category == "armor"
  end

  def shield?
    armor_category == "Shield"
  end

  # Propriedades normalizadas (minúsculas) da arma. Ex.: ["finesse", "light"].
  def weapon_properties
    (properties || []).map { |p| p.to_s.downcase }
  end

  def finesse?
    weapon_properties.include?("finesse")
  end

  def ranged?
    weapon_range == "Ranged"
  end

  def versatile?
    weapon_properties.include?("versatile")
  end
end
