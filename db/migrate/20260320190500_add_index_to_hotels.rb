class AddIndexToHotels < ActiveRecord::Migration[7.0]
  def up
    enable_extension "pg_trgm" unless extension_enabled?("pg_trgm")
    add_index :hotels, :display_name, using: :gin, opclass: :gin_trgm_ops, name: "index_hotels_on_display_name_trgm"
  end

  def down
    remove_index :hotels, name: "index_hotels_on_display_name_trgm"
    disable_extension "pg_trgm" if extension_enabled?("pg_trgm")
  end
end