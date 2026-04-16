# frozen_string_literal: true

class Conversation < TenantRecord
  has_many :conversation_memberships, dependent: :destroy
  has_many :members, through: :conversation_memberships, source: :user
  has_many :ping_messages, dependent: :destroy

  validates :title, presence: true, if: :is_group?

  scope :recent_activity, -> { order(updated_at: :desc) }

  # Find existing 1:1 conversation between two users in this account (non-group only).
  def self.dm_between(account, user_a, user_b)
    return nil if user_a.id == user_b.id

    Conversation.where(account: account, is_group: false)
      .joins(:conversation_memberships)
      .where(conversation_memberships: { user_id: [user_a.id, user_b.id] })
      .group("conversations.id")
      .having("COUNT(DISTINCT conversation_memberships.user_id) = 2 AND COUNT(conversation_memberships.id) = 2")
      .first
  end

  def self.create_dm!(account, creator, other_user)
    raise ArgumentError, "same user" if creator.id == other_user.id

    transaction do
      conv = account.conversations.create!(is_group: false, title: nil)
      conv.conversation_memberships.create!(user: creator, last_read_at: Time.current)
      conv.conversation_memberships.create!(user: other_user, last_read_at: nil)
      conv
    end
  end

  def self.create_group!(account, creator, member_users, title:)
    member_users = member_users.uniq
    raise ArgumentError, "need members" if member_users.blank?

    transaction do
      conv = account.conversations.create!(is_group: true, title: title.to_s.strip)
      conv.conversation_memberships.create!(user: creator, last_read_at: Time.current)
      member_users.each do |u|
        next if u.id == creator.id

        conv.conversation_memberships.create!(user: u, last_read_at: nil)
      end
      conv
    end
  end

  def display_label(viewer)
    return title if is_group? && title.present?

    other = members.where.not(id: viewer.id).first
    other&.name.presence || title.presence || "Ping"
  end

  def touch_activity!
    touch # rubocop:disable Rails/SkipsModelValidations
  end
end
