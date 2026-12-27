require "big"

module TUI
  # Input validators for editable fields. Pure functions over strings — no
  # widget state, no I/O.
  module Validation
    # Accepted time formats — ISO 8601 variants with optional T-separator,
    # fractional seconds, and timezone offset, plus bare date.
    TIME_FORMATS = [
      "%Y-%m-%d %H:%M:%S",
      "%Y-%m-%dT%H:%M:%S",
      "%Y-%m-%d %H:%M:%S.%L",
      "%Y-%m-%dT%H:%M:%S.%L",
      "%Y-%m-%d %H:%M:%S%z",
      "%Y-%m-%dT%H:%M:%S%z",
      "%Y-%m-%d %H:%M:%S.%L%z",
      "%Y-%m-%dT%H:%M:%S.%L%z",
      "%Y-%m-%d",
    ]

    private TIME_SHAPE = /\A\d+-\d+-\d+(?:([ T])\d+:\d+:\d+(\.\d+)?(Z|[+-]\d{2}(?::?\d{2})?)?)?\z/

    # True if the input parses successfully under the accepted format of its
    # shape. Time.parse ignores trailing input, so just trying all formats
    # would accept anything that starts with a date.
    def self.valid_time?(s : String) : Bool
      s = s.strip
      return false unless m = TIME_SHAPE.match(s)
      format = "%Y-%m-%d"
      format += "#{m[1]}%H:%M:%S" if m[1]?
      format += ".%L" if m[2]?
      if zone = m[3]?
        format += "%z"
        s += "00" if zone.size == 3 # "+02"
      end
      return false unless TIME_FORMATS.includes?(format)
      Time.parse(s, format, Time::Location::UTC)
      true
    rescue
      false
    end

    # True if the input parses as a 64-bit signed integer.
    def self.valid_int?(s : String) : Bool
      Int64.new(s.strip)
      true
    rescue
      false
    end

    # True if the input parses as a 64-bit binary float.
    def self.valid_float?(s : String) : Bool
      Float64.new(s.strip)
      true
    rescue
      false
    end

    # True if the input parses as an arbitrary-precision decimal.
    def self.valid_decimal?(s : String) : Bool
      BigDecimal.new(s.strip)
      true
    rescue
      false
    end
  end
end
