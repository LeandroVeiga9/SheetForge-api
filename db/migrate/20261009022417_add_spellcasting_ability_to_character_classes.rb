class AddSpellcastingAbilityToCharacterClasses < ActiveRecord::Migration[8.1]
  def change
    # Atributo de conjuração da classe (str/dex/con/int/wis/cha).
    # NULL = classe não conjuradora (ex.: Barbarian, Fighter, Monk, Rogue).
    add_column :character_classes, :spellcasting_ability, :string
  end
end
