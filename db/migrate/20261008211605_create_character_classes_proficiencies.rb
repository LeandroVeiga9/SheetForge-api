class CreateCharacterClassesProficiencies < ActiveRecord::Migration[8.1]
  def change
    create_table :character_classes_proficiencies do |t|
      t.references :character_class, null: false, foreign_key: true
      t.references :proficiency, null: false, foreign_key: true

      t.timestamps
    end

    add_index :character_classes_proficiencies,
              [ :character_class_id, :proficiency_id ],
              unique: true,
              name: "index_class_proficiencies_unique"
  end
end
