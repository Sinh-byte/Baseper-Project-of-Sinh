# frozen_string_literal: true

class CreateCheckInRounds < ActiveRecord::Migration[7.2]
  def change
    create_table :check_in_rounds do |t|
      t.references :account, null: false, foreign_key: true
      t.references :check_in, null: false, foreign_key: true
      t.string :period_key, null: false
      t.datetime :due_at, null: false

      t.timestamps
    end

    add_index :check_in_rounds, [:check_in_id, :period_key], unique: true
  end
end
