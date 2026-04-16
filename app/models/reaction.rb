# frozen_string_literal: true

class Reaction < TenantRecord
  belongs_to :reactable, polymorphic: true
  belongs_to :user

  EMOJI_OPTIONS = %w[👍 ❤️ 😂 🎉 👀].freeze

  validates :emoji, presence: true, length: { maximum: 32 }

  before_validation :sync_account_from_reactable

  scope :group_counts, ->(reactable) { where(reactable: reactable).group(:emoji).count }

  def self.counts_for(reactable)
    group_counts(reactable)
  end

  private

  def sync_account_from_reactable
    self.account =
      case reactable
      when Message
        reactable.account
      when Comment
        reactable.account
      else
        reactable.try(:account)
      end
  end
end
