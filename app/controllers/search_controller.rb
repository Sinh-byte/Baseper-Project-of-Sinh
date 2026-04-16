# frozen_string_literal: true

class SearchController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  after_action :verify_authorized

  def index
    authorize current_account, :show?
    load_results

    if turbo_frame_request?
      render partial: "search/frame", layout: false
    else
      render :index
    end
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def load_results
    @query = params[:q].to_s.strip
    if @query.length < 2
      @todos = Todo.none
      @messages = Message.none
      @docs = Doc.none
      return
    end

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@query)}%"

    @todos = policy_scope(Todo)
      .joins(todo_list: :project)
      .where("todos.title ILIKE ?", pattern)
      .includes(todo_list: :project)
      .order(:title)
      .limit(15)

    @messages = policy_scope(Message)
      .where("messages.title ILIKE ?", pattern)
      .includes(:project, :author)
      .order(updated_at: :desc)
      .limit(15)

    @docs = policy_scope(Doc)
      .where("docs.title ILIKE ?", pattern)
      .includes(:project, :author)
      .order(updated_at: :desc)
      .limit(15)
  end
end
