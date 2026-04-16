# frozen_string_literal: true

class ChatMessagesController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_chat
  after_action :verify_authorized

  def create
    @message = @chat.chat_messages.build(chat_message_params.merge(user: current_user, account: current_account))
    authorize @message

    if @message.save
      respond_to do |format|
        format.turbo_stream { head :no_content }
        format.html { redirect_to project_chat_path(account_slug: current_account.slug, project_id: @project) }
      end
    else
      ids = @chat.chat_messages.order(id: :desc).limit(ChatsController::PAGE_SIZE).pluck(:id)
      @messages = @chat.chat_messages.where(id: ids).includes(:user, attachments_attachments: :blob).order(:id).to_a
      @has_more = @messages.any? && @chat.chat_messages.where("id < ?", @messages.first.id).exists?
      @oldest_loaded_id = @messages.first&.id
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_chat
    @chat = @project.chat || @project.create_chat!(account: current_account)
  end

  def chat_message_params
    params.require(:chat_message).permit(:body, attachments: [])
  end
end
