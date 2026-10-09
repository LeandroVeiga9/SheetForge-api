class CreateSubclasses < ActiveRecord::Migration[8.1]
  def change
    create_table :subclasses do |t|
      t.references :character_class, null: false, foreign_key: true

      t.string :name, null: false

      t.timestamps
    end

    add_index :subclasses, :name, unique: true
  end
end
