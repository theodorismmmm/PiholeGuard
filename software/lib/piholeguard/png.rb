require "zlib"

module PiHoleGuard
  module Png
    module_function

    def write(path, width, height, rgb_rows)
      raw = rgb_rows.map { |row| "\x00".b + row.pack("C*") }.join
      File.binwrite(path, [
        "\x89PNG\r\n\x1a\n".b,
        chunk("IHDR", [width, height, 8, 2, 0, 0, 0].pack("NNCCCCC")),
        chunk("IDAT", Zlib::Deflate.deflate(raw, Zlib::BEST_COMPRESSION)),
        chunk("IEND", "")
      ].join)
    end

    def chunk(type, data)
      [data.bytesize].pack("N") + type.b + data.b + [Zlib.crc32(type + data)].pack("N")
    end

    def oled(path, canvas, scale: 4, on: [235, 245, 255], off: [0, 0, 0])
      rows = []
      canvas.height.times do |y|
        row = []
        canvas.width.times do |x|
          color = canvas.get(x, y) == 1 ? on : off
          scale.times { row.concat(color) }
        end
        scale.times { rows << row }
      end
      write(path, canvas.width * scale, canvas.height * scale, rows)
    end
  end

  class RgbImage
    attr_reader :width, :height

    def initialize(width, height, background = [0, 0, 0])
      @width = width
      @height = height
      @rows = Array.new(height) { background * width }
    end

    def set(x, y, color)
      return if x.negative? || y.negative? || x >= @width || y >= @height

      @rows[y][x * 3, 3] = color
    end

    def fill_rect(x0, y0, x1, y1, color)
      (y0..y1).each { |y| (x0..x1).each { |x| set(x, y, color) } }
    end

    def outline(x0, y0, x1, y1, color)
      (x0..x1).each do |x|
        set(x, y0, color)
        set(x, y1, color)
      end
      (y0..y1).each do |y|
        set(x0, y, color)
        set(x1, y, color)
      end
    end

    def paste(canvas, left, top, scale:, on:, off:)
      canvas.height.times do |y|
        canvas.width.times do |x|
          fill_rect(left + x * scale, top + y * scale, left + x * scale + scale - 1, top + y * scale + scale - 1,
                    canvas.get(x, y) == 1 ? on : off)
        end
      end
    end

    def text(x, y, string, color, font: Font::MEDIUM, scale: 2)
      string.each_char.with_index do |char, i|
        font.each_pixel(char) do |px, py|
          ox = x + (i * font.advance + px) * scale
          oy = y + py * scale
          fill_rect(ox, oy, ox + scale - 1, oy + scale - 1, color)
        end
      end
    end

    def save(path)
      Png.write(path, @width, @height, @rows)
    end
  end
end
