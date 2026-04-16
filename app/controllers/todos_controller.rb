# frozen_string_literal: true

class TodosController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_todo_list
  before_action :set_todo, only: [:show, :update, :destroy, :toggle]
  after_action :verify_authorized

  def show
    authorize @todo
    @project_members = assignee_project_members(@project)
  end

  def new
    @todo = Todo.new(todo_list: @todo_list)
    @project_members = assignee_project_members(@project)
    authorize @todo
  end

  def create
    @todo = Todo.new(todo_params.merge(todo_list: @todo_list, account: current_account, position: next_todo_position))
    authorize @todo

    if @todo.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to project_todo_lists_path(account_slug: current_account.slug, project_id: @project) }
      end
    else
      @project_members = assignee_project_members(@project)
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize @todo
    if @todo.update(todo_params)
      @project_members = assignee_project_members(@project)
      respond_to do |format|
        format.turbo_stream
        format.html do
          redirect_to project_todo_list_todo_path(account_slug: current_account.slug, project_id: @project, todo_list_id: @todo_list, id: @todo),
                      notice: "Saved."
        end
      end
    else
      @project_members = assignee_project_members(@project)
      render :show, status: :unprocessable_entity
    end
  end

  def toggle
    authorize @todo, :toggle?
    if @todo.completed?
      @todo.update!(completed_at: nil)
    else
      @todo.update!(completed_at: Time.current)
    end
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to project_todo_lists_path(account_slug: current_account.slug, project_id: @project) }
    end
  end

  def reorder
    authorize @project, :show?
    return head :forbidden if client_layout?

    ids = Array(params[:todo_ids]).map(&:to_i).reject(&:zero?)
    Todo.transaction do
      ids.each_with_index do |id, index|
        policy_scope(Todo).where(todo_list: @todo_list).find(id).update_column(:position, index)
      end
    end
    head :ok
  end

  def destroy
    authorize @todo
    @todo.destroy!
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to project_todo_lists_path(account_slug: current_account.slug, project_id: @project) }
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

  def set_todo
    @todo = policy_scope(Todo).where(todo_list: @todo_list).find(params[:id])
  end

  def todo_params
    params.require(:todo).permit(:title, :assignee_id, :due_date, :notes)
  end

  def next_todo_position
    (@todo_list.todos.maximum(:position) || -1) + 1
  end
end
