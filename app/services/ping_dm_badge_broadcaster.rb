# frozen_string_literal: true

# Turbo Stream: unread count badge next to "Pings" in the global sidebar.
class PingDmBadgeBroadcaster
  def self.stream_name_for(user, account)
    "ping_dm_#{user.id}_#{account.id}"
  end

  def self.broadcast_for!(user, account)
    return unless user && account

    count = Ping::UnreadCounter.new(user, account).total

    Turbo::StreamsChannel.broadcast_replace_to(
      stream_name_for(user, account),
      target: "ping_dm_nav_badge",
      partial: "pings/dm_badge",
      locals: { count: count }
    )
  end
end
