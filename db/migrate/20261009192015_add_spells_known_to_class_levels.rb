class AddSpellsKnownToClassLevels < ActiveRecord::Migration[8.1]
  def change
    # Número de magias conhecidas no nível (apenas "known casters": Bardo,
    # Feiticeiro, Warlock, Ranger). Classes que preparam magias (Clérigo,
    # Druida, Paladino, Mago) não têm esse valor no SRD — o limite é calculado.
    add_column :class_levels, :spells_known, :integer
  end
end
