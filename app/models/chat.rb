# frozen_string_literal: true

class Chat < TenantRecord
  GROUP_WINDOW = 5.minutes

  belongs_to :project
  has_many :chat_messages, dependent: :destroy

  before_validation :sync_account_from_project

  private

  def sync_account_from_project
    self.account = project&.account if project
  end
end
