# frozen_string_literal: true

class EventPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      ClientVisiblePolicy.filter_by_project_and_client_visible(scope, user)
    end
  end

  def show?
    return false unless record.is_a?(Event)

    ProjectPolicy.new(user, record.project).show?
  end

  def create?
    return false unless record.is_a?(Event) && record.project
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end

  def update?
    return false unless record.is_a?(Event)
    return false if ClientAccess.restricted?(user, record.project)

    show?
  end

  def destroy?
    update?
  end
end
