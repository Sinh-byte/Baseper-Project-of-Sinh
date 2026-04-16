# frozen_string_literal: true

module AccountResolver
  extend ActiveSupport::Concern

  included do
    before_action :set_current_account
  end

  private

  def set_current_account
    from_sub = resolve_account_from_subdomain
    from_path = resolve_account_from_path
    if from_sub && from_path && from_sub.id != from_path.id
      raise ActiveRecord::RecordNotFound
    end

    account = from_sub || from_path
    @current_account = account
    ActsAsTenant.current_tenant = account if account
  end

  def resolve_account_from_subdomain
    sub = request.subdomain
    return nil if sub.blank? || Constraints::SubdomainAccountConstraint::EXCLUDED.include?(sub)

    Account.find_by(slug: sub)
  end

  def resolve_account_from_path
    slug = params[:account_slug]
    return nil if slug.blank?

    Account.find_by(slug: slug)
  end
end
