# frozen_string_literal: true

class FolderPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
      scope.where(project_id: project_ids)
    end
  end

  def create?
    return false unless record.is_a?(Folder) && record.project
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end

  def update?
    return false unless record.is_a?(Folder)
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end

  def destroy?
    update?
  end
end
