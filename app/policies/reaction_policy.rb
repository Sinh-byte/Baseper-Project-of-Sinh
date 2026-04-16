# frozen_string_literal: true

class ReactionPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      visible_message_ids = MessagePolicy::Scope.new(user, Message).resolve.pluck(:id)
      comment_ids = Comment.where(commentable_type: "Message", commentable_id: visible_message_ids).pluck(:id)

      scope.where(
        "(reactable_type = ? AND reactable_id IN (?)) OR (reactable_type = ? AND reactable_id IN (?))",
        "Message",
        visible_message_ids.presence || [0],
        "Comment",
        comment_ids.presence || [0]
      )
    end
  end
end
