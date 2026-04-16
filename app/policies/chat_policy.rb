# frozen_string_literal: true

class ChatPolicy < ApplicationPolicy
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
    return false unless record.is_a?(Chat)
    return false if ClientAccess.restricted?(user, record.project)

    ProjectPolicy.new(user, record.project).show?
  end
end
