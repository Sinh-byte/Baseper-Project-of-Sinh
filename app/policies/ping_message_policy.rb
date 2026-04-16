# frozen_string_literal: true

class PingMessagePolicy < ApplicationPolicy
  def create?
    ConversationPolicy.new(user, record.conversation).show?
  end
end
