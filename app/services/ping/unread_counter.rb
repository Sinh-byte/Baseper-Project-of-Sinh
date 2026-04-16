# frozen_string_literal: true

module Ping
  class UnreadCounter
    def initialize(user, account)
      @user = user
      @account = account
    end

    def total
      return 0 unless @user && @account

      ConversationMembership
        .joins(:conversation)
        .where(conversations: { account_id: @account.id }, user_id: @user.id)
        .sum { |m| m.unread_from_others_count }
    end
  end
end
