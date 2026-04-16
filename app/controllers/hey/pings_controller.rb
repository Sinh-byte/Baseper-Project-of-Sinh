# frozen_string_literal: true

module Hey
  class PingsController < ApplicationController
    include AccountResolver

    before_action :authenticate_user!
    before_action :require_account!
    before_action :set_ping

    after_action :verify_authorized

    def update
      @ping.mark_read!
      HeyBadgeBroadcaster.broadcast_for!(current_user, current_account)

      respond_to do |format|
        format.html { redirect_to hey_path(account_slug: current_account.slug), notice: "Marked as read." }
        format.turbo_stream { head :ok }
      end
    end

    private

    def require_account!
      raise ActiveRecord::RecordNotFound unless current_account
    end

    def set_ping
      @ping = policy_scope(MentionPing).find(params[:id])
      authorize @ping
    end
  end
end
