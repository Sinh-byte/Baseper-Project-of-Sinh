# frozen_string_literal: true

class MessagesController < ApplicationController
  include AccountResolver
  include MessageShowContext

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_message, only: [:show, :edit, :update, :destroy]
  after_action :verify_authorized

  def index
    authorize @project, :show?
    @messages = policy_scope(Message).where(project: @project).board_order.includes(:author)
  end

  def show
    authorize @message
    assign_message_show_variables
  end

  def new
    @message = @project.messages.build(author: current_user, account: current_account)
    authorize @message
  end

  def create
    @message = @project.messages.build(message_params.merge(author: current_user, account: current_account))
    authorize @message

    if @message.save
      redirect_to project_message_path(account_slug: current_account.slug, project_id: @project, id: @message),
                  notice: "Message posted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @message
  end

  def update
    authorize @message

    if @message.update(message_params)
      redirect_to project_message_path(account_slug: current_account.slug, project_id: @project, id: @message),
                  notice: "Message updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @message
    @message.destroy!
    redirect_to project_messages_path(account_slug: current_account.slug, project_id: @project),
                notice: "Message deleted."
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_message
    @message = policy_scope(Message).where(project: @project).find(params[:id])
  end

  def message_params
    params.require(:message).permit(:title, :category, :pinned, :body, :client_visible)
  end
end
