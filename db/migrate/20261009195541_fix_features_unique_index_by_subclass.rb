class FixFeaturesUniqueIndexBySubclass < ActiveRecord::Migration[8.1]
  def change
    # O índice único antigo [name, character_class_id] impede que subclasses
    # diferentes da MESMA classe tenham features de mesmo nome (ex.: "Domain
    # Spells" em Forge e Grave; "Channel Divinity" em juramentos de Paladino).
    # Passa a considerar a subclasse na unicidade.
    remove_index :features, name: "index_features_unique_name_per_class"
    add_index :features, [ :name, :character_class_id, :subclass_id ],
      unique: true, name: "index_features_unique_name_per_class_subclass"
  end
end
