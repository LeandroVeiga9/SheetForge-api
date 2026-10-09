class CreateCharacters < ActiveRecord::Migration[8.1]
  def change
    create_table :characters do |t|
      # Dono do personagem.
      t.references :user, null: false, foreign_key: true

      t.string :name, null: false

      # Referências aos dados de regras. Subraça/subclasse são opcionais
      # (nem toda raça/classe tem, e podem ser escolhidas depois).
      t.references :race, null: false, foreign_key: true
      t.references :subrace, null: true, foreign_key: true
      t.references :character_class, null: false, foreign_key: true
      t.references :subclass, null: true, foreign_key: true

      t.integer :level, null: false, default: 1

      # Método usado para definir os atributos base:
      # "standard_array", "point_buy" ou "manual" (rolagem/manual).
      t.string :ability_score_method, null: false, default: "manual"

      # Valores BASE de atributo escolhidos pelo jogador (Standard Array,
      # Point Buy ou rolagem). Os valores finais (com bônus de raça) são
      # derivados e calculados pelo motor de regras, não armazenados.
      t.integer :strength,     null: false, default: 10
      t.integer :dexterity,    null: false, default: 10
      t.integer :constitution, null: false, default: 10
      t.integer :intelligence, null: false, default: 10
      t.integer :wisdom,       null: false, default: 10
      t.integer :charisma,     null: false, default: 10

      t.timestamps
    end
  end
end
