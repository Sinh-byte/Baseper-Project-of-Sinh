# frozen_string_literal: true

class AccountPolicy < ApplicationPolicy
  def show?
    user.present? && user.memberships.exists?(account_id: record.id)
  end

  # Direct / group messages (Pings) — team only, not client-role users.
  def team_pings?
    return false unless user

    m = user.memberships.find_by(account_id: record.id)
    m.present? && !m.role_client?
  end
end
