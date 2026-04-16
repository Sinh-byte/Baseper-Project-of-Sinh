# frozen_string_literal: true

module MessageShowContext
  extend ActiveSupport::Concern

  private

  def assign_message_show_variables
    @comments = @message.comments.includes(:author).chronological
    @comment ||= Comment.new(commentable: @message)
    @message_reaction_counts = Reaction.counts_for(@message)
    @user_message_reactions = current_user.reactions.where(reactable: @message).pluck(:emoji)
    @comment_reaction_data = @comments.each_with_object({}) do |c, h|
      h[c.id] = {
        counts: Reaction.counts_for(c),
        mine: current_user.reactions.where(reactable: c).pluck(:emoji)
      }
    end
  end
end
