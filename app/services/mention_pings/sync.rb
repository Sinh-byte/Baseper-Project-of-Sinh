# frozen_string_literal: true

module MentionPings
  # Parses @Name in rich text and syncs MentionPing rows for Message / Comment.
  class Sync
    def initialize(record)
      @record = record
    end

    def call
      project = project_for(@record)
      return unless project

      author_id = @record.try(:author_id)
      mentioned_ids = extract_mentioned_user_ids(project, author_id)

      ActsAsTenant.with_tenant(project.account) do
        sync_pings!(mentioned_ids, author_id, project.account)
      end
    end

    private

    def project_for(record)
      case record
      when Message
        record.project
      when Comment
        record.commentable.is_a?(Message) ? record.commentable.project : nil
      end
    end

    def extract_mentioned_user_ids(project, author_id)
      text = plain_text_for(@record)
      return [] if text.blank?

      text_down = text.downcase
      members = project.project_memberships.includes(:user).map(&:user).uniq
      sorted = members.sort_by { |u| -u.name.to_s.length }

      mentioned = []
      sorted.each do |user|
        next if user.id == author_id
        next if user.name.blank?

        token = "@#{user.name}"
        mentioned << user.id if text.include?(token) || text_down.include?(token.downcase)
      end

      mentioned.uniq
    end

    def plain_text_for(record)
      return "" unless record.respond_to?(:body)

      record.body.to_plain_text.to_s
    rescue StandardError
      ""
    end

    def sync_pings!(mentioned_ids, author_id, account)
      scope = MentionPing.where(source: @record)
      existing = scope.pluck(:user_id)
      to_remove = existing - mentioned_ids
      to_add = mentioned_ids - existing

      scope.where(user_id: to_remove).delete_all

      to_add.each do |uid|
        next if uid == author_id

        MentionPing.create!(account: account, user_id: uid, source: @record)
        u = User.find_by(id: uid)
        HeyBadgeBroadcaster.broadcast_for!(u, account) if u
      end

      to_remove.each do |uid|
        u = User.find_by(id: uid)
        HeyBadgeBroadcaster.broadcast_for!(u, account) if u
      end
    end
  end
end
