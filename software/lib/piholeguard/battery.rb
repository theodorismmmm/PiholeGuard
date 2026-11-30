module PiHoleGuard
  class Battery
    CURVE = [
      [3.27, 0], [3.61, 5], [3.69, 10], [3.71, 15], [3.73, 20], [3.75, 25], [3.77, 30],
      [3.79, 35], [3.80, 40], [3.82, 45], [3.84, 50], [3.85, 55], [3.87, 60], [3.91, 65],
      [3.95, 70], [3.98, 75], [4.02, 80], [4.08, 85], [4.11, 90], [4.15, 95], [4.20, 100]
    ].freeze
    INTERNAL_OHMS = 0.12

    Reading = Struct.new(:ok, :volts, :amps, :percent, :charging, :full, :usb, keyword_init: true)

    def self.percent_for(volts)
      return 0.0 if volts <= CURVE.first[0]

      CURVE.each_cons(2) do |(v0, p0), (v1, p1)|
        return p0 + (p1 - p0) * (volts - v0) / (v1 - v0) if volts <= v1
      end
      100.0
    end

    def initialize(gauge, usb_sense: nil)
      @gauge = gauge
      @usb_sense = usb_sense
      @smooth = nil
    end

    def read
      usb = @usb_sense&.call
      return Reading.new(ok: false, usb: usb) unless @gauge

      volts = @gauge.bus_volts
      amps = @gauge.amps
      interpret(volts, amps, usb)
    rescue SystemCallError, IOError
      Reading.new(ok: false, usb: usb)
    end

    def interpret(volts, amps, usb)
      raw = self.class.percent_for(volts + amps * INTERNAL_OHMS)
      @smooth = @smooth ? @smooth * 0.85 + raw * 0.15 : raw
      charging = amps < -0.03 || (usb == true && amps < -0.005)
      full = usb == true && !charging && volts > 4.12
      Reading.new(ok: true, volts: volts, amps: amps, percent: @smooth,
                  charging: charging, full: full, usb: usb.nil? ? charging : usb)
    end
  end
end
