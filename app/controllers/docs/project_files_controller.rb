# frozen_string_literal: true

module Docs
  class ProjectFilesController < BaseController
    before_action :set_project_file, only: [:update, :destroy]

    def create
      @project_file = @project.project_files.build(project_file_params)
      @project_file.account = current_account
      @project_file.uploader = current_user
      @project_file.position = @project.project_files.where(folder_id: @project_file.folder_id).maximum(:position).to_i + 1
      authorize @project_file

      if @project_file.save
        respond_to do |format|
          format.html do
            redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, file_id: @project_file.id),
              notice: "File uploaded."
          end
          format.json { render json: { id: @project_file.id, redirect_url: project_docs_workspace_path(account_slug: current_account.slug, project_id: @project, file_id: @project_file.id) } }
        end
      else
        respond_to do |format|
          format.html do
            redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project),
              alert: @project_file.errors.full_messages.to_sentence
          end
          format.json { render json: { errors: @project_file.errors }, status: :unprocessable_entity }
        end
      end
    end

    def update
      authorize @project_file
      if @project_file.update(project_file_params)
        head :no_content
      else
        render json: { errors: @project_file.errors }, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @project_file
      @project_file.destroy!
      redirect_to project_docs_workspace_path(account_slug: current_account.slug, project_id: @project), notice: "File removed."
    end

    private

    def set_project_file
      @project_file = @project.project_files.find(params[:id])
    end

    def project_file_params
      params.require(:project_file).permit(:folder_id, :position, :file)
    end
  end
end
