class CreateFeats < ActiveRecord::Migration[8.1]
  def change
    create_table :feats do |t|
      t.string :name, null: false
      t.text :description

      # Pré-requisito de atributo (ex.: Grappler exige Força >= 13).
      # NULL = sem pré-requisito de atributo.
      t.string :prerequisite_ability
      t.integer :prerequisite_min_score

      t.timestamps
    end

    add_index :feats, :name, unique: true
  end
end
