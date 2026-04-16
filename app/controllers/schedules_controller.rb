# frozen_string_literal: true

class SchedulesController < ApplicationController
  include AccountResolver

  after_action :verify_authorized, unless: :ics_request?

  def show
    raise ActiveRecord::RecordNotFound unless current_account

    if ics_request?
      @project = current_account.projects.find(params[:id])
      return head :unauthorized unless ics_authorized?

      send_data ScheduleIcalFeed.new(@project).to_ics,
        type: "text/calendar; charset=utf-8",
        disposition: "inline",
        filename: "baseper-#{@project.id}-schedule.ics"
      return
    end

    authenticate_user!
    @project = policy_scope(Project).find(params[:id])
    authorize @project, :show?
  end

  private

  def ics_request?
    request.path.end_with?(".ics") || request.format.to_sym == :ics || params[:format].to_s == "ics"
  end

  def ics_authorized?
    token = params[:token].to_s
    return false if token.blank? || @project.schedule_feed_token.blank?

    ActiveSupport::SecurityUtils.secure_compare(@project.schedule_feed_token, token)
  end
end
