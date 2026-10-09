class CreateMagicSchools < ActiveRecord::Migration[8.1]
  def change
    create_table :magic_schools do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :magic_schools, :name, unique: true
  end
end
