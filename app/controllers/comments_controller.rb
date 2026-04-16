# frozen_string_literal: true

class CommentsController < ApplicationController
  include AccountResolver
  include MessageShowContext

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_message
  after_action :verify_authorized

  def create
    @comment = @message.comments.build(comment_params.merge(author: current_user, account: current_account))
    authorize @comment

    if @comment.save
      NotifySubscribersJob.perform_later(@comment.id)
      respond_to do |format|
        format.turbo_stream
        format.html do
          redirect_to project_message_path(account_slug: current_account.slug, project_id: @project, id: @message),
                      notice: "Comment added."
        end
      end
    else
      assign_message_show_variables
      render "messages/show", status: :unprocessable_entity
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_message
    @message = policy_scope(Message).where(project: @project).find(params[:message_id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
