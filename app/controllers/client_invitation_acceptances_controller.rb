# frozen_string_literal: true

# Accept a client invite: set password (new or existing user) and join project.
class ClientInvitationAcceptancesController < ApplicationController
  include AccountResolver

  layout "minimal"

  skip_before_action :authenticate_user!, only: [:show, :update]

  def show
    @invitation = find_invitation!
    @user = User.new(email: @invitation.email)
    @existing_user = User.where("LOWER(email) = ?", @invitation.email.downcase).exists?
  end

  def update
    @invitation = find_invitation!

    if @invitation.accepted_at.present?
      redirect_to new_user_session_path, alert: "This invitation was already accepted. Sign in to continue."
      return
    end

    if @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired."
      return
    end

    existing = User.find_by("LOWER(email) = ?", @invitation.email.downcase)
    permitted = params.require(:user).permit(:name, :password, :password_confirmation)

    user =
      if existing
        unless existing.valid_password?(permitted[:password].to_s)
          flash.now[:alert] = "Incorrect password for this email."
          @user = User.new(email: @invitation.email)
          @existing_user = true
          render :show, status: :unprocessable_entity
          return
        end
        existing
      else
        u = User.new(permitted.merge(email: @invitation.email))
        u.skip_confirmation!
        unless u.save
          @user = u
          @existing_user = false
          render :show, status: :unprocessable_entity
          return
        end
        u
      end

    conflict = Membership.find_by(user: user, account: @invitation.account)
    if conflict && !conflict.role_client?
      flash[:alert] = "Your account already has a team role on this workspace. Contact an admin."
      redirect_to root_path
      return
    end

    ActiveRecord::Base.transaction do
      membership = Membership.find_or_initialize_by(user: user, account: @invitation.account)
      if membership.new_record?
        membership.role = :client
        membership.save!
      end

      pm = ProjectMembership.find_or_initialize_by(user: user, project: @invitation.project)
      pm.role = :client
      pm.save!

      @invitation.update!(accepted_at: Time.current)
    end

    sign_in(user)
    redirect_to project_path(account_slug: @invitation.account.slug, id: @invitation.project_id),
      notice: "Welcome — you now have client access to #{@invitation.project.name}."
  end

  private

  def find_invitation!
    raise ActiveRecord::RecordNotFound unless current_account

    ClientInvitation.find_by!(token: params[:token].to_s, account_id: current_account.id)
  end
end
