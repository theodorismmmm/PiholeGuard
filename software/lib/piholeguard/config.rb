require "json"

module PiHoleGuard
  class Config
    DEFAULTS = {
      "pihole_url" => "http://127.0.0.1",
      "password" => "",
      "rotate" => 2,
      "brightness" => 200,
      "screen_timeout" => 60,
      "low_batt_shutdown_pct" => 5,
      "low_batt_shutdown_volts" => 3.45,
      "shunt_ohms" => 0.020,
      "poll_seconds" => 5,
      "gpiochip" => "auto"
    }.freeze

    TIMEOUTS = [15, 30, 60, 300, 0].freeze
    BRIGHTNESS = [10, 60, 130, 200, 255].freeze

    def self.path
      ENV["PIHOLEGUARD_CONFIG"] || "/etc/piholeguard.json"
    end

    def self.load(path = self.path)
      data = File.exist?(path) ? JSON.parse(File.read(path)) : {}
      new(DEFAULTS.merge(data), path)
    rescue JSON::ParserError => e
      warn "config: #{e.message}"
      new(DEFAULTS.dup, path)
    end

    def initialize(values, path = nil)
      @values = values
      @path = path
    end

    def [](key)
      @values[key.to_s]
    end

    def []=(key, value)
      @values[key.to_s] = value
    end

    def save
      return unless @path

      File.write(@path, JSON.pretty_generate(@values))
    rescue SystemCallError
      nil
    end
  end
end
