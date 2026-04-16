# frozen_string_literal: true

class NotifySubscribersJob < ApplicationJob
  queue_as :default

  def perform(comment_id)
    comment = Comment.find_by(id: comment_id)
    return unless comment&.commentable.is_a?(Message)

    message = comment.commentable
    project = message.project
    author = comment.author

    recipients = project.project_memberships.where.not(user_id: author.id)
    recipients = recipients.where(role: :member) unless message.client_visible?
    recipient_ids = recipients.distinct.pluck(:user_id)
    User.where(id: recipient_ids).find_each do |user|
      CommentMailer.new_comment(user, comment).deliver_now
    end
  end
end
