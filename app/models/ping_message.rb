# frozen_string_literal: true

class PingMessage < TenantRecord
  belongs_to :conversation
  belongs_to :user

  has_many_attached :attachments

  validates :body, presence: true, unless: :attachments_attached?
  validate :body_or_attachments

  before_validation :sync_account_from_conversation

  after_create_commit :broadcast_ping_message
  after_create_commit :broadcast_dm_badges

  scope :chronological, -> { order(created_at: :asc) }

  # Last N messages in chronological order (for chat pane).
  scope :recent_tail, ->(n = 40) {
    ids = order(id: :desc).limit(n).pluck(:id)
    where(id: ids).includes(:user, attachments_attachments: :blob).order(id: :asc)
  }

  GROUP_WINDOW = 5.minutes

  def grouped_with_previous?(previous)
    return false unless previous
    return false unless user_id.present? && previous.user_id == user_id

    (created_at - previous.created_at).abs < GROUP_WINDOW
  end

  private

  def attachments_attached?
    attachments.attached?
  end

  def body_or_attachments
    return if body.to_s.strip.present? || attachments.attached?

    errors.add(:base, "Message cannot be empty")
  end

  def sync_account_from_conversation
    self.account = conversation&.account if conversation
  end

  def broadcast_ping_message
    msg = PingMessage.includes(:user, attachments_attachments: :blob).find(id)
    previous = conversation.ping_messages.where("ping_messages.id < ?", id).order(id: :desc).first
    grouped = msg.grouped_with_previous?(previous)

    html = ApplicationController.render(
      partial: "ping_messages/ping_message",
      locals: { message: msg, grouped: grouped }
    )

    PingChannel.broadcast_to(
      conversation,
      {
        type: "message",
        id: id,
        html: html
      }
    )
  end

  def broadcast_dm_badges
    conversation&.touch_activity!

    conversation.conversation_memberships.includes(:user).find_each do |m|
      next unless m.user

      PingDmBadgeBroadcaster.broadcast_for!(m.user, account)
    end

    PingSidebarBroadcaster.broadcast_for_conversation!(conversation)
  end
end
