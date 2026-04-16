# frozen_string_literal: true

class CommentMailer < ApplicationMailer
  def new_comment(recipient, comment)
    @recipient = recipient
    @comment = comment
    @message = comment.commentable
    @project = @message.project
    @author = comment.author

    mail(
      to: recipient.email,
      subject: "New comment on: #{@message.title}"
    )
  end
end
