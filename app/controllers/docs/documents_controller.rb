# frozen_string_literal: true

module Docs
  class DocumentsController < BaseController
    before_action :set_document, only: [:show, :update, :destroy]

    def show
      authorize @document
      redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, doc_id: @document.id),
        status: :see_other
    end

    def new
      @document = @project.docs.build
      @document.account = current_account
      @document.author = current_user
      authorize @document
    end

    def create
      @document = @project.docs.build(document_params)
      @document.account = current_account
      @document.author = current_user
      @document.position = @project.docs.where(folder_id: @document.folder_id).maximum(:position).to_i + 1
      authorize @document

      if @document.save
        @document.create_version_snapshot!(current_user)
        redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, doc_id: @document.id),
          notice: "Doc created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      authorize @document
      if @document.update(document_params)
        @document.create_version_snapshot!(current_user)
        respond_to do |format|
          format.json { head :no_content }
          format.html { redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, doc_id: @document.id), notice: "Saved." }
        end
      else
        respond_to do |format|
          format.json { render json: { errors: @document.errors }, status: :unprocessable_entity }
          format.html do
            redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, doc_id: @document.id),
              alert: @document.errors.full_messages.to_sentence
          end
        end
      end
    end

    def destroy
      authorize @document
      @document.destroy!
      redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), notice: "Doc deleted."
    end

    private

    def set_document
      @document = policy_scope(Doc).find_by!(id: params[:id], project_id: @project.id)
    end

    def document_params
      params.require(:doc).permit(:title, :folder_id, :position, :body, :client_visible)
    end
  end
end
