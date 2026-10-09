class CreateCharacterFeats < ActiveRecord::Migration[8.1]
  def change
    create_table :character_feats do |t|
      t.references :character, null: false, foreign_key: true
      t.references :feat, null: false, foreign_key: true

      t.timestamps
    end

    # Um personagem não pode ter o mesmo feat duas vezes.
    add_index :character_feats, %i[character_id feat_id],
              unique: true, name: "index_character_feats_unique"
  end
end
