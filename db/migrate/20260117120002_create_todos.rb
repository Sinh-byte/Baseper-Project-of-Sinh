# frozen_string_literal: true

class CreateTodos < ActiveRecord::Migration[7.2]
  def change
    create_table :todos do |t|
      t.references :account, null: false, foreign_key: true
      t.references :todo_list, null: false, foreign_key: true
      t.string :title, null: false
      t.references :assignee, foreign_key: { to_table: :users }
      t.date :due_date
      t.datetime :completed_at
      t.integer :position, null: false, default: 0

      t.timestamps
    end

    add_index :todos, [:todo_list_id, :position]
    add_index :todos, [:todo_list_id, :completed_at]
  end
end
