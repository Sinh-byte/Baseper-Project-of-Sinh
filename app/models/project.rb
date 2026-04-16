# frozen_string_literal: true

class Project < TenantRecord
  belongs_to :created_by, class_name: "User"
  has_many :project_memberships, dependent: :destroy
  has_many :members, through: :project_memberships, source: :user
  has_many :todo_lists, dependent: :destroy
  has_many :todos, through: :todo_lists
  has_many :messages, dependent: :destroy
  has_one :chat, dependent: :destroy
  has_many :folders, dependent: :destroy
  has_many :docs, dependent: :destroy
  has_many :project_files, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :check_ins, dependent: :destroy

  validates :name, presence: true

  before_validation :ensure_schedule_feed_token, on: :create

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }

  TOOL_KEYS = %w[todos messages campfire docs schedule check_ins].freeze
  # Campfire, check-ins, and internal member list are hidden in the client layout.
  CLIENT_TOOL_KEYS = %w[todos messages docs schedule].freeze

  TOOL_LABELS = {
    "todos" => "Todos",
    "messages" => "Messages",
    "campfire" => "Campfire",
    "docs" => "Docs",
    "schedule" => "Schedule",
    "check_ins" => "Check-ins"
  }.freeze

  def archived?
    archived_at.present?
  end

  def tool_count(tool_key)
    return todos_count if tool_key == "todos"
    return messages_count if tool_key == "messages"
    return chat_messages_count if tool_key == "campfire"
    return docs_tool_count if tool_key == "docs"
    return events.count if tool_key == "schedule"
    return check_ins.active.count if tool_key == "check_ins"

    0
  end

  def todos_count
    todos.count
  end

  def messages_count
    messages.count
  end

  def chat_messages_count
    chat&.chat_messages&.count.to_i
  end

  def docs_tool_count
    folders.count + docs.count + project_files.count
  end

  private

  def ensure_schedule_feed_token
    self.schedule_feed_token ||= SecureRandom.urlsafe_base64(24)
  end
end
