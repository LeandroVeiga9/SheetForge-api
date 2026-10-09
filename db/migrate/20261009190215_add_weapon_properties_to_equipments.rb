class AddWeaponPropertiesToEquipments < ActiveRecord::Migration[8.1]
  def change
    # Propriedades da arma (ex.: "finesse", "versatile", "two-handed", "thrown").
    # Usadas pelo motor de regras para decidir o atributo de ataque/dano.
    add_column :equipments, :properties, :string, array: true, default: [], null: false
    # Dano no modo versátil (ex.: espada longa 1d10 empunhada com as duas mãos).
    add_column :equipments, :versatile_damage_dice, :string
  end
end
