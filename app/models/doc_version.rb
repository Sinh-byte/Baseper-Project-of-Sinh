# frozen_string_literal: true

class DocVersion < TenantRecord
  belongs_to :doc
  belongs_to :edited_by, class_name: "User", optional: true

  validates :body_snapshot, presence: true

  before_validation :sync_account_from_doc

  private

  def sync_account_from_doc
    self.account = doc&.account if doc
  end
end
