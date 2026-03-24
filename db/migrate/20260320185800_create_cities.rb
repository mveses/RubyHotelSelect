class CreateCities < ActiveRecord::Migration[7.0]
  def change
    create_table :cities, if_not_exists: true do |t|
      t.string :name, null: false
      t.string :coat_of_arms_url

      t.timestamps
    end

    add_index :cities, :name, unique: true, if_not_exists: true
  end
end
