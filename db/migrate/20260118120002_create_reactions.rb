# frozen_string_literal: true

class CreateReactions < ActiveRecord::Migration[7.2]
  def change
    create_table :reactions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :reactable, polymorphic: true, null: false
      t.references :user, null: false, foreign_key: true
      t.string :emoji, null: false, limit: 32

      t.timestamps
    end

    add_index :reactions, [:reactable_type, :reactable_id]
    add_index :reactions, [:reactable_type, :reactable_id, :user_id, :emoji],
              unique: true,
              name: "index_reactions_on_reactable_user_emoji"
  end
end
