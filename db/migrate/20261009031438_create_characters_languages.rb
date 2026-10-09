class CreateCharactersLanguages < ActiveRecord::Migration[8.1]
  def change
    create_table :characters_languages do |t|
      t.references :character, null: false, foreign_key: true
      t.references :language, null: false, foreign_key: true

      t.timestamps
    end

    add_index :characters_languages, %i[character_id language_id],
              unique: true, name: "index_characters_languages_unique"
  end
end
