# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_10_201241) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "alignments", force: :cascade do |t|
    t.string "name", null: false
    t.string "abbreviation", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["abbreviation"], name: "index_alignments_on_abbreviation", unique: true
    t.index ["name"], name: "index_alignments_on_name", unique: true
  end

  create_table "backgrounds", force: :cascade do |t|
    t.string "name", null: false
    t.string "feature_name"
    t.text "feature_description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "language_choice_count", default: 0, null: false
    t.index ["name"], name: "index_backgrounds_on_name", unique: true
  end

  create_table "backgrounds_proficiencies", force: :cascade do |t|
    t.bigint "background_id", null: false
    t.bigint "proficiency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["background_id", "proficiency_id"], name: "index_backgrounds_proficiencies_unique", unique: true
    t.index ["background_id"], name: "index_backgrounds_proficiencies_on_background_id"
    t.index ["proficiency_id"], name: "index_backgrounds_proficiencies_on_proficiency_id"
  end

  create_table "backgrounds_skills", force: :cascade do |t|
    t.bigint "background_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["background_id", "skill_id"], name: "index_backgrounds_skills_unique", unique: true
    t.index ["background_id"], name: "index_backgrounds_skills_on_background_id"
    t.index ["skill_id"], name: "index_backgrounds_skills_on_skill_id"
  end

  create_table "character_class_saving_throws", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.string "ability", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_class_id", "ability"], name: "index_class_saving_throws_unique", unique: true
    t.index ["character_class_id"], name: "index_character_class_saving_throws_on_character_class_id"
  end

  create_table "character_classes", force: :cascade do |t|
    t.string "name", null: false
    t.integer "hit_die"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "spellcasting_ability"
    t.integer "skill_choice_count", default: 0, null: false
    t.integer "tool_choice_count", default: 0, null: false
    t.index ["name"], name: "index_character_classes_on_name", unique: true
  end

  create_table "character_classes_proficiencies", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.bigint "proficiency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_class_id", "proficiency_id"], name: "index_class_proficiencies_unique", unique: true
    t.index ["character_class_id"], name: "index_character_classes_proficiencies_on_character_class_id"
    t.index ["proficiency_id"], name: "index_character_classes_proficiencies_on_proficiency_id"
  end

  create_table "character_classes_skill_options", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_class_id", "skill_id"], name: "index_class_skill_options_unique", unique: true
    t.index ["character_class_id"], name: "index_character_classes_skill_options_on_character_class_id"
    t.index ["skill_id"], name: "index_character_classes_skill_options_on_skill_id"
  end

  create_table "character_classes_spells", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.bigint "spell_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_class_id", "spell_id"], name: "index_class_spells_unique", unique: true
    t.index ["character_class_id"], name: "index_character_classes_spells_on_character_class_id"
    t.index ["spell_id"], name: "index_character_classes_spells_on_spell_id"
  end

  create_table "character_feats", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "feat_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "feat_id"], name: "index_character_feats_unique", unique: true
    t.index ["character_id"], name: "index_character_feats_on_character_id"
    t.index ["feat_id"], name: "index_character_feats_on_feat_id"
  end

  create_table "character_feature_choices", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "feature_option_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "feature_option_id"], name: "index_character_feature_choices_unique", unique: true
    t.index ["character_id"], name: "index_character_feature_choices_on_character_id"
    t.index ["feature_option_id"], name: "index_character_feature_choices_on_feature_option_id"
  end

  create_table "character_items", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "equipment_id", null: false
    t.integer "quantity", default: 1, null: false
    t.boolean "equipped", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "equipment_id"], name: "index_character_items_unique", unique: true
    t.index ["character_id"], name: "index_character_items_on_character_id"
    t.index ["equipment_id"], name: "index_character_items_on_equipment_id"
  end

  create_table "character_proficiencies", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "proficiency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "proficiency_id"], name: "index_character_proficiencies_unique", unique: true
    t.index ["character_id"], name: "index_character_proficiencies_on_character_id"
    t.index ["proficiency_id"], name: "index_character_proficiencies_on_proficiency_id"
  end

  create_table "character_skills", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "skill_id"], name: "index_character_skills_unique", unique: true
    t.index ["character_id"], name: "index_character_skills_on_character_id"
    t.index ["skill_id"], name: "index_character_skills_on_skill_id"
  end

  create_table "character_spells", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "spell_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "spell_id"], name: "index_character_spells_unique", unique: true
    t.index ["character_id"], name: "index_character_spells_on_character_id"
    t.index ["spell_id"], name: "index_character_spells_on_spell_id"
  end

  create_table "characters", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.bigint "race_id", null: false
    t.bigint "subrace_id"
    t.bigint "character_class_id", null: false
    t.bigint "subclass_id"
    t.integer "level", default: 1, null: false
    t.string "ability_score_method", default: "manual", null: false
    t.integer "strength", default: 10, null: false
    t.integer "dexterity", default: 10, null: false
    t.integer "constitution", default: 10, null: false
    t.integer "intelligence", default: 10, null: false
    t.integer "wisdom", default: 10, null: false
    t.integer "charisma", default: 10, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "asi_strength", default: 0, null: false
    t.integer "asi_dexterity", default: 0, null: false
    t.integer "asi_constitution", default: 0, null: false
    t.integer "asi_intelligence", default: 0, null: false
    t.integer "asi_wisdom", default: 0, null: false
    t.integer "asi_charisma", default: 0, null: false
    t.bigint "background_id"
    t.bigint "alignment_id"
    t.integer "current_hp"
    t.integer "temp_hp", default: 0, null: false
    t.integer "death_save_successes", default: 0, null: false
    t.integer "death_save_failures", default: 0, null: false
    t.jsonb "resources_spent", default: {}, null: false
    t.jsonb "spell_slots_spent", default: {}, null: false
    t.integer "copper", default: 0, null: false
    t.integer "silver", default: 0, null: false
    t.integer "gold", default: 0, null: false
    t.index ["alignment_id"], name: "index_characters_on_alignment_id"
    t.index ["background_id"], name: "index_characters_on_background_id"
    t.index ["character_class_id"], name: "index_characters_on_character_class_id"
    t.index ["race_id"], name: "index_characters_on_race_id"
    t.index ["subclass_id"], name: "index_characters_on_subclass_id"
    t.index ["subrace_id"], name: "index_characters_on_subrace_id"
    t.index ["user_id"], name: "index_characters_on_user_id"
  end

  create_table "characters_languages", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "language_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id", "language_id"], name: "index_characters_languages_unique", unique: true
    t.index ["character_id"], name: "index_characters_languages_on_character_id"
    t.index ["language_id"], name: "index_characters_languages_on_language_id"
  end

  create_table "class_levels", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.integer "level", null: false
    t.integer "prof_bonus"
    t.integer "cantrips_known"
    t.integer "spell_slots_level_1", default: 0, null: false
    t.integer "spell_slots_level_2", default: 0, null: false
    t.integer "spell_slots_level_3", default: 0, null: false
    t.integer "spell_slots_level_4", default: 0, null: false
    t.integer "spell_slots_level_5", default: 0, null: false
    t.integer "spell_slots_level_6", default: 0, null: false
    t.integer "spell_slots_level_7", default: 0, null: false
    t.integer "spell_slots_level_8", default: 0, null: false
    t.integer "spell_slots_level_9", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "spells_known"
    t.index ["character_class_id", "level"], name: "index_class_levels_unique", unique: true
    t.index ["character_class_id"], name: "index_class_levels_on_character_class_id"
  end

  create_table "class_starting_equipments", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.bigint "equipment_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_class_id", "equipment_id"], name: "index_class_starting_equipment_unique", unique: true
    t.index ["character_class_id"], name: "index_class_starting_equipments_on_character_class_id"
    t.index ["equipment_id"], name: "index_class_starting_equipments_on_equipment_id"
  end

  create_table "equipments", force: :cascade do |t|
    t.string "name", null: false
    t.string "category", null: false
    t.integer "cost_quantity"
    t.string "cost_unit"
    t.decimal "weight", precision: 8, scale: 2
    t.string "weapon_category"
    t.string "weapon_range"
    t.string "damage_dice"
    t.string "damage_type"
    t.string "armor_category"
    t.integer "armor_base"
    t.boolean "armor_dex_bonus", default: false, null: false
    t.integer "armor_max_dex_bonus"
    t.integer "str_minimum"
    t.boolean "stealth_disadvantage", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "properties", default: [], null: false, array: true
    t.string "versatile_damage_dice"
    t.index ["category"], name: "index_equipments_on_category"
    t.index ["name"], name: "index_equipments_on_name", unique: true
  end

  create_table "feats", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "prerequisite_ability"
    t.integer "prerequisite_min_score"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "prerequisite_races", default: [], null: false, array: true
    t.string "prerequisite_text"
    t.index ["name"], name: "index_feats_on_name", unique: true
  end

  create_table "feature_options", force: :cascade do |t|
    t.bigint "feature_id", null: false
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["feature_id", "name"], name: "index_feature_options_on_feature_id_and_name", unique: true
    t.index ["feature_id"], name: "index_feature_options_on_feature_id"
  end

  create_table "features", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.integer "level", null: false
    t.bigint "character_class_id", null: false
    t.bigint "subclass_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "choice_count", default: 0, null: false
    t.index ["character_class_id", "level"], name: "index_features_on_class_and_level"
    t.index ["character_class_id"], name: "index_features_on_character_class_id"
    t.index ["name", "character_class_id", "subclass_id"], name: "index_features_unique_name_per_class_subclass", unique: true
    t.index ["subclass_id"], name: "index_features_on_subclass_id"
  end

  create_table "languages", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_languages_on_name", unique: true
  end

  create_table "magic_schools", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_magic_schools_on_name", unique: true
  end

  create_table "proficiencies", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_proficiencies_on_name", unique: true
  end

  create_table "race_ability_bonuses", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.string "ability", null: false
    t.integer "bonus", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["race_id", "ability"], name: "index_race_ability_bonuses_on_race_id_and_ability", unique: true
    t.index ["race_id"], name: "index_race_ability_bonuses_on_race_id"
  end

  create_table "races", force: :cascade do |t|
    t.string "name", null: false
    t.integer "speed"
    t.string "size"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "language_choice_count", default: 0, null: false
    t.index ["name"], name: "index_races_on_name", unique: true
  end

  create_table "races_languages", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.bigint "language_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["language_id"], name: "index_races_languages_on_language_id"
    t.index ["race_id", "language_id"], name: "index_races_languages_on_race_id_and_language_id", unique: true
    t.index ["race_id"], name: "index_races_languages_on_race_id"
  end

  create_table "races_proficiencies", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.bigint "proficiency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["proficiency_id"], name: "index_races_proficiencies_on_proficiency_id"
    t.index ["race_id", "proficiency_id"], name: "index_races_proficiencies_unique", unique: true
    t.index ["race_id"], name: "index_races_proficiencies_on_race_id"
  end

  create_table "races_skills", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["race_id", "skill_id"], name: "index_races_skills_unique", unique: true
    t.index ["race_id"], name: "index_races_skills_on_race_id"
    t.index ["skill_id"], name: "index_races_skills_on_skill_id"
  end

  create_table "races_traits", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.bigint "trait_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["race_id", "trait_id"], name: "index_races_traits_on_race_id_and_trait_id", unique: true
    t.index ["race_id"], name: "index_races_traits_on_race_id"
    t.index ["trait_id"], name: "index_races_traits_on_trait_id"
  end

  create_table "refresh_tokens", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_refresh_tokens_on_token_digest", unique: true
    t.index ["user_id"], name: "index_refresh_tokens_on_user_id"
  end

  create_table "skills", force: :cascade do |t|
    t.string "name", null: false
    t.string "ability", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_skills_on_name", unique: true
  end

  create_table "spells", force: :cascade do |t|
    t.bigint "magic_school_id", null: false
    t.string "name", null: false
    t.integer "level", null: false
    t.string "casting_time"
    t.string "range"
    t.string "duration"
    t.boolean "verbal", default: false, null: false
    t.boolean "somatic", default: false, null: false
    t.boolean "material", default: false, null: false
    t.string "material_description"
    t.boolean "ritual", default: false, null: false
    t.boolean "concentration", default: false, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["level"], name: "index_spells_on_level"
    t.index ["magic_school_id"], name: "index_spells_on_magic_school_id"
    t.index ["name"], name: "index_spells_on_name", unique: true
  end

  create_table "subclasses", force: :cascade do |t|
    t.bigint "character_class_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "spellcasting"
    t.index ["character_class_id"], name: "index_subclasses_on_character_class_id"
    t.index ["name"], name: "index_subclasses_on_name", unique: true
  end

  create_table "subrace_ability_bonuses", force: :cascade do |t|
    t.bigint "subrace_id", null: false
    t.string "ability", null: false
    t.integer "bonus", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subrace_id", "ability"], name: "index_subrace_ability_bonuses_on_subrace_id_and_ability", unique: true
    t.index ["subrace_id"], name: "index_subrace_ability_bonuses_on_subrace_id"
  end

  create_table "subraces", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_subraces_on_name", unique: true
    t.index ["race_id"], name: "index_subraces_on_race_id"
  end

  create_table "traits", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.index ["name"], name: "index_traits_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "backgrounds_proficiencies", "backgrounds"
  add_foreign_key "backgrounds_proficiencies", "proficiencies"
  add_foreign_key "backgrounds_skills", "backgrounds"
  add_foreign_key "backgrounds_skills", "skills"
  add_foreign_key "character_class_saving_throws", "character_classes"
  add_foreign_key "character_classes_proficiencies", "character_classes"
  add_foreign_key "character_classes_proficiencies", "proficiencies"
  add_foreign_key "character_classes_skill_options", "character_classes"
  add_foreign_key "character_classes_skill_options", "skills"
  add_foreign_key "character_classes_spells", "character_classes"
  add_foreign_key "character_classes_spells", "spells"
  add_foreign_key "character_feats", "characters"
  add_foreign_key "character_feats", "feats"
  add_foreign_key "character_feature_choices", "characters"
  add_foreign_key "character_feature_choices", "feature_options"
  add_foreign_key "character_items", "characters"
  add_foreign_key "character_items", "equipments"
  add_foreign_key "character_proficiencies", "characters"
  add_foreign_key "character_proficiencies", "proficiencies"
  add_foreign_key "character_skills", "characters"
  add_foreign_key "character_skills", "skills"
  add_foreign_key "character_spells", "characters"
  add_foreign_key "character_spells", "spells"
  add_foreign_key "characters", "alignments"
  add_foreign_key "characters", "backgrounds"
  add_foreign_key "characters", "character_classes"
  add_foreign_key "characters", "races"
  add_foreign_key "characters", "subclasses"
  add_foreign_key "characters", "subraces"
  add_foreign_key "characters", "users"
  add_foreign_key "characters_languages", "characters"
  add_foreign_key "characters_languages", "languages"
  add_foreign_key "class_levels", "character_classes"
  add_foreign_key "class_starting_equipments", "character_classes"
  add_foreign_key "class_starting_equipments", "equipments"
  add_foreign_key "feature_options", "features"
  add_foreign_key "features", "character_classes"
  add_foreign_key "features", "subclasses"
  add_foreign_key "race_ability_bonuses", "races"
  add_foreign_key "races_languages", "languages"
  add_foreign_key "races_languages", "races"
  add_foreign_key "races_proficiencies", "proficiencies"
  add_foreign_key "races_proficiencies", "races"
  add_foreign_key "races_skills", "races"
  add_foreign_key "races_skills", "skills"
  add_foreign_key "races_traits", "races"
  add_foreign_key "races_traits", "traits"
  add_foreign_key "refresh_tokens", "users"
  add_foreign_key "spells", "magic_schools"
  add_foreign_key "subclasses", "character_classes"
  add_foreign_key "subrace_ability_bonuses", "subraces"
  add_foreign_key "subraces", "races"
end
