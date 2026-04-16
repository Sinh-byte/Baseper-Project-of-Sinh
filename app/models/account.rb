# frozen_string_literal: true

class Account < ApplicationRecord
  enum :plan, { free: 0, pro: 1, enterprise: 2 }, prefix: true

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :projects, dependent: :destroy
  has_many :conversations, dependent: :destroy

  validates :name, :slug, presence: true
  validates :slug, uniqueness: true, format: { with: /\A[a-z0-9][a-z0-9\-]*\z/ }

  def self.generate_unique_slug(base)
    base = base.to_s.parameterize
    base = "workspace" if base.blank?
    slug_candidate = base
    i = 0
    while exists?(slug: slug_candidate)
      i += 1
      slug_candidate = "#{base}-#{i}"
    end
    slug_candidate
  end
end
