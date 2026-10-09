class CreateFeatures < ActiveRecord::Migration[8.1]
  def change
    create_table :features do |t|
      t.string :name, null: false
      t.text :description

      # Nível da classe em que a feature é concedida.
      t.integer :level, null: false

      # Toda feature pertence a uma classe; subclasse é opcional (features de
      # subclasse têm subclass_id preenchido).
      t.references :character_class, null: false, foreign_key: true
      t.references :subclass, null: true, foreign_key: true

      t.timestamps
    end

    add_index :features, %i[character_class_id level], name: "index_features_on_class_and_level"
    # Nome é único dentro da classe (evita duplicar na reseed).
    add_index :features, %i[name character_class_id], unique: true, name: "index_features_unique_name_per_class"
  end
end
