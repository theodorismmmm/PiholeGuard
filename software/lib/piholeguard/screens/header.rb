module PiHoleGuard
  module Screens
    module Header
      module_function

      def draw(c, title, app)
        c.fill_rect(0, 0, 127, 10, 1)
        c.text(2, 1, title, font: Font::BOLD, color: 0)
        battery = app.battery
        percent = battery.ok ? battery.percent : nil
        Icons.battery(c, 108, 2, percent, battery.charging || battery.full, color: 0)
        Icons.wifi(c, 94, 1, app.system[:wifi_level], color: 0)
        c.text(79, 2, "OFF", font: Font::SMALL, color: 0) if app.summary && !app.summary.blocking
      end

      def page_dots(c, x, y, count, current)
        count.times do |k|
          c.ellipse(x + k * 5, y, x + k * 5 + 2, y + 2, fill: k == current ? 1 : 0, outline: 1)
        end
      end
    end
  end
end
