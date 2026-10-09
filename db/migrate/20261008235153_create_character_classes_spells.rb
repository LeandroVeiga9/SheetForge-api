class CreateCharacterClassesSpells < ActiveRecord::Migration[8.1]
  def change
    create_table :character_classes_spells do |t|
      t.references :character_class, null: false, foreign_key: true
      t.references :spell, null: false, foreign_key: true

      t.timestamps
    end

    add_index :character_classes_spells,
              [ :character_class_id, :spell_id ],
              unique: true,
              name: "index_class_spells_unique"
  end
end
