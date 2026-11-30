module PiHoleGuard
  class GPIO
    GET_CHIPINFO = 0x8044B401
    GET_LINE = 0xC250B407
    GET_VALUES = 0xC010B40E
    SET_VALUES = 0xC010B40F

    ACTIVE_LOW = 1 << 1
    INPUT = 1 << 2
    OUTPUT = 1 << 3
    PULL_UP = 1 << 8
    BIAS_OFF = 1 << 10

    def self.find_chip
      Dir["/dev/gpiochip*"].sort.find do |path|
        File.open(path, File::RDWR) do |f|
          info = "\0" * 68
          f.ioctl(GET_CHIPINFO, info)
          label = info[32, 32].delete("\0")
          label.start_with?("pinctrl-bcm2") || label.start_with?("pinctrl-rp1")
        end
      rescue SystemCallError
        false
      end || "/dev/gpiochip0"
    end

    class Lines
      def self.request(offsets, flags, consumer)
        data = [*offsets, *Array.new(64 - offsets.size, 0)].pack("L64")
        data << consumer.ljust(32, "\0")[0, 32]
        data << [flags, 0].pack("QL") << ("\0" * 20) << ("\0" * 240)
        data << [offsets.size, 0].pack("LL") << ("\0" * 20) << [0].pack("l")
      end

      def initialize(chip, offsets, flags, consumer: "piholeguard")
        @offsets = offsets
        request = self.class.request(offsets, flags, consumer)
        File.open(chip, File::RDWR) { |f| f.ioctl(GET_LINE, request) }
        @io = IO.new(request[588, 4].unpack1("l"))
      end

      def values
        data = [0, mask].pack("QQ")
        @io.ioctl(GET_VALUES, data)
        bits = data.unpack1("Q")
        @offsets.each_with_index.to_h { |offset, i| [offset, bits[i] == 1] }
      end

      def write(states)
        bits = 0
        set_mask = 0
        states.each do |offset, value|
          i = @offsets.index(offset)
          set_mask |= 1 << i
          bits |= 1 << i if value
        end
        @io.ioctl(SET_VALUES, [bits, set_mask].pack("QQ"))
      end

      def close
        @io.close
      end

      private

      def mask
        (1 << @offsets.size) - 1
      end
    end
  end
end
