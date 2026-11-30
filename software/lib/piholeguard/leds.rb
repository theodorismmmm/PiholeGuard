module PiHoleGuard
  class Leds
    GREEN = 27
    RED = 26
    PATTERNS = {
      on: [1.0, 0.0],
      off: [0.0, 1.0],
      pulse: [0.2, 0.8],
      blip: [0.1, 1.9]
    }.freeze

    attr_reader :modes

    def initialize(lines)
      @lines = lines
      @modes = { GREEN => :off, RED => :off }
    end

    def self.open(chip)
      new(GPIO::Lines.new(chip, [GREEN, RED], GPIO::OUTPUT))
    end

    def green=(mode)
      @modes[GREEN] = mode
    end

    def red=(mode)
      @modes[RED] = mode
    end

    def update(now = Time.now.to_f)
      @lines.write(@modes.transform_values { |mode| lit?(mode, now) })
    end

    def off
      @lines.write(GREEN => false, RED => false)
    end

    private

    def lit?(mode, now)
      on_time, off_time = PATTERNS.fetch(mode)
      (now % (on_time + off_time)) < on_time
    end
  end
end
