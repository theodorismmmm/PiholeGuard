module PiHoleGuard
  module Icons
    module_function

    def battery(c, x, y, percent, charging, color: 1)
      c.rect(x, y, x + 15, y + 6, color)
      c.fill_rect(x + 16, y + 2, x + 17, y + 4, color)
      if percent
        width = (12 * percent.clamp(0, 100) / 100.0).round
        c.fill_rect(x + 2, y + 2, x + 1 + width, y + 4, color) if width.positive?
      end
      bolt(c, x - 6, y - 1, color) if charging
    end

    BOLT = ["..##", ".##.", "##..", "####", "..##", ".##.", "##.."].freeze

    def bolt(c, x, y, color = 1)
      BOLT.each_with_index do |row, dy|
        row.each_char.with_index { |dot, dx| c.set(x + dx, y + dy, color) if dot == "#" }
      end
    end

    def wifi(c, x, y, level, color: 1)
      if level.nil?
        c.line(x, y + 1, x + 6, y + 7, color)
        c.line(x, y + 7, x + 6, y + 1, color)
        return
      end
      4.times do |i|
        if i < level
          c.fill_rect(x + i * 2, y + 6 - i * 2, x + i * 2 + 1, y + 7, color)
        else
          c.set(x + i * 2, y + 7, color)
        end
      end
    end

    def shield(c, x, y, on: true, color: 1)
      points = [[x + 5, y], [x + 10, y + 2], [x + 10, y + 6], [x + 5, y + 11], [x, y + 6], [x, y + 2]]
      c.polygon(points, fill: on ? color : nil, outline: color)
      if on
        c.polyline([[x + 2, y + 5], [x + 4, y + 7], [x + 8, y + 3]], 1 - color)
      else
        c.line(x + 2, y + 3, x + 8, y + 8, color)
      end
    end

    def dashboard(c, x, y, color: 1)
      (0..180).step(15) do |deg|
        rad = deg * Math::PI / 180
        c.set(x + 5.5 - 5.5 * Math.cos(rad), y + 7 - 5.5 * Math.sin(rad), color)
      end
      c.line(x + 6, y + 7, x + 9, y + 3, color)
    end

    def chart(c, x, y, color: 1)
      [4, 8, 6, 11].each_with_index { |h, i| c.fill_rect(x + i * 3, y + 11 - h, x + i * 3 + 1, y + 11, color) }
    end

    def gear(c, x, y, color: 1)
      c.ellipse(x + 2, y + 2, x + 9, y + 9, outline: color)
      c.fill_rect(x + 4, y + 4, x + 7, y + 7, color)
      (0...360).step(45) do |deg|
        rad = deg * Math::PI / 180
        c.set(x + 5.5 + 5 * Math.cos(rad), y + 5.5 + 5 * Math.sin(rad), color)
      end
    end

    def chip(c, x, y, color: 1)
      c.rect(x + 2, y + 2, x + 9, y + 9, color)
      c.fill_rect(x + 4, y + 4, x + 7, y + 7, color)
      [3, 6, 8].each do |i|
        c.set(x + i, y, color)
        c.set(x + i, y + 11, color)
        c.set(x, y + i, color)
        c.set(x + 11, y + i, color)
      end
    end

    def for_menu(name)
      {
        "Dashboard" => :dashboard, "Usage" => :chart, "Blocking" => :shield,
        "Settings" => :gear, "System" => :chip
      }[name]
    end
  end
end
