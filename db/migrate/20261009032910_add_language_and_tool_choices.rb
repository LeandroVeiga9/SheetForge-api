class AddLanguageAndToolChoices < ActiveRecord::Migration[8.1]
  def change
    # Quantos idiomas o jogador escolhe (de toda a lista) por fonte.
    add_column :races, :language_choice_count, :integer, default: 0, null: false
    add_column :backgrounds, :language_choice_count, :integer, default: 0, null: false

    # Quantas ferramentas/instrumentos a classe deixa escolher (ex.: Bard=3, Monk=1).
    add_column :character_classes, :tool_choice_count, :integer, default: 0, null: false

    # Proficiências não-perícia escolhidas pelo jogador (ferramentas/instrumentos).
    create_table :character_proficiencies do |t|
      t.references :character, null: false, foreign_key: true
      t.references :proficiency, null: false, foreign_key: true

      t.timestamps
    end
    add_index :character_proficiencies, %i[character_id proficiency_id],
              unique: true, name: "index_character_proficiencies_unique"
  end
end
