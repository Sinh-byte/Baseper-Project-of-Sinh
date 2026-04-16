# frozen_string_literal: true

class CheckInResponse < TenantRecord
  belongs_to :check_in_round
  belongs_to :user

  has_rich_text :body

  has_one :check_in, through: :check_in_round

  before_validation :sync_account_from_round

  scope :pending, -> { where(submitted_at: nil) }
  scope :submitted, -> { where.not(submitted_at: nil) }

  def pending?
    submitted_at.blank?
  end

  def magic_token
    exp = 14.days.from_now.to_i
    Rails.application.message_verifier(:check_in_magic).generate([id, exp])
  end

  def self.find_by_magic_token!(raw)
    id, exp = Rails.application.message_verifier(:check_in_magic).verify(raw)
    raise ActiveSupport::MessageVerifier::InvalidSignature if Time.current.to_i > exp

    find(id)
  end

  private

  def sync_account_from_round
    self.account = check_in_round&.account if check_in_round
  end
end
