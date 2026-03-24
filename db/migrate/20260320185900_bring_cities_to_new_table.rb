class BringCitiesToNewTable < ActiveRecord::Migration[7.0]
  def up
    return unless table_exists?(:hotels) && column_exists?(:hotels, :city)

    add_reference :hotels, :city, foreign_key: true, if_not_exists: true

    execute <<~SQL
      INSERT INTO cities (name, created_at, updated_at, coat_of_arms_url)
      SELECT DISTINCT 
        TRIM(city),
        NOW(),
        NOW(),
        'https://example.com/coat_of_arms/' || TRIM(city) || '.png'
      FROM hotels
      WHERE city IS NOT NULL AND TRIM(city) <> ''
      ON CONFLICT (name) DO NOTHING
    SQL

    execute <<~SQL
      UPDATE hotels
      SET city_id = cities.id
      FROM cities
      WHERE TRIM(hotels.city) = cities.name
    SQL

    missing_count = select_value("SELECT COUNT(*) FROM hotels WHERE city_id IS NULL").to_i
    raise "Cannot enforce NOT NULL: #{missing_count} hotels have empty city" if missing_count.positive?

    change_column_null :hotels, :city_id, false
    remove_column :hotels, :city, :string
  end

  def down
    add_column :hotels, :city, :string

    execute <<~SQL
      UPDATE hotels
      SET city = cities.name
      FROM cities
      WHERE hotels.city_id = cities.id
    SQL

    remove_reference :hotels, :city, foreign_key: true, if_not_exists: false
  end
end