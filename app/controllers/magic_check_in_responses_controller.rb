# frozen_string_literal: true

# Token-based submission without login (magic link from email).
class MagicCheckInResponsesController < ApplicationController
  include AccountResolver

  before_action :load_response_from_token
  layout "minimal"

  def show
    render :edit
  end

  def update
    if @response.update(response_params.merge(submitted_at: Time.current))
      redirect_to magic_check_in_path(account_slug: params[:account_slug], token: params[:token]),
        notice: "Thanks — your check-in was saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def load_response_from_token
    raise ActiveRecord::RecordNotFound unless current_account

    @response = CheckInResponse.find_by_magic_token!(params[:token])
    raise ActiveRecord::RecordNotFound unless @response.account_id == current_account.id

    ActsAsTenant.current_tenant = @response.account
  end

  def response_params
    params.require(:check_in_response).permit(:body)
  end
end
