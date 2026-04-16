# frozen_string_literal: true

module Docs
  class TreeController < BaseController
    def sync
      authorize @project, :show?

      container_id = params[:container_id].presence
      items = sync_params[:items] || []

      ActiveRecord::Base.transaction do
        items.each_with_index do |item, index|
          kind = item[:kind].to_s
          id = item[:id].to_i
          case kind
          when "folder"
            folder = @project.folders.find(id)
            authorize folder, :update?
            folder.update!(parent_id: container_id, position: index)
          when "doc"
            doc = @project.docs.find(id)
            authorize doc, :update?
            doc.update!(folder_id: container_id, position: index)
          when "file"
            pf = @project.project_files.find(id)
            authorize pf, :update?
            pf.update!(folder_id: container_id, position: index)
          else
            raise ArgumentError, "unknown kind: #{kind}"
          end
        end
      end

      render turbo_stream: turbo_stream.replace(
        "docs_tree",
        partial: "docs/tree",
        locals: { project: @project }
      )
    rescue ArgumentError, ActiveRecord::RecordInvalid => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    def sync_params
      params.permit(:container_id, items: [:kind, :id])
    end
  end
end
