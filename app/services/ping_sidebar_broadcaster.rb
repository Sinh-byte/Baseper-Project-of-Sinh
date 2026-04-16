# frozen_string_literal: true

# Refreshes the recent-conversations list in the sidebar for each participant.
class PingSidebarBroadcaster
  def self.stream_name_for(user, account)
    "ping_sidebar_#{user.id}_#{account.id}"
  end

  def self.broadcast_for_conversation!(conversation)
    account = conversation.account
    conversation.members.uniq.each do |user|
      broadcast_for_user!(user, account)
    end
  end

  def self.broadcast_for_user!(user, account)
    return unless user && account

    Turbo::StreamsChannel.broadcast_replace_to(
      stream_name_for(user, account),
      target: "ping_sidebar_list",
      partial: "pings/sidebar_list",
      locals: { user: user, account: account }
    )
  end
end
