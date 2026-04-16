# frozen_string_literal: true

class ChatMessage < TenantRecord
  belongs_to :chat
  belongs_to :user, optional: true

  has_many_attached :attachments

  enum :message_type, { text: 0, system: 1 }, prefix: true

  validates :message_type, presence: true
  validate :body_or_attachments_present

  before_validation :sync_account_from_chat

  after_create_commit :broadcast_to_chat_channel

  scope :chronological, -> { order(created_at: :asc) }
  scope :before_id, ->(id) { where("chat_messages.id < ?", id) }

  def grouped_with_previous?(previous)
    return false unless previous
    return false if message_type == "system" || previous.message_type == "system"
    return false unless user_id.present? && previous.user_id == user_id

    (created_at - previous.created_at).abs < Chat::GROUP_WINDOW
  end

  private

  def sync_account_from_chat
    self.account = chat&.account if chat
  end

  def body_or_attachments_present
    return if message_type == "system"

    text = body.to_s.strip
    return if text.present? || attachments.attached?

    errors.add(:base, "Message cannot be empty")
  end

  def broadcast_to_chat_channel
    msg = ChatMessage.includes(:user, attachments_attachments: :blob).find(id)
    previous = chat.chat_messages.where("id < ?", id).order(id: :desc).first
    grouped = msg.grouped_with_previous?(previous)

    html = ApplicationController.render(
      partial: "chat_messages/chat_message",
      locals: {
        message: msg,
        grouped: grouped
      }
    )

    ChatChannel.broadcast_to(
      msg.chat,
      {
        type: "message",
        id: id,
        html: html
      }
    )
  end
end
