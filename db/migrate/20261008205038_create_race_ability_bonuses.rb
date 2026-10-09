class CreateRaceAbilityBonuses < ActiveRecord::Migration[8.1]
  def change
    create_table :race_ability_bonuses do |t|
      t.references :race, null: false, foreign_key: true

      # Atributo afetado, como sigla: "str", "dex", "con", "int", "wis", "cha".
      # Enum validado no model (não é uma entidade editável pelo jogador).
      t.string :ability, null: false

      # Valor do bônus concedido pela raça naquele atributo, ex.: 2.
      t.integer :bonus, null: false

      t.timestamps
    end

    add_index :race_ability_bonuses, [ :race_id, :ability ], unique: true
  end
end
