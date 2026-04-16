# frozen_string_literal: true

class MentionPingPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      scope.where(user_id: user.id)
    end
  end

  def update?
    return false unless record.is_a?(MentionPing)

    record.user_id == user.id
  end
end
