# frozen_string_literal: true

class Folder < TenantRecord
  belongs_to :project
  belongs_to :parent, class_name: "Folder", optional: true

  has_many :children, class_name: "Folder", foreign_key: :parent_id, inverse_of: :parent, dependent: :destroy
  has_many :docs, dependent: :destroy
  has_many :project_files, dependent: :destroy

  validates :name, presence: true
  validate :parent_same_project
  validate :parent_not_descendant

  before_validation :sync_account_from_project

  scope :roots, -> { where(parent_id: nil) }
  scope :ordered, -> { order(:position, :name) }

  def depth
    return 0 if parent_id.blank?

    parent.depth + 1
  end

  def subtree_ids
    return [] unless persisted?

    [id] + children.flat_map(&:subtree_ids)
  end

  private

  def parent_same_project
    return if parent_id.blank?

    errors.add(:parent_id, "must belong to the same project") unless parent&.project_id == project_id
  end

  def parent_not_descendant
    return if parent_id.blank?

    if parent_id == id
      errors.add(:parent_id, "cannot be itself")
      return
    end

    errors.add(:parent_id, "cannot be a descendant") if subtree_ids.include?(parent_id)
  end

  def sync_account_from_project
    self.account = project&.account if project
  end
end
