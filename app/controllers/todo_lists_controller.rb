# frozen_string_literal: true

class TodoListsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  after_action :verify_authorized

  def index
    authorize @project, :show?
    load_index_data
  end

  def create
    @todo_list = TodoList.new(todo_list_params.merge(project: @project, account: current_account, position: next_list_position))
    authorize @todo_list

    if @todo_list.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to project_todo_lists_path(account_slug: current_account.slug, project_id: @project) }
      end
    else
      load_index_data
      render :index, status: :unprocessable_entity
    end
  end

  def reorder
    authorize @project, :show?
    return head :forbidden if client_layout?

    ids = Array(params[:todo_list_ids]).map(&:to_i).reject(&:zero?)
    TodoList.transaction do
      ids.each_with_index do |id, index|
        policy_scope(TodoList).where(project: @project).find(id).update_column(:position, index)
      end
    end
    head :ok
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def load_index_data
    @todo_lists = policy_scope(TodoList).where(project: @project).includes(todos: :assignee, :hill_chart_points).ordered
    @project_members = assignee_project_members(@project)
  end

  def todo_list_params
    params.require(:todo_list).permit(:name, :description, :client_visible)
  end

  def next_list_position
    (@project.todo_lists.maximum(:position) || -1) + 1
  end
end
