# frozen_string_literal: true

class CreateAccounts < ActiveRecord::Migration[7.2]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :plan, null: false, default: 0
      t.jsonb :settings, null: false, default: {}

      t.timestamps
    end

    add_index :accounts, :slug, unique: true
  end
end
