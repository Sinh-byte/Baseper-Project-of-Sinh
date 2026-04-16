# frozen_string_literal: true

class CheckInsController < ApplicationController
  include AccountResolver

  before_action :authenticate_user!
  before_action :require_account!
  before_action :set_project
  before_action :set_check_in, only: [:show, :edit, :update, :destroy]

  after_action :verify_authorized

  def index
    authorize @project, :show?
    @check_ins = policy_scope(CheckIn).where(project_id: @project.id).order(created_at: :desc)
  end

  def show
    authorize @check_in
    @rounds = @check_in.check_in_rounds.order(due_at: :desc)
  end

  def new
    @check_in = @project.check_ins.build
    @check_in.account = current_account
    authorize @check_in
  end

  def create
    @check_in = @project.check_ins.build(check_in_params)
    @check_in.account = current_account
    authorize @check_in

    if @check_in.save
      redirect_to project_check_ins_path(account_slug: current_account.slug, project_id: @project), notice: "Check-in created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @check_in
  end

  def update
    authorize @check_in
    if @check_in.update(check_in_params)
      redirect_to project_check_ins_path(account_slug: current_account.slug, project_id: @project), notice: "Check-in updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @check_in
    @check_in.destroy!
    redirect_to project_check_ins_path(account_slug: current_account.slug, project_id: @project), notice: "Check-in removed."
  end

  private

  def require_account!
    raise ActiveRecord::RecordNotFound unless current_account
  end

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_check_in
    @check_in = policy_scope(CheckIn).find_by!(id: params[:id], project_id: @project.id)
  end

  def check_in_params
    params.require(:check_in).permit(:question, :active, schedule: [:frequency, :time, :day_of_week])
  end
end
