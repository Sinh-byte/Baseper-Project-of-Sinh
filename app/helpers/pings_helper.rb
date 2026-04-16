# frozen_string_literal: true

module PingsHelper
  def ping_dm_unread_count
    return 0 unless user_signed_in? && current_account

    Ping::UnreadCounter.new(current_user, current_account).total
  end

  def recent_ping_sidebar_conversations(user, account, limit: 8)
    Conversation
      .joins(:conversation_memberships)
      .where(conversations: { account_id: account.id }, conversation_memberships: { user_id: user.id })
      .includes(:members, :ping_messages)
      .order(updated_at: :desc)
      .limit(limit)
  end

  def ping_conversation_unread?(conversation, viewer)
    m = conversation.conversation_memberships.find_by(user: viewer)
    return false unless m

    m.unread_from_others_count.positive?
  end
end
