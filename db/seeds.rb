cities_and_towns = [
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
]

cities_and_towns.each do |name|
  city = City.find_or_create_by!(name: name)
  city.coat_of_arms_url = "https://example.com/coat_of_arms/#{name}.png"
  city.save!
end
