# frozen_string_literal: true

module Docs
  class FoldersController < BaseController
    before_action :set_folder, only: [:update, :destroy]

    def create
      @folder = @project.folders.build(folder_params)
      @folder.account = current_account
      @folder.position = @project.folders.where(parent_id: @folder.parent_id).maximum(:position).to_i + 1
      authorize @folder

      if @folder.save
        respond_to do |format|
          format.html { redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), notice: "Folder created." }
          format.turbo_stream do
            render turbo_stream: turbo_stream.replace(
              "docs_tree",
              partial: "docs/tree",
              locals: { project: @project }
            )
          end
        end
      else
        respond_to do |format|
          format.html { redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), alert: @folder.errors.full_messages.to_sentence }
          format.turbo_stream { head :unprocessable_entity }
        end
      end
    end

    def update
      authorize @folder
      if @folder.update(folder_params)
        respond_to do |format|
          format.html { redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), notice: "Folder updated." }
          format.json { head :no_content }
        end
      else
        respond_to do |format|
          format.html { redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), alert: @folder.errors.full_messages.to_sentence }
          format.json { render json: { errors: @folder.errors }, status: :unprocessable_entity }
        end
      end
    end

    def destroy
      authorize @folder
      @folder.destroy!
      redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), notice: "Folder deleted."
    end

    private

    def set_folder
      @folder = @project.folders.find(params[:id])
    end

    def folder_params
      params.require(:folder).permit(:name, :parent_id, :position)
    end
  end
end
