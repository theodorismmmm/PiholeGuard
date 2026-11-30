module PiHoleGuard
  class Canvas
    attr_reader :width, :height

    def initialize(width = 128, height = 64)
      @width = width
      @height = height
      clear
    end

    def clear
      @pixels = Array.new(@width * @height, 0)
    end

    def get(x, y)
      return 0 if x.negative? || y.negative? || x >= @width || y >= @height

      @pixels[y * @width + x]
    end

    def set(x, y, color = 1)
      x = x.round
      y = y.round
      return if x.negative? || y.negative? || x >= @width || y >= @height

      @pixels[y * @width + x] = color
    end

    def line(x0, y0, x1, y1, color = 1)
      x0, y0, x1, y1 = [x0, y0, x1, y1].map(&:round)
      dx = (x1 - x0).abs
      dy = -(y1 - y0).abs
      sx = x0 < x1 ? 1 : -1
      sy = y0 < y1 ? 1 : -1
      err = dx + dy
      loop do
        set(x0, y0, color)
        break if x0 == x1 && y0 == y1

        e2 = 2 * err
        if e2 >= dy
          err += dy
          x0 += sx
        end
        if e2 <= dx
          err += dx
          y0 += sy
        end
      end
    end

    def polyline(points, color = 1)
      points.each_cons(2) { |(ax, ay), (bx, by)| line(ax, ay, bx, by, color) }
    end

    def rect(x0, y0, x1, y1, color = 1)
      line(x0, y0, x1, y0, color)
      line(x0, y1, x1, y1, color)
      line(x0, y0, x0, y1, color)
      line(x1, y0, x1, y1, color)
    end

    def fill_rect(x0, y0, x1, y1, color = 1)
      x0, x1 = [x0, x1].minmax
      y0, y1 = [y0, y1].minmax
      (y0..y1).each { |y| (x0..x1).each { |x| set(x, y, color) } }
    end

    def round_rect(x0, y0, x1, y1, fill: nil, outline: nil, radius: 2)
      corner = lambda do |x, y|
        dx = [x0 + radius - x, x - (x1 - radius), 0].max
        dy = [y0 + radius - y, y - (y1 - radius), 0].max
        dx * dx + dy * dy <= radius * radius + 1
      end
      (y0..y1).each do |y|
        (x0..x1).each do |x|
          next unless corner.call(x, y)

          edge = !corner.call(x - 1, y) || !corner.call(x + 1, y) || !corner.call(x, y - 1) || !corner.call(x, y + 1) ||
                 x == x0 || x == x1 || y == y0 || y == y1
          if outline && edge
            set(x, y, outline)
          elsif fill
            set(x, y, fill)
          end
        end
      end
    end

    def polygon(points, fill: nil, outline: nil)
      if fill
        ys = points.map(&:last)
        (ys.min.floor..ys.max.ceil).each do |y|
          cy = y + 0.5
          xs = []
          points.each_with_index do |(ax, ay), i|
            bx, by = points[(i + 1) % points.size]
            next if (ay <= cy) == (by <= cy)

            xs << ax + (cy - ay) * (bx - ax) / (by - ay)
          end
          xs.sort.each_slice(2) do |a, b|
            next unless b

            (a.round..(b - 0.01).round).each { |x| set(x, y, fill) }
          end
        end
      end
      polyline(points + [points.first], outline) if outline
    end

    def ellipse(x0, y0, x1, y1, fill: nil, outline: nil)
      cx = (x0 + x1) / 2.0
      cy = (y0 + y1) / 2.0
      rx = (x1 - x0) / 2.0 + 0.5
      ry = (y1 - y0) / 2.0 + 0.5
      inside = ->(x, y) { ((x - cx) / rx)**2 + ((y - cy) / ry)**2 <= 1.0 }
      (y0..y1).each do |y|
        (x0..x1).each do |x|
          next unless inside.call(x, y)

          edge = !inside.call(x - 1, y) || !inside.call(x + 1, y) || !inside.call(x, y - 1) || !inside.call(x, y + 1)
          if outline && edge
            set(x, y, outline)
          elsif fill
            set(x, y, fill)
          end
        end
      end
    end

    def text(x, y, string, font: Font::MEDIUM, color: 1)
      string.to_s.each_char.with_index do |char, i|
        ox = x + i * font.advance
        font.each_pixel(char) { |px, py| set(ox + px, y + py, color) }
      end
    end

    def text_right(right, y, string, font: Font::MEDIUM, color: 1)
      text(right - font.text_width(string) + 1, y, string, font: font, color: color)
    end

    def text_center(center, y, string, font: Font::MEDIUM, color: 1)
      text(center - font.text_width(string) / 2, y, string, font: font, color: color)
    end

    def rotate180
      @pixels.reverse!
      self
    end

    def to_pages
      (0...@height / 8).map do |page|
        (0...@width).map do |x|
          (0..7).sum { |bit| get(x, page * 8 + bit) << bit }
        end
      end
    end

    def ==(other)
      other.is_a?(Canvas) && other.pixel_data == pixel_data
    end

    def pixel_data
      @pixels
    end

    def dup
      copy = Canvas.new(@width, @height)
      copy.pixel_data.replace(@pixels)
      copy
    end
  end
end
