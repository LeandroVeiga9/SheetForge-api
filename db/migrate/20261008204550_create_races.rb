class CreateRaces < ActiveRecord::Migration[8.1]
  def change
    create_table :races do |t|
      t.string :name, null: false

      # Deslocamento base em pés (campo "speed" do JSON).
      t.integer :speed

      # Tamanho: "Small", "Medium", etc. (campo "size").
      t.string :size

      t.timestamps
    end

    add_index :races, :name, unique: true
  end
end
