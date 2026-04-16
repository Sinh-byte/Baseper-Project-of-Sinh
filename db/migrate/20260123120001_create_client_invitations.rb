# frozen_string_literal: true

class CreateClientInvitations < ActiveRecord::Migration[7.2]
  def change
    create_table :client_invitations do |t|
      t.references :account, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.references :invited_by, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false
      t.string :token, null: false
      t.datetime :expires_at, null: false
      t.datetime :accepted_at

      t.timestamps
    end

    add_index :client_invitations, :token, unique: true
    add_index :client_invitations, [:project_id, :email]
  end
end
