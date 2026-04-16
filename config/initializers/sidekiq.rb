# frozen_string_literal: true

Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }

  config.on(:startup) do
    next unless defined?(Sidekiq::Cron::Job)

    unless Sidekiq::Cron::Job.find("check_in_dispatcher_hourly")
      Sidekiq::Cron::Job.create(
        name: "check_in_dispatcher_hourly",
        cron: "0 * * * *",
        class: "CheckInDispatcherJob"
      )
    end
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end
