class AddBackgroundAndAlignmentToCharacters < ActiveRecord::Migration[8.1]
  def change
    # Ambos opcionais: o personagem pode escolher ou não.
    add_reference :characters, :background, null: true, foreign_key: true
    add_reference :characters, :alignment, null: true, foreign_key: true
  end
end
