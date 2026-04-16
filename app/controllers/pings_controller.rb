# frozen_string_literal: true

class PingsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  after_action :verify_authorized

  PAGE_SIZE = 40

  def index
    authorize current_account, :team_pings?
    @conversations = policy_scope(Conversation).includes(:members).recent_activity.limit(100)
  end

  def new
    authorize current_account, :team_pings?
    @teammates = teammates_for_new_ping
  end

  def create
    authorize current_account, :team_pings?

    ids = Array.wrap(params[:user_ids]).map(&:to_i).reject(&:zero?).uniq
    others = teammates_for_new_ping.where(id: ids)

    if others.empty?
      flash[:alert] = "Choose at least one teammate."
      redirect_to new_ping_path(account_slug: current_account.slug)
      return
    end

    if others.size == 1
      other = others.first
      @conversation = Conversation.dm_between(current_account, current_user, other) ||
        Conversation.create_dm!(current_account, current_user, other)
    else
      title = params[:title].to_s.strip.presence || "Group chat"
      @conversation = Conversation.create_group!(current_account, current_user, others.to_a, title: title)
    end

    redirect_to ping_path(account_slug: current_account.slug, id: @conversation)
  end

  def show
    @conversation = policy_scope(Conversation).find(params[:id])
    authorize @conversation

    membership = @conversation.conversation_memberships.find_by!(user: current_user)
    membership.update!(last_read_at: Time.current)
    PingDmBadgeBroadcaster.broadcast_for!(current_user, current_account)
    PingSidebarBroadcaster.broadcast_for_user!(current_user, current_account)

    @messages = @conversation.ping_messages.recent_tail(PAGE_SIZE).to_a
    @ping_message = PingMessage.new
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def teammates_for_new_ping
    User.joins(:memberships)
      .where(memberships: { account_id: current_account.id })
      .where.not(memberships: { role: :client })
      .where.not(id: current_user.id)
      .distinct
      .order(:name)
  end
end
