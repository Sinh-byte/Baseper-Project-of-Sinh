# frozen_string_literal: true

module Docs
  class BaseController < ApplicationController
    include AccountResolver

    before_action :authenticate_user!
    before_action :require_account!
    before_action :set_project

    after_action :verify_authorized

    private

    def require_account!
      raise ActiveRecord::RecordNotFound unless current_account
    end

    def set_project
      @project = policy_scope(Project).find(params[:project_id])
    end
  end
end
