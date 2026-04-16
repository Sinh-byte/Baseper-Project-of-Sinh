# frozen_string_literal: true

class CheckInResponsesController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_response

  after_action :verify_authorized

  def edit
    authorize @response
  end

  def update
    authorize @response
    if @response.update(response_params.merge(submitted_at: Time.current))
      redirect_to project_path(account_slug: current_account.slug, id: @project), notice: "Check-in submitted."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_response
    @response = policy_scope(CheckInResponse)
      .joins(check_in_round: :check_in)
      .where(check_ins: { project_id: @project.id })
      .find_by!(id: params[:id], user_id: current_user.id)
  end

  def response_params
    params.require(:check_in_response).permit(:body)
  end
end
