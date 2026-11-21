class AddSpentTrackingToCharacters < ActiveRecord::Migration[8.1]
  def change
    # Controle de gasto durante a campanha (Prioridade 2).
    # resources_spent:   { "Pontos de Ki" => 3 }  → usos GASTOS de cada recurso de classe.
    # spell_slots_spent: { "1" => 2, "3" => 1 }   → slots GASTOS por nível de magia.
    # Guardamos o GASTO (não o restante): assim subir de nível, que aumenta o máximo,
    # mantém o que já foi gasto. Descanso = limpar as chaves recarregadas.
    add_column :characters, :resources_spent, :jsonb, default: {}, null: false
    add_column :characters, :spell_slots_spent, :jsonb, default: {}, null: false
  end
end
