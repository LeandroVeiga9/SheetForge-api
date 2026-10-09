class CreateSkills < ActiveRecord::Migration[8.1]
  def change
    create_table :skills do |t|
      t.string :name, null: false

      # Atributo associado à perícia, como sigla: "str", "dex", "con", "int",
      # "wis", "cha". Enum validado no model (consistente com os bônus/salvamentos).
      t.string :ability, null: false

      # Descrição da perícia (campo "desc" do SRD, parágrafos unidos).
      t.text :description

      t.timestamps
    end

    add_index :skills, :name, unique: true
  end
end
