# frozen_string_literal: true

class TodoList < TenantRecord
  belongs_to :project

  has_many :todos, dependent: :destroy
  has_many :hill_chart_points, dependent: :destroy

  validates :name, presence: true

  before_validation :sync_account_from_project

  scope :ordered, -> { order(:position, :id) }

  def current_hill_x
    hill_chart_points.recent_first.pick(:x_position)&.to_f || 50.0
  end

  # Older saved positions (excludes latest point — that is the active dot).
  def hill_ghost_points(limit: 12)
    hill_chart_points.recent_first.offset(1).limit(limit).reverse
  end

  private

  def sync_account_from_project
    self.account = project&.account if project
  end
end
