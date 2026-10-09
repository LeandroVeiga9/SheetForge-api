class CreateFeatureChoices < ActiveRecord::Migration[8.1]
  def change
    # Opções disponíveis dentro de uma feature de classe que exige escolha.
    # Ex.: a feature "Fighting Style" (Guerreiro, nível 1) tem como opções
    # "Archery", "Defense", "Dueling", etc. A feature em si continua sendo
    # derivada por classe/nível; aqui ficam as alternativas selecionáveis.
    create_table :feature_options do |t|
      t.references :feature, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.timestamps
    end
    add_index :feature_options, [ :feature_id, :name ], unique: true

    # Quantas opções o personagem deve escolher nessa feature (default 1).
    # Fica na própria feature para manter a regra junto do catálogo.
    add_column :features, :choice_count, :integer, default: 0, null: false

    # Escolhas efetivas do personagem para features que exigem seleção.
    create_table :character_feature_choices do |t|
      t.references :character, null: false, foreign_key: true
      t.references :feature_option, null: false, foreign_key: true
      t.timestamps
    end
    add_index :character_feature_choices, [ :character_id, :feature_option_id ],
      unique: true, name: "index_character_feature_choices_unique"
  end
end
