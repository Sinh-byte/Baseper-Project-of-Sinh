# frozen_string_literal: true

class CheckInRoundPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
      return scope.none if project_ids.blank?

      allowed = project_ids - ClientAccess.restricted_project_ids(user, project_ids)
      scope.joins(:check_in).where(check_ins: { project_id: allowed })
    end
  end

  def show?
    return false unless record.is_a?(CheckInRound)
    return false if ClientAccess.restricted?(user, record.check_in.project)

    ProjectPolicy.new(user, record.check_in.project).show?
  end
end
