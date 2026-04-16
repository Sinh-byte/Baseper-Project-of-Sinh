# frozen_string_literal: true

class ProjectFilePolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
      return scope.none if project_ids.blank?

      allowed = project_ids - ClientAccess.restricted_project_ids(user, project_ids)
      scope.where(project_id: allowed)
    end
  end

  def show?
    return false unless record.is_a?(ProjectFile)

    ProjectPolicy.new(user, record.project).show?
  end

  def create?
    return false unless record.is_a?(ProjectFile) && record.project
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end

  def update?
    return false unless record.is_a?(ProjectFile)
    return false if ClientAccess.restricted?(user, record.project)

    show?
  end

  def destroy?
    update?
  end
end
