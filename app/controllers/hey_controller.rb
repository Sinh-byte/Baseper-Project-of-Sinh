# frozen_string_literal: true

class HeyController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!

  after_action :verify_authorized

  def show
    authorize current_account, :show?
    load_hey_data
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def load_hey_data
    @for_you_todos = policy_scope(Todo).incomplete
      .where(assignee_id: current_user.id)
      .where.not(due_date: nil)
      .includes(todo_list: :project)
      .order(:due_date)
      .limit(30)

    @pending_check_ins = policy_scope(CheckInResponse).pending
      .includes(check_in_round: { check_in: :project })
      .order("check_in_rounds.due_at DESC")
      .limit(20)

    project_ids = ProjectPolicy::Scope.new(current_user, Project).resolve.pluck(:id)

    @recent_messages = policy_scope(Message)
      .where(project_id: project_ids)
      .where("messages.created_at > ?", 7.days.ago)
      .includes(:project, :author)
      .order(created_at: :desc)
      .limit(15)

    visible_message_ids = policy_scope(Message).pluck(:id)
    @recent_comments = policy_scope(Comment)
      .where(commentable_type: "Message", commentable_id: visible_message_ids)
      .where("comments.created_at > ?", 7.days.ago)
      .includes(:author, :commentable)
      .order(created_at: :desc)
      .limit(15)

    @activity_items = build_activity(@recent_messages, @recent_comments)

    now = Time.zone.now
    @schedule_events = policy_scope(Event)
      .where(project_id: project_ids)
      .where(starts_at: now..7.days.from_now.end_of_day)
      .includes(:project, :creator)
      .order(:starts_at)
      .limit(50)

    @pings = policy_scope(MentionPing)
      .includes(:source)
      .recent_first
      .limit(40)

    @for_you_cache_key = policy_scope(Todo).where(assignee_id: current_user.id).incomplete.maximum(:updated_at).to_i
    @check_ins_cache_key = policy_scope(CheckInResponse).pending.maximum(:updated_at).to_i
    @activity_cache_key = [
      policy_scope(Message).where(project_id: project_ids).where("messages.created_at > ?", 7.days.ago).maximum(:updated_at),
      policy_scope(Comment).where(commentable_type: "Message", commentable_id: visible_message_ids).where("comments.created_at > ?", 7.days.ago).maximum(:updated_at)
    ].compact.max.to_i
    @schedule_cache_key = policy_scope(Event).where(project_id: project_ids).maximum(:updated_at).to_i
    @pings_cache_key = policy_scope(MentionPing).maximum(:updated_at).to_i
  end

  def build_activity(messages, comments)
    items = []
    messages.each do |m|
      items << { kind: :message, at: m.created_at, record: m }
    end
    comments.each do |c|
      next unless c.commentable.is_a?(Message)

      items << { kind: :comment, at: c.created_at, record: c }
    end
    items.sort_by { |h| -h[:at].to_i }.first(20)
  end
end
