# frozen_string_literal: true

class CheckInDispatcherJob
  include Sidekiq::Job

  def perform
    Account.find_each do |account|
      ActsAsTenant.with_tenant(account) do
        CheckIn.active.includes(:project).find_each do |check_in|
          CheckInDispatchService.new(check_in).call
        end
      end
    end
  end
end
