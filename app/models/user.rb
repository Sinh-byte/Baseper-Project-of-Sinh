# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :trackable

  attr_accessor :account_name

  has_many :memberships, dependent: :destroy
  has_many :accounts, through: :memberships
  has_many :project_memberships, dependent: :destroy
  has_many :projects, through: :project_memberships
  has_many :created_projects, class_name: "Project", foreign_key: :created_by_id, inverse_of: :created_by, dependent: :restrict_with_error
  has_many :assigned_todos, class_name: "Todo", foreign_key: :assignee_id, inverse_of: :assignee, dependent: :nullify
  has_many :authored_messages, class_name: "Message", foreign_key: :author_id, inverse_of: :author, dependent: :restrict_with_error
  has_many :comments, foreign_key: :author_id, inverse_of: :author, dependent: :restrict_with_error
  has_many :chat_messages, dependent: :nullify
  has_many :reactions, dependent: :destroy
  has_many :authored_docs, class_name: "Doc", foreign_key: :author_id, inverse_of: :author, dependent: :restrict_with_error
  has_many :uploaded_project_files, class_name: "ProjectFile", foreign_key: :uploader_id, inverse_of: :uploader, dependent: :restrict_with_error
  has_many :created_events, class_name: "Event", foreign_key: :creator_id, inverse_of: :creator, dependent: :restrict_with_error
  has_many :check_in_responses, dependent: :destroy
  has_many :mention_pings, dependent: :destroy
  has_many :conversation_memberships, dependent: :destroy
  has_many :conversations, through: :conversation_memberships

  has_one_attached :avatar

  validates :name, presence: true
  validate :account_name_presence_on_sign_up, on: :create

  private

  def account_name_presence_on_sign_up
    errors.add(:account_name, :blank) if account_name.blank?
  end
end
