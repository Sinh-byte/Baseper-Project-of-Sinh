# frozen_string_literal: true

class CreateChatMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :chat_messages do |t|
      t.references :account, null: false, foreign_key: true
      t.references :chat, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.text :body
      t.integer :message_type, null: false, default: 0

      t.timestamps
    end

    add_index :chat_messages, [:chat_id, :created_at]
  end
end
