# frozen_string_literal: true

class CreateFolders < ActiveRecord::Migration[7.2]
  def change
    create_table :folders do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.string :name, null: false
      t.references :parent, foreign_key: { to_table: :folders }
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :folders, [:project_id, :parent_id]
  end
end
