# frozen_string_literal: true

class CheckInResponsePolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
      return scope.none if project_ids.blank?

      allowed = project_ids - ClientAccess.restricted_project_ids(user, project_ids)
      scope.where(user_id: user.id).joins(check_in_round: :check_in).where(check_ins: { project_id: allowed })
    end
  end

  def edit?
    return false unless record.is_a?(CheckInResponse)
    return false if ClientAccess.restricted?(user, record.check_in.project)

    record.user_id == user.id && ProjectPolicy.new(user, record.check_in.project).show?
  end

  def update?
    edit?
  end
end
