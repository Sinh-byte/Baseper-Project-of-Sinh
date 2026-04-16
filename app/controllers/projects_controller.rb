# frozen_string_literal: true

class ProjectsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project, only: [:show, :edit, :update, :archive, :tool_card, :mentionable_users]

  after_action :verify_authorized

  def index
    authorize Project
    @projects = policy_scope(Project).includes(:created_by).order(:name)
  end

  def show
    authorize @project
    if @project.hill_charts_enabled?
      @todo_lists_for_hill = policy_scope(TodoList).where(project: @project).includes(:hill_chart_points).ordered
    end
    @project_memberships =
      if client_layout?
        []
      else
        @project.project_memberships.includes(user: { avatar_attachment: :blob }).order(:created_at)
      end
    @pending_check_in_response = client_layout? ? nil : pending_check_in_response_for(@project, current_user)
  end

  def new
    @project = Project.new
    authorize @project
  end

  def create
    @project = Project.new(project_params)
    @project.account = current_account
    @project.created_by = current_user
    authorize @project

    if @project.save
      ProjectMembership.create!(project: @project, user: current_user, role: :member)
      redirect_to project_path(account_slug: current_account.slug, id: @project), notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @project
  end

  def update
    authorize @project

    if @project.update(project_params)
      redirect_to project_path(account_slug: current_account.slug, id: @project), notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def archive
    authorize @project
    @project.update!(archived_at: Time.current)
    redirect_to projects_path(account_slug: current_account.slug), notice: "Project archived."
  end

  def tool_card
    authorize @project, :tool_card?
    @tool = params[:tool].to_s
    @client_mode = params[:client] == "1"
    allowed = @client_mode ? Project::CLIENT_TOOL_KEYS : Project::TOOL_KEYS

    unless allowed.include?(@tool)
      head :not_found
      return
    end

    render partial: "projects/tool_cards/card",
      locals: { project: @project, tool: @tool, client_mode: @client_mode },
      layout: false
  end

  def mentionable_users
    authorize @project, :show?
    return render json: [] if client_layout?

    members = @project.project_memberships.includes(user: { avatar_attachment: :blob }).order(:created_at).map(&:user)
    render json: members.map { |u| { key: u.name, value: u.name, id: u.id } }
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :color, :emoji, :hill_charts_enabled)
  end

  def pending_check_in_response_for(project, user)
    CheckInResponse.joins(check_in_round: :check_in)
      .where(check_ins: { project_id: project.id, active: true })
      .where(user_id: user.id)
      .merge(CheckInResponse.pending)
      .order("check_in_rounds.due_at DESC")
      .first
  end
end
