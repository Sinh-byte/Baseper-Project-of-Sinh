class ApplicationController < ActionController::Base
  include Pundit::Authorization

  helper_method :current_account
  helper_method :client_layout?
  helper_method :project_tool_card_count

  layout :choose_layout

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  def choose_layout
    client_layout? ? "client" : "application"
  end

  def client_layout?
    return false unless user_signed_in? && current_account

    ClientAccess.account_or_project_client?(current_user, current_account)
  end

  # To-do assignee picker: hide internal teammates from client users.
  def assignee_project_members(project)
    return [] if client_layout?

    project.project_memberships.includes(user: { avatar_attachment: :blob }).role_members.order(:created_at)
  end

  def project_tool_card_count(project, tool)
    return project.tool_count(tool) unless client_layout?

    case tool
    when "messages"
      policy_scope(Message).where(project_id: project.id).count
    when "todos"
      policy_scope(Todo).joins(:todo_list).where(todo_lists: { project_id: project.id }).count
    when "docs"
      policy_scope(Doc).where(project_id: project.id).count
    when "schedule"
      policy_scope(Event).where(project_id: project.id).count
    else
      0
    end
  end

  def current_account
    @current_account
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to perform this action."
    redirect_to(request.referrer.presence || root_path)
  end
end
