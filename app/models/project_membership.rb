# frozen_string_literal: true

class ProjectMembership < ApplicationRecord
  belongs_to :project
  belongs_to :user

  enum :role, { member: 0, client: 1 }, prefix: true

  scope :role_members, -> { where(role: :member) }
end
