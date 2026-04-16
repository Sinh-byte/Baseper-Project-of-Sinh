# frozen_string_literal: true

class DashboardController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!

  after_action :verify_authorized, only: [:show]

  def show
    authorize current_account, :show?
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end
end
