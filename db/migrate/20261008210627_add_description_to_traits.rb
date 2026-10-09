class AddDescriptionToTraits < ActiveRecord::Migration[8.1]
  def change
    add_column :traits, :description, :text
  end
end
