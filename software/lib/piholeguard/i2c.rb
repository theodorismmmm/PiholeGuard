module PiHoleGuard
  class I2C
    I2C_SLAVE = 0x0703

    def initialize(bus: 1)
      @file = File.open("/dev/i2c-#{bus}", File::WRONLY)
    end

    def write(address, bytes)
      @file.ioctl(I2C_SLAVE, address)
      @file.syswrite(bytes.pack("C*"))
    end

    def close
      @file.close
    end
  end
end
