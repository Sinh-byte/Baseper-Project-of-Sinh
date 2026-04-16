# frozen_string_literal: true

class ClientInvitationMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @project = invitation.project
    @account = invitation.account
    @url = client_invitation_url(account_slug: @account.slug, token: invitation.token)

    mail(
      to: invitation.email,
      subject: "You're invited to #{@project.name} on Baseper"
    )
  end
end
