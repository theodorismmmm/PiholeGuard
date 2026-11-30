module PiHoleGuard
  class Hardware
    TICK = 0.02
    FRAME = 0.25
    USB_SENSE = 22

    def initialize(config)
      @config = config
    end

    def run
      setup
      @running = true
      %w[TERM INT].each { |signal| trap(signal) { @running = false } }
      Thread.new do
        loop do
          @app.poll
          sleep @config["poll_seconds"]
        end
      end
      main_loop
    ensure
      @leds&.off
      @display&.off
      @pihole&.logout
    end

    private

    def setup
      chip = @config["gpiochip"] == "auto" ? GPIO.find_chip : @config["gpiochip"]
      i2c = I2C.new(bus: 1)
      @display = SH1106.new(i2c, rotate: @config["rotate"], contrast: @config["brightness"])
      usb = GPIO::Lines.new(chip, [USB_SENSE], GPIO::INPUT | GPIO::BIAS_OFF)
      @battery = Battery.new(gauge(i2c), usb_sense: -> { usb.values[USB_SENSE] })
      @buttons = Buttons.open(chip)
      @leds = Leds.open(chip)
      @pihole = PiHole.new(url: @config["pihole_url"], password: @config["password"])
      @app = App.new(@config, @pihole)
      @app.display = @display
    end

    def gauge(i2c)
      INA219.new(i2c, shunt_ohms: @config["shunt_ohms"])
    rescue SystemCallError => e
      warn "INA219 not available: #{e.message}"
      nil
    end

    def main_loop
      canvas = Canvas.new
      last_frame = 0
      last_battery = 0
      while @running
        now = @app.now
        @buttons.poll(now).each do |key|
          @app.press(key)
          last_frame = 0
        end
        if now - last_battery >= FRAME
          @app.battery = @battery.read
          @app.housekeeping(@leds)
          last_battery = now
        end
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
