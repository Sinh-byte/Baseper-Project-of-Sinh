# frozen_string_literal: true

# Inherit from TenantRecord for models that belong to an Account.
# Generator hint: `rails g model Thing name:string --parent=TenantRecord`
class TenantRecord < ApplicationRecord
  self.abstract_class = true

  acts_as_tenant :account
end
