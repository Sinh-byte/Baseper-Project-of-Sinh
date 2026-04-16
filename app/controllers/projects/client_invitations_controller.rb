# frozen_string_literal: true

module Projects
  class ClientInvitationsController < ApplicationController
    include AccountResolver

    before_action :authenticate_user!
    before_action :require_account!
    before_action :set_project

    after_action :verify_authorized

    def new
      @invitation = ClientInvitation.new(project: @project, account: current_account)
      authorize @invitation
    end

    def create
      @invitation = ClientInvitation.new(invitation_params.merge(
        project: @project,
        account: current_account,
        invited_by: current_user
      ))
      authorize @invitation

      if @invitation.save
        ClientInvitationMailer.invite(@invitation).deliver_later
        redirect_to edit_project_path(account_slug: current_account.slug, id: @project),
          notice: "Invitation sent to #{@invitation.email}."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def require_account!
      raise ActiveRecord::RecordNotFound unless current_account
    end

    def set_project
      @project = policy_scope(Project).find(params[:project_id])
    end

    def invitation_params
      params.require(:client_invitation).permit(:email)
    end
  end
end
