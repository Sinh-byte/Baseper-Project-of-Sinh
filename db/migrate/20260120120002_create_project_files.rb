# frozen_string_literal: true

class CreateProjectFiles < ActiveRecord::Migration[7.2]
  def change
    create_table :project_files do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.references :uploader, null: false, foreign_key: { to_table: :users }
      t.references :folder, foreign_key: true
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :project_files, [:project_id, :folder_id]
  end
end
