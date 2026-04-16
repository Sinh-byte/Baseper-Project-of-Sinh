module ApplicationHelper
  def project_form_url(project)
    if project.persisted?
      project_path(account_slug: current_account.slug, id: project)
    else
      projects_path(account_slug: current_account.slug)
    end
  end

  def show_client_share_toggle?(project)
    return false unless user_signed_in? && project && current_account
    return false if ClientAccess.restricted?(current_user, project)

    ProjectPolicy.new(current_user, project).show?
  end

  def project_tool_keys_for(_project = nil)
    client_layout? ? Project::CLIENT_TOOL_KEYS : Project::TOOL_KEYS
  end

  def project_members_for_assignee(project)
    return ProjectMembership.none if client_layout?

    project.project_memberships.includes(user: { avatar_attachment: :blob }).role_members.order(:created_at)
  end

end
