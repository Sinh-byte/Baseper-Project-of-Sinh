# frozen_string_literal: true

class ChatMessagePolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
      scope.joins(:chat).where(chats: { project_id: project_ids })
    end
  end

  def create?
    return false unless record.is_a?(ChatMessage)

    ProjectPolicy.new(user, record.chat.project).show?
  end
end
