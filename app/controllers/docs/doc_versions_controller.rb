# frozen_string_literal: true

module Docs
  class DocVersionsController < BaseController
    before_action :set_document

    def index
      authorize @document, :show?
      @versions = @document.doc_versions.includes(:edited_by).order(created_at: :desc)
    end

    def show
      authorize @document, :show?
      @version = @document.doc_versions.find(params[:id])
      @previous = @document.doc_versions.where("created_at < ?", @version.created_at).order(created_at: :desc).first
      @diff_html = Diffy::Diff.new(
        @previous&.body_snapshot.to_s,
        @version.body_snapshot.to_s,
        allow_empty_diff: true
      ).to_s(:html)
    end

    def restore
      authorize @document, :update?
      @version = @document.doc_versions.find(params[:id])
      @document.restore_from_version!(@version, current_user)
      redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, doc_id: @document.id),
        notice: "Version restored."
    end

    private

    def set_document
      @document = policy_scope(Doc).find_by!(id: params[:document_id], project_id: @project.id)
    end
  end
end
