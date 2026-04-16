# frozen_string_literal: true

module ReactionsHelper
  def toggle_reaction_path_for(project, reactable, emoji)
    toggle_reaction_project_path(
      account_slug: current_account.slug,
      project_id: project,
      reactable_type: reactable.class.name,
      reactable_id: reactable.id,
      emoji: emoji
    )
  end
end
