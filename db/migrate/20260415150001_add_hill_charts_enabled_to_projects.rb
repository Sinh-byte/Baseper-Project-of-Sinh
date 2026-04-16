# frozen_string_literal: true

class AddHillChartsEnabledToProjects < ActiveRecord::Migration[7.2]
  def change
    add_column :projects, :hill_charts_enabled, :boolean, null: false, default: false
  end
end
