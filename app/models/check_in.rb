# frozen_string_literal: true

class CheckIn < TenantRecord
  belongs_to :project

  has_many :check_in_rounds, dependent: :destroy

  validates :question, presence: true

  before_validation :sync_account_from_project

  scope :active, -> { where(active: true) }

  # schedule jsonb keys: frequency ("daily"|"weekly"), time ("09:00"), day_of_week (0-6, Sunday=0) for weekly
  def schedule_hash
    (schedule || {}).with_indifferent_access
  end

  private

  def sync_account_from_project
    self.account = project&.account if project
  end
end
