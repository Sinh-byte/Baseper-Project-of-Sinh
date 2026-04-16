# frozen_string_literal: true

class HillChartPointsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_todo_list
  after_action :verify_authorized

  def create
    @point = @todo_list.hill_chart_points.build(
      hill_chart_point_params.merge(account: current_account, last_updated_by: current_user)
    )
    authorize @point

    if @point.save
      render json: {
        x: @point.x_position.to_f,
        y: @point.y_position.to_f,
        created_at: @point.created_at.iso8601
      }, status: :created
    else
      render json: { errors: @point.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_todo_list
    @todo_list = policy_scope(TodoList).where(project: @project).find(params[:todo_list_id])
  end

  def hill_chart_point_params
    params.require(:hill_chart_point).permit(:x_position)
  end
end
