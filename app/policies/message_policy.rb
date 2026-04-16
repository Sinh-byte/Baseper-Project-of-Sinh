# frozen_string_literal: true

class MessagePolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      ClientVisiblePolicy.filter_by_project_and_client_visible(scope, user)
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
    return false unless record.is_a?(Message)

    authorize_project? && (record.author_id == user.id || can_manage_project?)
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end

  private

  def authorize_project?
    return false unless record.respond_to?(:project) && record.project

    ProjectPolicy.new(user, record.project).show?
  end

  def client_restricted?
    return false unless record.respond_to?(:project) && record.project

    ClientAccess.restricted?(user, record.project)
  end

  def can_manage_project?
    return false unless record.respond_to?(:project)

    ProjectPolicy.new(user, record.project).update?
  end
end
