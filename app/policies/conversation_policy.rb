# frozen_string_literal: true

class ConversationPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      scope.joins(:conversation_memberships).where(conversation_memberships: { user_id: user.id }).distinct
    end
  end

  def show?
    record.conversation_memberships.exists?(user_id: user.id)
  end
end
