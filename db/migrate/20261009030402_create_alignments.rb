class CreateAlignments < ActiveRecord::Migration[8.1]
  def change
    create_table :alignments do |t|
      t.string :name, null: false
      # Abreviação canônica (ex.: "LG", "N", "CE").
      t.string :abbreviation, null: false

      t.timestamps
    end

    add_index :alignments, :name, unique: true
    add_index :alignments, :abbreviation, unique: true
  end
end
