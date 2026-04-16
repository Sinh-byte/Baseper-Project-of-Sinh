# frozen_string_literal: true

class ReactionsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  after_action :verify_authorized

  def toggle
    authorize @project, :show?

    reactable = find_reactable!
    raise ActiveRecord::RecordNotFound unless reactable_in_project?(reactable)

    emoji = params.require(:emoji).to_s.strip
    raise ActionController::ParameterMissing, :emoji if emoji.blank?
    raise ActiveRecord::RecordNotFound unless Reaction::EMOJI_OPTIONS.include?(emoji)

    existing = Reaction.find_by(reactable: reactable, user: current_user, emoji: emoji)
    if existing
      existing.destroy!
    else
      Reaction.create!(reactable: reactable, user: current_user, emoji: emoji, account: current_account)
    end

    @reactable = reactable.reload
    respond_to do |format|
      format.turbo_stream
      format.html { head :ok }
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def find_reactable!
    type = params.require(:reactable_type).to_s
    id = params.require(:reactable_id).to_i

    case type
    when "Message"
      policy_scope(Message).find(id)
    when "Comment"
      policy_scope(Comment).find(id)
    else
      raise ActiveRecord::RecordNotFound
    end
  end

  def reactable_in_project?(reactable)
    case reactable
    when Message
      reactable.project_id == @project.id
    when Comment
      reactable.commentable_type == "Message" &&
        Message.exists?(id: reactable.commentable_id, project_id: @project.id)
    else
      false
    end
  end
end
