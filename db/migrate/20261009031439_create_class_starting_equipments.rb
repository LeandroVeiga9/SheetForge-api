class CreateClassStartingEquipments < ActiveRecord::Migration[8.1]
  def change
    create_table :class_starting_equipments do |t|
      t.references :character_class, null: false, foreign_key: true
      t.references :equipment, null: false, foreign_key: { to_table: :equipments }
      t.integer :quantity, default: 1, null: false

      t.timestamps
    end

    add_index :class_starting_equipments, %i[character_class_id equipment_id],
              unique: true, name: "index_class_starting_equipment_unique"
  end
end
