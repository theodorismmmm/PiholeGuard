module PiHoleGuard
  class SH1106
    ADDRESS = 0x3C
    COLUMN_OFFSET = 2
    CHUNK = 32

    def initialize(i2c, address: ADDRESS, rotate: 2, contrast: 200)
      @i2c = i2c
      @address = address
      @rotate = rotate
      @last = nil
      setup(contrast)
    end

    def show(canvas)
      frame = canvas.dup
      frame.rotate180 if @rotate == 2
      return if frame == @last

      frame.to_pages.each_with_index do |columns, page|
        command(0xB0 + page, COLUMN_OFFSET & 0x0F, 0x10 | (COLUMN_OFFSET >> 4))
        columns.each_slice(CHUNK) { |slice| @i2c.write(@address, [0x40] + slice) }
      end
      @last = frame
    end

    def contrast=(level)
      command(0x81, level.clamp(0, 255))
    end

    def on
      command(0xAF)
    end

    def off
      command(0xAE)
    end

    private

    def setup(contrast)
      command(0xAE, 0xD5, 0x80, 0xA8, 0x3F, 0xD3, 0x00, 0x40, 0xAD, 0x8B,
              0xA1, 0xC8, 0xDA, 0x12, 0x81, contrast, 0xD9, 0x22, 0xDB, 0x35,
              0x32, 0xA4, 0xA6)
      show(Canvas.new)
      on
    end

    def command(*bytes)
      @i2c.write(@address, [0x00] + bytes)
    end
  end
end
