class CreateRacesTraits < ActiveRecord::Migration[8.1]
  def change
    create_table :races_traits do |t|
      t.references :race, null: false, foreign_key: true
      t.references :trait, null: false, foreign_key: true

      t.timestamps
    end

    add_index :races_traits, [ :race_id, :trait_id ], unique: true
  end
end
