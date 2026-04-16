# frozen_string_literal: true

# Helpers for Pundit scopes: client roles only see rows with client_visible: true.
module ClientVisiblePolicy
  module_function

  def filter_by_project_and_client_visible(scope, user)
    return scope.none unless user

    project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
    return scope.none if project_ids.blank?

    rel = scope.where(project_id: project_ids)
    restricted = ClientAccess.restricted_project_ids(user, project_ids)
    unrestricted = project_ids - restricted

    if restricted.empty?
      rel
    elsif unrestricted.empty?
      rel.where(client_visible: true)
    else
      rel.where(
        "(project_id IN (?) OR (project_id IN (?) AND client_visible = ?))",
        unrestricted,
        restricted,
        true
      )
    end
  end

  def filter_todos_by_todo_list_client_visible(scope, user)
    return scope.none unless user

    project_ids = ProjectPolicy::Scope.new(user, Project).resolve.pluck(:id)
    return scope.none if project_ids.blank?

    base = scope.joins(:todo_list).where(todo_lists: { project_id: project_ids })
    restricted = ClientAccess.restricted_project_ids(user, project_ids)
    unrestricted = project_ids - restricted

    if restricted.empty?
      base
    elsif unrestricted.empty?
      base.where(todo_lists: { client_visible: true })
    else
      base.where(
        "(todo_lists.project_id IN (?) OR (todo_lists.project_id IN (?) AND todo_lists.client_visible = ?))",
        unrestricted,
        restricted,
        true
      )
    end
  end
end
