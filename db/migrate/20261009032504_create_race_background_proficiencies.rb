class CreateRaceBackgroundProficiencies < ActiveRecord::Migration[8.1]
  def change
    # Proficiências não-perícia (armas, ferramentas, instrumentos) da raça.
    create_table :races_proficiencies do |t|
      t.references :race, null: false, foreign_key: true
      t.references :proficiency, null: false, foreign_key: true

      t.timestamps
    end
    add_index :races_proficiencies, %i[race_id proficiency_id],
              unique: true, name: "index_races_proficiencies_unique"

    # Proficiências não-perícia (ferramentas, instrumentos) do background.
    create_table :backgrounds_proficiencies do |t|
      t.references :background, null: false, foreign_key: true
      t.references :proficiency, null: false, foreign_key: true

      t.timestamps
    end
    add_index :backgrounds_proficiencies, %i[background_id proficiency_id],
              unique: true, name: "index_backgrounds_proficiencies_unique"
  end
end
