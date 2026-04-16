# frozen_string_literal: true

class CreateDocs < ActiveRecord::Migration[7.2]
  def change
    create_table :docs do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.references :folder, foreign_key: true
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :docs, [:project_id, :folder_id]
  end
end
