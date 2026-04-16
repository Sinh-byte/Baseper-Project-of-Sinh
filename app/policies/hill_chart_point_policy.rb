# frozen_string_literal: true

class HillChartPointPolicy < ApplicationPolicy
  def create?
    return false unless record.is_a?(HillChartPoint)

    tl = record.todo_list
    return false unless tl

    return false unless tl.project.hill_charts_enabled?

    return false if ClientAccess.restricted?(user, tl.project)

    ProjectPolicy.new(user, tl.project).update?
  end
end
