class CreateSpells < ActiveRecord::Migration[8.1]
  def change
    create_table :spells do |t|
      t.references :magic_school, null: false, foreign_key: true

      t.string :name, null: false

      # Nível da magia: 0 = cantrip, 1 a 9 para os demais.
      t.integer :level, null: false

      t.string :casting_time
      t.string :range
      t.string :duration

      # Componentes.
      t.boolean :verbal,   null: false, default: false
      t.boolean :somatic,  null: false, default: false
      t.boolean :material, null: false, default: false
      # Texto do componente material, quando houver.
      t.string :material_description

      t.boolean :ritual,        null: false, default: false
      t.boolean :concentration, null: false, default: false

      # Descrição completa da magia (campo "desc" do SRD, parágrafos unidos).
      t.text :description

      t.timestamps
    end

    add_index :spells, :name, unique: true
    add_index :spells, :level
  end
end
