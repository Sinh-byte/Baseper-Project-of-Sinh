# frozen_string_literal: true

class CreateCheckInResponses < ActiveRecord::Migration[7.2]
  def change
    create_table :check_in_responses do |t|
      t.references :account, null: false, foreign_key: true
      t.references :check_in_round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :submitted_at

      t.timestamps
    end

    add_index :check_in_responses, [:check_in_round_id, :user_id], unique: true
  end
end
