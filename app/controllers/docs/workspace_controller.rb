# frozen_string_literal: true

module Docs
  class WorkspaceController < BaseController
    def show
      authorize @project, :show?
      @selected_doc = params[:doc_id].present? ? policy_scope(Doc).includes(:author, :rich_text_body).find_by(id: params[:doc_id], project_id: @project.id) : nil
      @selected_file = params[:file_id].present? ? policy_scope(ProjectFile).includes(file_attachment: :blob).find_by(id: params[:file_id], project_id: @project.id) : nil
      authorize @selected_doc, :show? if @selected_doc
      authorize @selected_file, :show? if @selected_file
    end
  end
end
