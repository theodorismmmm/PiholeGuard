module PiHoleGuard
  class INA219
    ADDRESS = 0x40
    CONFIG = 0x00
    SHUNT = 0x01
    BUS = 0x02
    SETUP = 0x0FFF

    def initialize(i2c, address: ADDRESS, shunt_ohms: 0.020)
      @i2c = i2c
      @address = address
      @shunt_ohms = shunt_ohms
      @i2c.write(@address, [CONFIG, SETUP >> 8, SETUP & 0xFF])
    end

    def bus_volts
      self.class.bus_volts(register(BUS))
    end

    def amps
      self.class.amps(register(SHUNT), @shunt_ohms)
    end

    def self.bus_volts(raw)
      (raw >> 3) * 0.004
    end

    def self.shunt_volts(raw)
      raw -= 0x10000 if raw > 0x7FFF
      raw * 0.00001
    end

    def self.amps(raw, shunt_ohms)
      shunt_volts(raw) / shunt_ohms
    end

    private

    def register(reg)
      hi, lo = @i2c.read_register(@address, reg, 2)
      (hi << 8) | lo
    end
  end
end
