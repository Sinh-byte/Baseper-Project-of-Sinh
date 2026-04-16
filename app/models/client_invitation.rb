# frozen_string_literal: true

class ClientInvitation < TenantRecord
  belongs_to :project
  belongs_to :invited_by, class_name: "User"

  before_validation :set_defaults, on: :create

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token, presence: true, uniqueness: true
  validate :email_not_already_internal_member, on: :create

  scope :pending, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }

  def expired?
    expires_at <= Time.current
  end

  def pending?
    accepted_at.nil? && !expired?
  end

  private

  def set_defaults
    self.token ||= SecureRandom.urlsafe_base64(32)
    self.expires_at ||= 7.days.from_now
    self.email = email.to_s.strip.downcase
  end

  def email_not_already_internal_member
    u = User.where("LOWER(email) = ?", email.to_s.downcase).first
    return unless u && project

    pm = project.project_memberships.find_by(user: u)
    return unless pm&.role_member?

    errors.add(:email, "is already a member of this project.")
  end
end
