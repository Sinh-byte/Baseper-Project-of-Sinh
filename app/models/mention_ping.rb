# frozen_string_literal: true

class MentionPing < TenantRecord
  belongs_to :user
  belongs_to :source, polymorphic: true

  scope :unread, -> { where(read_at: nil) }
  scope :recent_first, -> { order(created_at: :desc) }

  def mark_read!
    return if read_at.present?

    update!(read_at: Time.current)
  end

  def read?
    read_at.present?
  end
end
