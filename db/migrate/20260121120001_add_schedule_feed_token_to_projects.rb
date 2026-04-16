# frozen_string_literal: true

class AddScheduleFeedTokenToProjects < ActiveRecord::Migration[7.2]
  def up
    add_column :projects, :schedule_feed_token, :string
    add_index :projects, :schedule_feed_token, unique: true

    Project.reset_column_information
    Project.unscoped.find_each do |p|
      p.update_column(:schedule_feed_token, SecureRandom.urlsafe_base64(24))
    end
  end

  def down
    remove_index :projects, :schedule_feed_token
    remove_column :projects, :schedule_feed_token
  end
end
