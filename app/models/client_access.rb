# frozen_string_literal: true

# Visibility rules for account-level + project-level "client" roles.
module ClientAccess
  module_function

  def restricted?(user, project)
    return false unless user && project

    am = user.memberships.find_by(account: project.account)
    return true if am&.role_client?

    user.project_memberships.find_by(project: project)&.role_client?
  end

  def restricted_project_ids(user, project_ids)
    return [] if project_ids.blank? || !user

    account = ActsAsTenant.current_tenant
    return [] unless account

    am = user.memberships.find_by(account: account)
    return project_ids if am&.role_client?

    user.project_memberships.where(project_id: project_ids, role: :client).pluck(:project_id)
  end

  def account_or_project_client?(user, account)
    return false unless user && account

    am = user.memberships.find_by(account: account)
    return true if am&.role_client?

    user.project_memberships.where(role: :client).joins(:project).where(projects: { account_id: account.id }).exists?
  end
end
