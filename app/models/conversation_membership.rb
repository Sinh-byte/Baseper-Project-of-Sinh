# frozen_string_literal: true

class ConversationMembership < ApplicationRecord
  belongs_to :conversation
  belongs_to :user

  validates :user_id, uniqueness: { scope: :conversation_id }

  def unread_from_others_count
    ts = last_read_at || Time.zone.at(0)
    conversation.ping_messages.where.not(user_id: user_id).where("ping_messages.created_at > ?", ts).count
  end
end
