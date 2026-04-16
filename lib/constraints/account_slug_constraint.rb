# frozen_string_literal: true

module Constraints
  # Excludes reserved first path segments so Devise (/users/...) and assets are not captured as :account_slug.
  class AccountSlugConstraint
    RESERVED = %w[
      users rails assets service-worker manifest up
      rails_health_check pwa_service_worker pwa_manifest
      projects
    ].freeze

    def self.matches?(request)
      match = request.path.match(%r{\A/([^/]+)})
      return false unless match

      segment = match[1]
      RESERVED.exclude?(segment) && segment.match?(/\A[a-z0-9][a-z0-9\-]*\z/)
    end
  end
end
