# frozen_string_literal: true

class CreateCheckIns < ActiveRecord::Migration[7.2]
  def change
    create_table :check_ins do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.text :question, null: false
      t.jsonb :schedule, null: false, default: {}
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :check_ins, [:project_id, :active]
  end
end
