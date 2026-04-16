# frozen_string_literal: true

class Doc < TenantRecord
  belongs_to :project
  belongs_to :author, class_name: "User"
  belongs_to :folder, optional: true

  has_rich_text :body
  has_many :doc_versions, dependent: :destroy

  validates :title, presence: true

  before_validation :sync_account_from_project

  def create_version_snapshot!(user)
    html = body.to_s
    last = doc_versions.order(created_at: :desc).first
    return if last&.body_snapshot == html

    doc_versions.create!(account: account, edited_by: user, body_snapshot: html)
  end

  def restore_from_version!(version, user)
    raise ArgumentError, "wrong doc" unless version.doc_id == id

    self.body = version.body_snapshot
    save!
    create_version_snapshot!(user)
  end

  private

  def sync_account_from_project
    self.account = project&.account if project
  end
end
