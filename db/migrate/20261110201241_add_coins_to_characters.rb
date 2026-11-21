class AddCoinsToCharacters < ActiveRecord::Migration[8.1]
  def change
    # Moedas do personagem (Prioridade 2): cobre (bronze), prata e ouro.
    add_column :characters, :copper, :integer, default: 0, null: false
    add_column :characters, :silver, :integer, default: 0, null: false
    add_column :characters, :gold, :integer, default: 0, null: false
  end
end
