class CreateRacesLanguages < ActiveRecord::Migration[8.1]
  def change
    create_table :races_languages do |t|
      t.references :race, null: false, foreign_key: true
      t.references :language, null: false, foreign_key: true

      t.timestamps
    end

    add_index :races_languages, [ :race_id, :language_id ], unique: true
  end
end
