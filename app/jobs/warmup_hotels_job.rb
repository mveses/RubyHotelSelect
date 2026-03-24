class WarmupHotelsJob < ApplicationJob
  queue_as :default

  def perform
    Hotels::Warmup.call
  end
end

