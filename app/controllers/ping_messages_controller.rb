# frozen_string_literal: true

class PingMessagesController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_conversation
  after_action :verify_authorized

  def create
    @ping_message = @conversation.ping_messages.build(ping_message_params.merge(user: current_user, account: current_account))
    authorize @ping_message

    if @ping_message.save
      membership = @conversation.conversation_memberships.find_by!(user: current_user)
      membership.update!(last_read_at: Time.current)
      PingDmBadgeBroadcaster.broadcast_for!(current_user, current_account)

      respond_to do |format|
        format.turbo_stream { head :no_content }
        format.html { redirect_to ping_path(account_slug: current_account.slug, id: @conversation) }
      end
    else
      @messages = @conversation.ping_messages.recent_tail(PingsController::PAGE_SIZE).to_a
      render "pings/show", status: :unprocessable_entity
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_conversation
    @conversation = policy_scope(Conversation).find(params[:ping_id])
  end

  def ping_message_params
    params.require(:ping_message).permit(:body, attachments: [])
  end
end
