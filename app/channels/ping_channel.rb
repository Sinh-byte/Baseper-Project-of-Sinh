# frozen_string_literal: true

class PingChannel < ApplicationCable::Channel
  def subscribed
    conversation = Conversation.find_by(id: params[:conversation_id])
    reject unless conversation && authorized?(conversation)

    stream_for conversation
  end

  def typing(_data)
    conversation = Conversation.find_by(id: params[:conversation_id])
    return unless conversation && authorized?(conversation)

    broadcast_to conversation, {
      type: "typing",
      user_id: current_user.id,
      user_name: current_user.name
    }
  end

  private

  def authorized?(conversation)
    ConversationPolicy.new(current_user, conversation).show?
  end
end
