# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      return scope.all unless ActsAsTenant.current_tenant
      # Models without an :account association fall back to scope.all; those must enforce
      # tenant isolation in their own policy scopes (e.g. via project_id membership).
      return scope.all unless scope.model.reflect_on_association(:account)

      scope.where(account_id: ActsAsTenant.current_tenant.id)
    end

    private

    attr_reader :user, :scope
  end
end
