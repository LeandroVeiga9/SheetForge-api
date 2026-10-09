class CreateEquipments < ActiveRecord::Migration[8.1]
  def change
    create_table :equipments do |t|
      t.string :name, null: false
      # Categoria principal: weapon, armor, adventuring-gear, tools, mounts-and-vehicles.
      t.string :category, null: false

      # Custo
      t.integer :cost_quantity
      t.string :cost_unit
      t.decimal :weight, precision: 8, scale: 2

      # Arma
      t.string :weapon_category          # Simple / Martial
      t.string :weapon_range             # Melee / Ranged
      t.string :damage_dice              # ex.: "1d8"
      t.string :damage_type              # ex.: "slashing"

      # Armadura
      t.string :armor_category           # Light / Medium / Heavy / Shield
      t.integer :armor_base              # CA base
      t.boolean :armor_dex_bonus, default: false, null: false
      t.integer :armor_max_dex_bonus     # limite do bônus de DES (nil = sem limite)
      t.integer :str_minimum
      t.boolean :stealth_disadvantage, default: false, null: false

      t.timestamps
    end

    add_index :equipments, :name, unique: true
    add_index :equipments, :category
  end
end
