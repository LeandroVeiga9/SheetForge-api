class CreateCharacterSpells < ActiveRecord::Migration[8.1]
  def change
    create_table :character_spells do |t|
      t.references :character, null: false, foreign_key: true
      t.references :spell, null: false, foreign_key: true

      t.timestamps
    end

    # Um personagem não pode ter a mesma magia duas vezes.
    add_index :character_spells, %i[character_id spell_id],
              unique: true, name: "index_character_spells_unique"
  end
end
