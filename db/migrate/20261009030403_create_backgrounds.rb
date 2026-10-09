class CreateBackgrounds < ActiveRecord::Migration[8.1]
  def change
    create_table :backgrounds do |t|
      t.string :name, null: false
      # Nome e descrição da feature de background (ex.: "Shelter of the Faithful").
      t.string :feature_name
      t.text :feature_description

      t.timestamps
    end

    add_index :backgrounds, :name, unique: true
  end
end
