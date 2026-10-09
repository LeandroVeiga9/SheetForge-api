class CreateCharacterClassesSavingThrows < ActiveRecord::Migration[8.1]
  def change
    create_table :character_class_saving_throws do |t|
      t.references :character_class, null: false, foreign_key: true

      # Atributo do salvamento, como sigla: "str", "dex", "con", "int", "wis", "cha".
      t.string :ability, null: false

      t.timestamps
    end

    add_index :character_class_saving_throws,
              [ :character_class_id, :ability ],
              unique: true,
              name: "index_class_saving_throws_unique"
  end
end
