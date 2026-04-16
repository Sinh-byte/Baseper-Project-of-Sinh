# frozen_string_literal: true

class ChatsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_chat
  after_action :verify_authorized

  PAGE_SIZE = 30

  def show
    authorize @chat
    load_messages_tail
    @message = ChatMessage.new
  end

  def older
    authorize @chat
    before_id = params.require(:before_id).to_i
    anchor = @chat.chat_messages.find_by(id: before_id)
    head :not_found and return unless anchor

    @messages = @chat.chat_messages
      .where("chat_messages.id < ?", before_id)
      .order(id: :desc)
      .limit(PAGE_SIZE)
      .includes(:user, attachments_attachments: :blob)
      .to_a
      .reverse

    @previous_before_batch = @messages.first && @chat.chat_messages.where("id < ?", @messages.first.id).order(id: :desc).first
    @anchor_message = anchor
    @has_more = @messages.any? && @chat.chat_messages.where("id < ?", @messages.first.id).exists?

    respond_to do |format|
      format.turbo_stream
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

  def load_messages_tail
    ids = @chat.chat_messages.order(id: :desc).limit(PAGE_SIZE).pluck(:id)
    @messages = @chat.chat_messages.where(id: ids).includes(:user, attachments_attachments: :blob).order(:id).to_a
    @has_more = @messages.any? && @chat.chat_messages.where("id < ?", @messages.first.id).exists?
    @oldest_loaded_id = @messages.first&.id
  end
end
