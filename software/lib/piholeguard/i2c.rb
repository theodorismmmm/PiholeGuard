module PiHoleGuard
  class I2C
    I2C_SLAVE = 0x0703

    def initialize(bus: 1)
      @file = File.open("/dev/i2c-#{bus}", File::RDWR)
      @lock = Mutex.new
    end

    def write(address, bytes)
      @lock.synchronize do
        select(address)
        @file.syswrite(bytes.pack("C*"))
      end
    end

    def read_register(address, register, count)
      @lock.synchronize do
        select(address)
        @file.syswrite([register].pack("C"))
        @file.sysread(count).unpack("C*")
      end
    end

    def close
      @file.close
    end

    private

    def select(address)
      @file.ioctl(I2C_SLAVE, address)
    end
  end
end
