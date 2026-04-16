# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [:create]

  def create
    build_resource(sign_up_params)
    resource.account_name = sign_up_params[:account_name]

    ActiveRecord::Base.transaction do
      resource.save!
      account = Account.create!(
        name: resource.account_name.to_s.strip,
        slug: Account.generate_unique_slug(resource.account_name)
      )
      Membership.create!(user: resource, account: account, role: :owner)
    end

    yield resource if block_given?

    if resource.active_for_authentication?
      set_flash_message! :notice, :signed_up
      sign_up(resource_name, resource)
      respond_with resource, location: after_sign_up_path_for(resource)
    else
      set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
      expire_data_after_sign_in!
      respond_with resource, location: after_inactive_sign_up_path_for(resource)
    end
  rescue ActiveRecord::RecordInvalid => e
    resource.errors.add(:base, e.record.errors.full_messages.to_sentence) if e.record != resource
    clean_up_passwords resource
    set_minimum_password_length
    respond_with resource
  end

  protected

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :account_name])
  end

  def after_sign_up_path_for(resource)
    account = resource.accounts.first
    return tenant_path_root_path(account_slug: account.slug) if account

    super
  end
end
