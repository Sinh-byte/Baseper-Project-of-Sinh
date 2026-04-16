# frozen_string_literal: true

class CreateHillChartPoints < ActiveRecord::Migration[7.2]
  def change
    create_table :hill_chart_points do |t|
      t.references :account, null: false, foreign_key: true
      t.references :todo_list, null: false, foreign_key: true
      t.references :last_updated_by, foreign_key: { to_table: :users }
      t.decimal :x_position, precision: 6, scale: 2, null: false
      t.decimal :y_position, precision: 6, scale: 2, null: false

      t.timestamps
    end

    add_index :hill_chart_points, [:todo_list_id, :created_at]
  end
end
