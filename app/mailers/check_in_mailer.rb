# frozen_string_literal: true

class CheckInMailer < ApplicationMailer
  def prompt(check_in_response)
    @response = check_in_response
    @round = check_in_response.check_in_round
    @check_in = @round.check_in
    @project = @check_in.project
    @user = check_in_response.user
    @question = @check_in.question
    @magic_url = magic_check_in_url(
      account_slug: @check_in.account.slug,
      token: check_in_response.magic_token
    )

    mail(
      to: @user.email,
      subject: "Check-in: #{@project.name}"
    )
  end
end
