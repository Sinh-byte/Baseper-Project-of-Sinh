# frozen_string_literal: true

# Evaluates whether a check-in is due at +now+ and creates a round + responses + emails once per period.
class CheckInDispatchService
  def initialize(check_in, now = Time.current)
    @check_in = check_in
    @now = now
  end

  def call
    return unless @check_in.active?
    return unless due_now?

    period_key = build_period_key
    round = CheckInRound.find_or_initialize_by(check_in_id: @check_in.id, period_key: period_key)
    return unless round.new_record?

    round.due_at = @now
    round.account = @check_in.account
    round.save!

    member_user_ids = @check_in.project.project_memberships.where(role: :member).distinct.pluck(:user_id)
    member_user_ids.each do |uid|
      CheckInResponse.create!(
        account: @check_in.account,
        check_in_round: round,
        user_id: uid
      )
    end

    round.check_in_responses.includes(:user).find_each do |response|
      CheckInMailer.prompt(response).deliver_later
    end
  end

  private

  def due_now?
    sch = @check_in.schedule_hash
    time_str = sch["time"].presence || "09:00"
    hour, min = time_str.split(":").map(&:to_i)
    return false unless @now.hour == hour && @now.min == min

    case sch["frequency"].to_s
    when "daily"
      true
    when "weekly"
      dow = sch["day_of_week"].to_i
      @now.wday == dow
    else
      false
    end
  end

  def build_period_key
    sch = @check_in.schedule_hash
    case sch["frequency"].to_s
    when "weekly"
      week_start = @now.beginning_of_week(:monday).to_date.iso8601
      "#{@check_in.id}-w-#{week_start}"
    else
      "#{@check_in.id}-d-#{@now.to_date.iso8601}"
    end
  end
end
