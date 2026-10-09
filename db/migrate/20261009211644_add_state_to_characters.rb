class AddStateToCharacters < ActiveRecord::Migration[8.1]
  def change
    # Estado da ficha durante a campanha (Prioridade 2).
    # current_hp = nil significa "ainda não inicializado" → o app/endpoint
    # considera o HP máximo derivado. Ao editar, passa a persistir o valor.
    add_column :characters, :current_hp, :integer
    add_column :characters, :temp_hp, :integer, default: 0, null: false
    add_column :characters, :death_save_successes, :integer, default: 0, null: false
    add_column :characters, :death_save_failures, :integer, default: 0, null: false
  end
end
