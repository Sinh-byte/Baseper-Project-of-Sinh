# frozen_string_literal: true

class ProjectFile < TenantRecord
  belongs_to :project
  belongs_to :uploader, class_name: "User"
  belongs_to :folder, optional: true

  has_one_attached :file

  validate :file_must_be_attached, on: :create

  scope :ordered, -> { order(:position, :created_at) }

  before_validation :sync_account_from_project

  def display_name
    file.attached? ? file.filename.to_s : "Untitled"
  end

  def image?
    file.attached? && file.image?
  end

  def pdf?
    file.attached? && file.content_type.to_s == "application/pdf"
  end

  private

  def file_must_be_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def sync_account_from_project
    self.account = project&.account if project
  end
end
