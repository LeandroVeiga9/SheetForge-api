class ClassStartingEquipment < ApplicationRecord
  belongs_to :character_class
  belongs_to :equipment

  validates :equipment_id, uniqueness: { scope: :character_class_id }
end
