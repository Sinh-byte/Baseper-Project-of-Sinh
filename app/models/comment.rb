# frozen_string_literal: true

class Comment < TenantRecord
  belongs_to :commentable, polymorphic: true
  belongs_to :author, class_name: "User"

  has_rich_text :body

  has_many :mention_pings, as: :source, dependent: :destroy, class_name: "MentionPing"

  validate :body_must_have_text

  before_validation :sync_account_from_commentable
  after_commit :sync_mention_pings, on: [:create, :update]
  after_create :increment_message_comments_count
  after_destroy :decrement_message_comments_count

  scope :chronological, -> { order(created_at: :asc) }

  private

  def sync_mention_pings
    MentionPings::Sync.new(self).call
  end

  def sync_account_from_commentable
    self.account =
      case commentable
      when Message
        commentable.account
      else
        commentable.try(:account)
      end
  end

  def increment_message_comments_count
    return unless commentable_type == "Message"

    Message.increment_counter(:comments_count, commentable_id)
  end

  def decrement_message_comments_count
    return unless commentable_type == "Message"

    Message.decrement_counter(:comments_count, commentable_id)
  end

  def body_must_have_text
    return if body.present? && body.to_plain_text.strip.present?

    errors.add(:body, :blank)
  end
end
