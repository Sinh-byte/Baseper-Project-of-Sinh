# frozen_string_literal: true

class EventsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_event, only: [:update, :destroy]

  after_action :verify_authorized

  def index
    authorize @project, :show?
    range_start = Time.zone.parse(params[:start].to_s) || Time.zone.now.beginning_of_month
    range_end = Time.zone.parse(params[:end].to_s) || Time.zone.now.end_of_month

    evs = policy_scope(Event).where(project_id: @project.id).in_range(range_start, range_end)
    todo_payloads = todo_calendar_payloads(range_start, range_end)

    render json: build_calendar_json(evs) + todo_payloads
  end

  def new
    @event = @project.events.build
    @event.account = current_account
    @event.creator = current_user

    if params[:starts_at].to_s.match?(/\A\d{4}-\d{2}-\d{2}\z/)
      d = Date.parse(params[:starts_at])
      @event.starts_at = d.in_time_zone.beginning_of_day
      @event.ends_at = d.in_time_zone.end_of_day
      @event.all_day = true
    else
      @event.starts_at = parse_time_param(params[:starts_at]) || Time.zone.now.beginning_of_hour
      @event.ends_at = parse_time_param(params[:ends_at]) || @event.starts_at + 1.hour
      @event.all_day = ActiveModel::Type::Boolean.new.cast(params[:all_day])
    end

    authorize @event

    if @event.all_day? && !params[:starts_at].to_s.match?(/\A\d{4}-\d{2}-\d{2}\z/)
      z = Time.zone
      @event.starts_at = z.local(@event.starts_at.year, @event.starts_at.month, @event.starts_at.day, 0, 0, 0)
      @event.ends_at = z.local(@event.ends_at.year, @event.ends_at.month, @event.ends_at.day, 23, 59, 59)
    end

    render layout: false if turbo_frame_request?
  end

  def create
    @event = @project.events.build(event_params)
    @event.account = current_account
    @event.creator = current_user
    authorize @event

    if @event.save
      redirect_to schedule_project_path(account_slug: current_account.slug, id: @project), notice: "Event created."
    else
      render :new, status: :unprocessable_entity, layout: !turbo_frame_request?
    end
  end

  def update
    authorize @event
    if @event.update(event_params)
      head :no_content
    else
      render json: { errors: @event.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @event
    @event.destroy!
    redirect_to schedule_project_path(account_slug: current_account.slug, id: @project), notice: "Event deleted."
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_event
    @event = policy_scope(Event).find_by!(id: params[:id], project_id: @project.id)
  end

  def event_params
    params.require(:event).permit(:title, :description, :starts_at, :ends_at, :all_day, :color, :client_visible)
  end

  def parse_time_param(value)
    return nil if value.blank?

    Time.zone.parse(value.to_s)
  end

  def build_calendar_json(events)
    restricted = ClientAccess.restricted?(current_user, @project)
    events.map do |e|
      {
        id: e.id,
        title: e.title,
        start: e.starts_at.iso8601,
        end: e.ends_at.iso8601,
        allDay: e.all_day,
        backgroundColor: e.color.presence || "#3b82f6",
        borderColor: e.color.presence || "#2563eb",
        editable: !restricted,
        extendedProps: { kind: "event" }
      }
    end
  end

  def todo_calendar_payloads(range_start, range_end)
    todos = policy_scope(Todo)
      .where.not(due_date: nil)
      .where("due_date >= ? AND due_date < ?", range_start.to_date, range_end.to_date)
      .includes(:todo_list)

    todos.map do |t|
      d = t.due_date
      start_t = Time.zone.local(d.year, d.month, d.day, 0, 0, 0)
      end_t = Time.zone.local(d.year, d.month, d.day, 23, 59, 59)
      {
        id: "todo-#{t.id}",
        title: t.title,
        start: start_t.iso8601,
        end: end_t.iso8601,
        allDay: true,
        backgroundColor: "#e2e8f0",
        borderColor: "#94a3b8",
        textColor: "#334155",
        editable: false,
        classNames: ["schedule-todo-marker"],
        extendedProps: { kind: "todo", todoId: t.id }
      }
    end
  end
end
