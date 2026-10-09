class AddSkillChoicesToClasses < ActiveRecord::Migration[8.1]
  def change
    # Quantas perícias o jogador escolhe na classe (ex.: Fighter = 2).
    add_column :character_classes, :skill_choice_count, :integer, default: 0, null: false

    # Lista de perícias permitidas para a escolha da classe.
    create_table :character_classes_skill_options do |t|
      t.references :character_class, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true

      t.timestamps
    end

    add_index :character_classes_skill_options, %i[character_class_id skill_id],
              unique: true, name: "index_class_skill_options_unique"
  end
end
