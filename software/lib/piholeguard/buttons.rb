module PiHoleGuard
  class Buttons
    PINS = { up: 5, down: 6, back: 13, right: 19, ok: 17 }.freeze
    REPEAT = %i[up down].freeze
    HOLD = 0.45
    RATE = 0.15

    def initialize(lines)
      @lines = lines
      @down_since = {}
      @last_repeat = {}
      @stable = {}
    end

    def self.open(chip)
      new(GPIO::Lines.new(chip, PINS.values, GPIO::INPUT | GPIO::ACTIVE_LOW | GPIO::PULL_UP))
    end

    def poll(now = Time.now.to_f)
      states = @lines.values
      PINS.each_with_object([]) do |(name, pin), presses|
        pressed = states[pin]
        was = @stable[name]
        @stable[name] = pressed
        if pressed && !was
          @down_since[name] = now
          @last_repeat[name] = now
          presses << name
        elsif pressed && REPEAT.include?(name) && now - @down_since[name] > HOLD && now - @last_repeat[name] > RATE
          @last_repeat[name] = now
          presses << name
        end
      end
    end
  end
end
