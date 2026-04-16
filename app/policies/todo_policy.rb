# frozen_string_literal: true

class TodoPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      ClientVisiblePolicy.filter_todos_by_todo_list_client_visible(scope, user)
    end
  end

  def show?
    authorize_project?
  end

  def new?
    authorize_project?
  end

  def create?
    authorize_project?
  end

  def update?
    authorize_project?
  end

  def destroy?
    authorize_project?
  end

  def toggle?
    authorize_project?
  end

  def reorder?
    authorize_project?
  end

  private

  def authorize_project?
    return false unless record.respond_to?(:todo_list) && record.todo_list

    project = record.todo_list.project
    return false if ClientAccess.restricted?(user, project)

    ProjectPolicy.new(user, project).show?
  end
end
