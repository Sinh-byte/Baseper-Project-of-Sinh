# frozen_string_literal: true

class CheckInRound < TenantRecord
  belongs_to :check_in
  has_many :check_in_responses, dependent: :destroy

  validates :period_key, presence: true

  before_validation :sync_account_from_check_in

  delegate :project, :question, to: :check_in

  private

  def sync_account_from_check_in
    self.account = check_in&.account if check_in
  end
end
