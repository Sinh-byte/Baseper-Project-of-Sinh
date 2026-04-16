# frozen_string_literal: true

class CreatePingConversations < ActiveRecord::Migration[7.2]
  def change
    create_table :conversations do |t|
      t.references :account, null: false, foreign_key: true
      t.string :title
      t.boolean :is_group, null: false, default: false

      t.timestamps
    end

    add_index :conversations, [:account_id, :updated_at]

    create_table :conversation_memberships do |t|
      t.references :conversation, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :last_read_at

      t.timestamps
    end

    add_index :conversation_memberships, [:conversation_id, :user_id], unique: true
    add_index :conversation_memberships, [:user_id, :updated_at]

    create_table :ping_messages do |t|
      t.references :account, null: false, foreign_key: true
      t.references :conversation, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body

      t.timestamps
    end

    add_index :ping_messages, [:conversation_id, :created_at]
  end
end
