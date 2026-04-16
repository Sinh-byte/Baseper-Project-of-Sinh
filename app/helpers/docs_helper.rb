# frozen_string_literal: true

module DocsHelper
  def docs_tree_items(project, container_id)
    folders = project.folders.where(parent_id: container_id).order(:position, :id)
    docs = project.docs.where(folder_id: container_id).order(:position, :id)
    files = project.project_files.where(folder_id: container_id).ordered

    items = []
    folders.each { |f| items << [:folder, f] }
    docs.each { |d| items << [:doc, d] }
    files.each { |pf| items << [:file, pf] }
    items.sort_by { |_k, r| [r.position, r.id] }
  end
end
