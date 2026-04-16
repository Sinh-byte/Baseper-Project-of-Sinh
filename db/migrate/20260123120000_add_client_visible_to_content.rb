# frozen_string_literal: true

class AddClientVisibleToContent < ActiveRecord::Migration[7.2]
  def change
    add_column :messages, :client_visible, :boolean, null: false, default: false
    add_column :docs, :client_visible, :boolean, null: false, default: false
    add_column :todo_lists, :client_visible, :boolean, null: false, default: false
    add_column :events, :client_visible, :boolean, null: false, default: false
  end
end
