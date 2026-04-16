# frozen_string_literal: true

# Minimal RFC 5545 iCalendar for project schedule (events only; todos omitted from export).
class ScheduleIcalFeed
  def initialize(project)
    @project = project
  end

  def to_ics
    lines = []
    lines << "BEGIN:VCALENDAR"
    lines << "VERSION:2.0"
    lines << "PRODID:-//Baseper//Schedule//EN"
    lines << "CALSCALE:GREGORIAN"
    lines << "X-WR-CALNAME:#{escape_text(@project.name)}"
    @project.events.find_each do |ev|
      lines.concat(vevent_lines(ev))
    end
    lines << "END:VCALENDAR"
    lines.join("\r\n")
  end

  private

  def vevent_lines(ev)
    uid = "event-#{ev.id}-#{@project.id}@baseper"
    stamp = Time.current.utc.strftime("%Y%m%dT%H%M%SZ")
    out = []
    out << "BEGIN:VEVENT"
    out << "UID:#{uid}"
    out << "DTSTAMP:#{stamp}"
    if ev.all_day?
      dtstart_d = ev.starts_at.utc.to_date
      dtend_exclusive = ev.ends_at.utc.to_date + 1.day
      out << "DTSTART;VALUE=DATE:#{dtstart_d.strftime('%Y%m%d')}"
      out << "DTEND;VALUE=DATE:#{dtend_exclusive.strftime('%Y%m%d')}"
    else
      out << "DTSTART:#{ev.starts_at.utc.strftime('%Y%m%dT%H%M%SZ')}"
      out << "DTEND:#{ev.ends_at.utc.strftime('%Y%m%dT%H%M%SZ')}"
    end
    out << "SUMMARY:#{escape_text(ev.title)}"
    out << "DESCRIPTION:#{escape_text(ev.description.to_s)}" if ev.description.present?
    out << "END:VEVENT"
    out
  end

  def escape_text(str)
    str.to_s.gsub("\\", "\\\\").gsub("\n", "\\n").gsub(",", "\\,").gsub(";", "\\;")
  end
end
