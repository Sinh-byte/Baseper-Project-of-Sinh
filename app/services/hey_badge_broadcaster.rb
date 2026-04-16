# frozen_string_literal: true

# Updates the HEY nav ping badge via Turbo Streams (same stream as turbo_stream_from in layouts).
class HeyBadgeBroadcaster
  def self.stream_name_for(user, account)
    "hey_#{user.id}_#{account.id}"
  end

  def self.broadcast_for!(user, account)
    return unless user && account

    count = MentionPing.where(user: user, account: account).unread.count

    Turbo::StreamsChannel.broadcast_replace_to(
      stream_name_for(user, account),
      target: "hey_ping_badge",
      partial: "hey/ping_badge",
      locals: { count: count, account_slug: account.slug }
    )
  end
end
