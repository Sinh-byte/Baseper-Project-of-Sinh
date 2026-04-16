# frozen_string_literal: true

class CreateMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :messages do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.integer :category, null: false, default: 1
      t.boolean :pinned, null: false, default: false
      t.integer :comments_count, null: false, default: 0

      t.timestamps
    end

    add_index :messages, [:project_id, :pinned]
    add_index :messages, [:project_id, :updated_at]
  end
end
