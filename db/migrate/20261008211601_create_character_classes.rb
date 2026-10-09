class CreateCharacterClasses < ActiveRecord::Migration[8.1]
  def change
    create_table :character_classes do |t|
      t.string :name, null: false

      # Dado de vida da classe (campo "hit_die" do JSON), ex.: 12 para o Barbarian.
      t.integer :hit_die

      t.timestamps
    end

    add_index :character_classes, :name, unique: true
  end
end
