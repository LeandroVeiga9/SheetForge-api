class AddAsiToCharacters < ActiveRecord::Migration[8.1]
  def change
    # Incrementos de Ability Score Improvement (ASI) por atributo.
    # Separados dos valores base (strength, dexterity, ...), que continuam
    # sendo validados pelo método de distribuição (array/point buy/manual).
    # O valor final de um atributo = base + asi.
    add_column :characters, :asi_strength, :integer, default: 0, null: false
    add_column :characters, :asi_dexterity, :integer, default: 0, null: false
    add_column :characters, :asi_constitution, :integer, default: 0, null: false
    add_column :characters, :asi_intelligence, :integer, default: 0, null: false
    add_column :characters, :asi_wisdom, :integer, default: 0, null: false
    add_column :characters, :asi_charisma, :integer, default: 0, null: false
  end
end
