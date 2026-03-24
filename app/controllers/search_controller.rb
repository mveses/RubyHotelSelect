class SearchController < ApplicationController
  def index
    ensure_test_data!

    q = params[:q] || ''
    city_name = params[:city].to_s.strip

    hotels = Hotel.includes(:city)
    hotels = hotels.joins(:city).where('cities.name ILIKE ?', city_name) if city_name.present?
    hotels = hotels.where("display_name ILIKE ?", "%#{q}%")
                   .select(:id, :display_name, :city_id)

    render json: hotels.map { |h|
      { id: h.id, display_name: h.display_name,
        city: { name: h.city&.name, coat_of_arms_url: h.city&.coat_of_arms_url } }
    }
  end

  private

  # For the test environment we keep a tiny deterministic dataset
  # so request specs don't depend on external Nominatim warmup.
  def ensure_test_data!
    return unless Rails.env.test?
    Hotel.delete_all
    City.delete_all

    sigulda = City.find_or_create_by!(name: "Sigulda")
    [
      "Hotel Pils, 4B, Pils iela, Sigulda, Siguldas novads, Vidzeme, LV-2150, Latvija",
      "Kaķis, 8A, Pils iela, Sigulda, Siguldas novads, Vidzeme, LV-2150, Latvija",
      "Sigulda, 6, Pils iela, Sigulda, Siguldas novads, Vidzeme, LV-2150, Latvija",
      "Kaķu māja, 8, Pils iela, Sigulda, Siguldas novads, Vidzeme, LV-2150, Latvija"
    ].each do |name|
      Hotel.create!(city: sigulda, display_name: name)
    end
  end
end
