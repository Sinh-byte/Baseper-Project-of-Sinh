# frozen_string_literal: true

class Event < TenantRecord
  belongs_to :project
  belongs_to :creator, class_name: "User"

  validates :title, presence: true
  validates :starts_at, :ends_at, presence: true
  validate :ends_after_starts

  before_validation :sync_account_from_project
  before_validation :normalize_all_day_times

  scope :in_range, ->(range_start, range_end) {
    where("ends_at >= ? AND starts_at <= ?", range_start, range_end)
  }

  private

  def sync_account_from_project
    self.account = project&.account if project
  end

  def normalize_all_day_times
    return unless all_day? && starts_at.present? && ends_at.present?

    z = ActiveSupport::TimeZone["UTC"]
    self.starts_at = z.local(starts_at.year, starts_at.month, starts_at.day, 0, 0, 0)
    self.ends_at = z.local(ends_at.year, ends_at.month, ends_at.day, 23, 59, 59)
  end

  def ends_after_starts
    return if starts_at.blank? || ends_at.blank?

    errors.add(:ends_at, "must be after start time") if ends_at < starts_at
  end
end
