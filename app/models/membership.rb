# frozen_string_literal: true

class Membership < TenantRecord
  belongs_to :user
  belongs_to :account

  enum :role, { owner: 0, admin: 1, member: 2, client: 3 }, prefix: true
end
