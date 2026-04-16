# frozen_string_literal: true

class ChatChannel < ApplicationCable::Channel
  def subscribed
    chat = Chat.find_by(id: params[:chat_id])
    reject unless chat && authorized?(chat)

    stream_for chat
  end

  def typing(_data)
    chat = Chat.find_by(id: params[:chat_id])
    return unless chat && authorized?(chat)

    broadcast_to chat, {
      type: "typing",
      user_id: current_user.id,
      user_name: current_user.name
    }
  end

  private

  def authorized?(chat)
    ProjectPolicy.new(current_user, chat.project).show?
  end
end
