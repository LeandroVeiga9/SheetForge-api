class CreateCharacterItems < ActiveRecord::Migration[8.1]
  def change
    create_table :character_items do |t|
      t.references :character, null: false, foreign_key: true
      t.references :equipment, null: false, foreign_key: { to_table: :equipments }
      t.integer :quantity, default: 1, null: false
      # Se o item está equipado (relevante para CA de armadura/escudo).
      t.boolean :equipped, default: false, null: false

      t.timestamps
    end

    add_index :character_items, %i[character_id equipment_id],
              unique: true, name: "index_character_items_unique"
  end
end
