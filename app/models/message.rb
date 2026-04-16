# frozen_string_literal: true

class Message < TenantRecord
  belongs_to :project
  belongs_to :author, class_name: "User"

  has_rich_text :body
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :mention_pings, as: :source, dependent: :destroy, class_name: "MentionPing"

  enum :category, { announcement: 0, discussion: 1, fyi: 2, question: 3 }, prefix: true

  validates :title, presence: true

  before_validation :sync_account_from_project

  scope :board_order, -> { order(pinned: :desc, updated_at: :desc) }

  private

  def sync_mention_pings
    MentionPings::Sync.new(self).call
  end

  def sync_account_from_project
    self.account = project&.account if project
  end
end
