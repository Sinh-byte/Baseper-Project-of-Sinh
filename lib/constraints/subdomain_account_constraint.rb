# frozen_string_literal: true

module Constraints
  # True when request uses a tenant subdomain (not www/app).
  class SubdomainAccountConstraint
    EXCLUDED = %w[www app].freeze

    def self.matches?(request)
      sub = request.subdomain
      sub.present? && EXCLUDED.exclude?(sub)
    end
  end
end
