class AddRacePrerequisiteToFeats < ActiveRecord::Migration[8.1]
  def change
    # Pré-requisito de raça (Talentos Raciais do Xanathar). Guardamos:
    # - prerequisite_races: lista de nomes de raça aceitos (OR). Vazio = sem
    #   pré-requisito de raça.
    # - prerequisite_text: o texto original para exibição (ex.: "Elf or half-elf").
    add_column :feats, :prerequisite_races, :string, array: true, default: [], null: false
    add_column :feats, :prerequisite_text, :string
  end
end
