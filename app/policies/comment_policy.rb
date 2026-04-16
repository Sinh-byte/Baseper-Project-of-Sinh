# frozen_string_literal: true

class CommentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      visible_ids = MessagePolicy::Scope.new(user, Message).resolve.pluck(:id)
      scope.where(commentable_type: "Message", commentable_id: visible_ids)
    end
  end

  def create?
    return false unless record.is_a?(Comment)
    return false unless record.commentable.is_a?(Message)

    project = record.commentable.project
    return false if ClientAccess.restricted?(user, project)

    ProjectPolicy.new(user, project).show?
  end

  def destroy?
    return false unless record.is_a?(Comment)
    return false unless record.commentable.is_a?(Message)

    msg = record.commentable
    return false if ClientAccess.restricted?(user, msg.project)

    ProjectPolicy.new(user, msg.project).show? && (record.author_id == user.id || ProjectPolicy.new(user, msg.project).update?)
  end
end
