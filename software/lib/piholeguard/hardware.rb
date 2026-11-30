module PiHoleGuard
  class Hardware
    TICK = 0.02
    FRAME = 0.25

    def initialize(config)
      @config = config
    end

    def run
      setup
      @running = true
      %w[TERM INT].each { |signal| trap(signal) { @running = false } }
      main_loop
    ensure
      @leds&.off
      @display&.off
    end

    private

    def setup
      chip = @config["gpiochip"] == "auto" ? GPIO.find_chip : @config["gpiochip"]
      @display = SH1106.new(I2C.new(bus: 1), rotate: @config["rotate"], contrast: @config["brightness"])
      @buttons = Buttons.open(chip)
      @leds = Leds.open(chip)
      @app = App.new(@config)
      @app.display = @display
    end

    def main_loop
      canvas = Canvas.new
      last_frame = 0
      while @running
        now = @app.now
        @buttons.poll(now).each do |key|
          @app.press(key)
          last_frame = 0
        end
        @app.housekeeping(@leds)
        @leds.update(now)
        if @app.screen_on && now - last_frame >= FRAME
          @display.show(@app.render(canvas))
          last_frame = now
        end
        sleep TICK
      end
    end
  end
end
