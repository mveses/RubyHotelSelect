require "net/http"
require "uri"

module Hotels
  class Warmup
    DEFAULT_CITIES = [
      "Daugavpils",
      "Jelgava",
      "Jurmala",
      "Liepaja",
      "Rezekne",
      "Riga",
      "Ventspils",
      "Sigulda",
      "Cesis",
      "Kuldiga",
    ].freeze

    def self.call(cities: DEFAULT_CITIES)
      new(cities: cities).call
    end

    def initialize(cities:)
      @cities = cities
    end

    def call
      @cities.each do |city_name|
        city = City.find_or_create_by!(name: city_name)
        city.coat_of_arms_url = "https://example.com/coat_of_arms/#{city_name}.png"
        city.save!

        hotels = fetch_hotels_for(city_name)

        Hotel.transaction do
          Hotel.where(city_id: city.id).delete_all
          hotels.each do |display_name|
            Hotel.create!(city_id: city.id, display_name: display_name)
          end
        end
      end
    end

    private

    def fetch_hotels_for(city_name)
      uri = URI("http://nominatim:8080/search?q=Hotels%20in%20#{city_name}&format=json")
      res = Net::HTTP.get_response(uri)
      return [] unless res.is_a?(Net::HTTPSuccess)

      JSON.parse(res.body).map { |row| row["display_name"] }.compact
    rescue JSON::ParserError
      []
    end
  end
end

