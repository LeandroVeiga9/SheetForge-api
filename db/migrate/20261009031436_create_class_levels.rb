class CreateClassLevels < ActiveRecord::Migration[8.1]
  def change
    create_table :class_levels do |t|
      t.references :character_class, null: false, foreign_key: true
      t.integer :level, null: false

      t.integer :prof_bonus
      t.integer :cantrips_known

      # Slots de magia por nível de magia (1..9). Para a maioria das classes.
      # Warlock usa Pact Magic (slots iguais); ainda assim o SRD preenche aqui.
      t.integer :spell_slots_level_1, default: 0, null: false
      t.integer :spell_slots_level_2, default: 0, null: false
      t.integer :spell_slots_level_3, default: 0, null: false
      t.integer :spell_slots_level_4, default: 0, null: false
      t.integer :spell_slots_level_5, default: 0, null: false
      t.integer :spell_slots_level_6, default: 0, null: false
      t.integer :spell_slots_level_7, default: 0, null: false
      t.integer :spell_slots_level_8, default: 0, null: false
      t.integer :spell_slots_level_9, default: 0, null: false

      t.timestamps
    end

    add_index :class_levels, %i[character_class_id level], unique: true, name: "index_class_levels_unique"
  end
end
