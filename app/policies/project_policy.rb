# frozen_string_literal: true

class ProjectPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope = super
      return scope.none unless user

      account = ActsAsTenant.current_tenant
      return scope.none unless account

      am = user.memberships.find_by(account: account)
      return scope.none unless am

      if am.role_owner? || am.role_admin?
        scope
      else
        scope.joins(:project_memberships).where(project_memberships: { user_id: user.id }).distinct
      end
    end
  end

  def index?
    account_membership.present?
  end

  def show?
    return false unless project_record?
    account_membership.present? && (account_owner_or_admin? || project_member?)
  end

  def create?
    account_membership.present? && !account_membership.role_client?
  end

  def new?
    create?
  end

  def update?
    can_manage_project?
  end

  def edit?
    update?
  end

  def archive?
    can_manage_project?
  end

  def tool_card?
    show?
  end

  def invite_client?
    return false unless project_record?

    can_manage_project? || account_owner_or_admin?
  end

  private

  def project_record?
    record.is_a?(Project)
  end

  def account_membership
    return @account_membership if defined?(@account_membership)

    @account_membership = user&.memberships&.find_by(account: ActsAsTenant.current_tenant)
  end

  def account_owner_or_admin?
    return false unless account_membership

    account_membership.role_owner? || account_membership.role_admin?
  end

  def project_member?
    return false unless project_record?

    record.project_memberships.exists?(user_id: user.id)
  end

  def can_manage_project?
    return false unless project_record?
    return false unless account_membership

    return true if account_owner_or_admin?

    pm = record.project_memberships.find_by(user_id: user.id)
    pm&.role_member?
  end
end
