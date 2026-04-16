# frozen_string_literal: true

class CheckInRoundsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_check_in
  before_action :set_round

  after_action :verify_authorized

  def show
    authorize @round
    @responses = @round.check_in_responses.includes(:user).order(:user_id)
    @pending_responses = @responses.select(&:pending?)
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_check_in
    @check_in = policy_scope(CheckIn).find_by!(id: params[:check_in_id], project_id: @project.id)
  end

  def set_round
    @round = policy_scope(CheckInRound).find_by!(id: params[:id], check_in_id: @check_in.id)
  end
end
