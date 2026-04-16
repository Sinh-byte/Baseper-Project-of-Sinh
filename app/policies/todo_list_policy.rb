# frozen_string_literal: true

class TodoListPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      ClientVisiblePolicy.filter_by_project_and_client_visible(scope, user)
    end
  end

  def create?
    return false unless record.is_a?(TodoList)
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end

  def update?
    create?
  end

  def destroy?
    create?
  end
end
