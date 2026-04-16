# frozen_string_literal: true

class ClientInvitationPolicy < ApplicationPolicy
  def create?
    return false unless record.is_a?(ClientInvitation) && record.project

    ProjectPolicy.new(user, record.project).invite_client?
  end

  def new?
    create?
  end
end
