namespace :hotels do
  desc "Warm up hotels data from local nominatim"
  task warmup: :environment do
    WarmupHotelsJob.perform_now
  end
end

