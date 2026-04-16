# frozen_string_literal: true

class CreateMentionPings < ActiveRecord::Migration[7.2]
  def change
    create_table :mention_pings do |t|
      t.references :account, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :source, polymorphic: true, null: false
      t.datetime :read_at

      t.timestamps
    end

    add_index :mention_pings, [:user_id, :read_at]
    add_index :mention_pings, [:user_id, :source_type, :source_id], unique: true, name: "index_mention_pings_on_user_and_source"
  end
end
