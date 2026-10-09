class CreateSubraceAbilityBonuses < ActiveRecord::Migration[8.1]
  def change
    create_table :subrace_ability_bonuses do |t|
      t.references :subrace, null: false, foreign_key: true

      # Atributo afetado, como sigla: "str", "dex", "con", "int", "wis", "cha".
      t.string :ability, null: false

      # Valor do bônus concedido pela subraça naquele atributo, ex.: 1.
      t.integer :bonus, null: false

      t.timestamps
    end

    add_index :subrace_ability_bonuses, [ :subrace_id, :ability ], unique: true
  end
end
