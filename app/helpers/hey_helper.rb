# frozen_string_literal: true

module HeyHelper
  def hey_unread_ping_count
    return 0 unless user_signed_in? && current_account

    MentionPing.where(user: current_user, account: current_account).unread.count
  end

  def hey_ping_path_for(ping)
    case ping.source
    when Message
      project_message_path(
        account_slug: current_account.slug,
        project_id: ping.source.project_id,
        id: ping.source_id
      )
    when Comment
      c = ping.source
      return "#" unless c.commentable.is_a?(Message)

      project_message_path(
        account_slug: current_account.slug,
        project_id: c.commentable.project_id,
        id: c.commentable_id,
        anchor: dom_id(c)
      )
    else
      hey_path(account_slug: current_account.slug)
    end
  end

  def hey_ping_label(ping)
    case ping.source
    when Message
      "Message: #{ping.source.title.truncate(60)}"
    when Comment
      "Comment on: #{ping.source.commentable.try(:title).to_s.truncate(50)}"
    else
      "Mention"
    end
  end
end
