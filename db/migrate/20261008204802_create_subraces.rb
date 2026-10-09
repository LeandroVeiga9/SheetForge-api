class CreateSubraces < ActiveRecord::Migration[8.1]
  def change
    create_table :subraces do |t|
      t.references :race, null: false, foreign_key: true

      t.string :name, null: false

      t.timestamps
    end

    add_index :subraces, :name, unique: true
  end
end
