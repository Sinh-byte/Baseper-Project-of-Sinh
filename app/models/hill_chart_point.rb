# frozen_string_literal: true

class HillChartPoint < TenantRecord
  belongs_to :todo_list
  belongs_to :last_updated_by, class_name: "User", optional: true

  validates :x_position, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  before_validation :sync_account_from_todo_list
  before_validation :set_y_from_curve

  scope :recent_first, -> { order(created_at: :desc) }

  private

  def sync_account_from_todo_list
    self.account = todo_list&.project&.account if todo_list
  end

  def set_y_from_curve
    self.y_position = HillCurve.y_at(x_position)
  end
end
