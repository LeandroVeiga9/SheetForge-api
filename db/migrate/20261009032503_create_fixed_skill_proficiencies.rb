class CreateFixedSkillProficiencies < ActiveRecord::Migration[8.1]
  def change
    # Perícias fixas concedidas pelo background (ex.: Acolyte = Insight, Religion).
    create_table :backgrounds_skills do |t|
      t.references :background, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true

      t.timestamps
    end
    add_index :backgrounds_skills, %i[background_id skill_id],
              unique: true, name: "index_backgrounds_skills_unique"

    # Perícias fixas concedidas pela raça (quando houver, ex.: Elf = Perception).
    create_table :races_skills do |t|
      t.references :race, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true

      t.timestamps
    end
    add_index :races_skills, %i[race_id skill_id],
              unique: true, name: "index_races_skills_unique"
  end
end
