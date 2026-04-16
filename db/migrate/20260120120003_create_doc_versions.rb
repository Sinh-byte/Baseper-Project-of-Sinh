# frozen_string_literal: true

class CreateDocVersions < ActiveRecord::Migration[7.2]
  def change
    create_table :doc_versions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :doc, null: false, foreign_key: true
      t.text :body_snapshot, null: false
      t.references :edited_by, null: true, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :doc_versions, [:doc_id, :created_at]
  end
end
