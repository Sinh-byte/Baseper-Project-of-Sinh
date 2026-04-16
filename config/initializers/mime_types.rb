# frozen_string_literal: true

# Map .ics requests to format :ics (calendar subscribe).
begin
  Mime::Type.register "text/calendar", :ics, [], %w[ics ical]
rescue Mime::Type::InvalidMimeType, ArgumentError
  # already registered
end
