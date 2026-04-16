# frozen_string_literal: true

class Todo < TenantRecord
  belongs_to :todo_list
  belongs_to :assignee, class_name: "User", optional: true

  has_rich_text :notes

  validates :title, presence: true
  validate :assignee_must_be_project_member

  before_validation :sync_account_from_todo_list
  before_validation :normalize_fields

  scope :ordered, -> { order(:position, :id) }
  scope :incomplete, -> { where(completed_at: nil) }
  scope :completed, -> { where.not(completed_at: nil) }

  def completed?
    completed_at.present?
  end

  private

  def sync_account_from_todo_list
    self.account = todo_list&.account if todo_list
  end

  def normalize_fields
    self.assignee_id = nil if assignee_id.blank?
    self.due_date = nil if due_date.blank?
  end

  def assignee_must_be_project_member
    return if assignee_id.blank?
    return unless todo_list&.project

    unless todo_list.project.members.exists?(id: assignee_id)
      errors.add(:assignee_id, :invalid)
    end
  end
end
