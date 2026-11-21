class AddSpellcastingToSubclasses < ActiveRecord::Migration[8.1]
  def change
    # Subclasses que concedem conjuração (Eldritch Knight, Arcane Trickster...).
    # NULL = a subclasse não conjura. Estrutura (preenchida pelo seed):
    # {
    #   "ability": "int",                  # atributo de conjuração
    #   "spell_list": "Wizard",            # classe cuja lista de magias é usada
    #   "prepared": false,                 # false = conhece lista fixa
    #   "restricted_schools": [...],       # escolas permitidas na maioria das magias
    #   "unrestricted_levels": [3, 8, ...],# níveis em que +1 magia pode ser de qualquer escola
    #   "levels": [ { "level": 3, "cantrips_known": 2, "spells_known": 3, "slots": { "1": 2 } } ]
    # }
    add_column :subclasses, :spellcasting, :jsonb
  end
end
