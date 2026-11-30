module PiHoleGuard
  module Screens
    module Overlays
      SPINNER = "|/-\\".freeze

      module_function

      def confirm(c, question, selected)
        c.round_rect(6, 12, 121, 60, fill: 0, outline: 1, radius: 4)
        c.text_center(64, 18, question)
        %w[Yes No].each_with_index do |label, k|
          x = 22 + k * 50
          chosen = k == selected
          c.round_rect(x - 2, 37, x + 34, 51, fill: 1, radius: 3) if chosen
          c.text_center(x + 16, 40, label, color: chosen ? 0 : 1)
        end
      end

      def toast(c, message)
        width = [124, Font::MEDIUM.text_width(message) + 10].min
        c.round_rect(64 - width / 2, 24, 64 + width / 2, 40, fill: 0, outline: 1, radius: 4)
        c.text_center(64, 27, message)
      end

      def busy(c, label, now)
        toast(c, "#{label} #{SPINNER[(now * 4).to_i % 4]}")
      end

      def splash(c)
        s = 3
        shield = [[8 + 5 * s, 9], [8 + 10 * s, 9 + 2 * s], [8 + 10 * s, 9 + 6 * s], [8 + 5 * s, 9 + 11 * s], [8, 9 + 6 * s], [8, 9 + 2 * s]]
        c.polygon(shield, fill: 1, outline: 1)
        tick = [[8 + 2 * s, 9 + 5 * s], [8 + 4 * s, 9 + 7 * s], [8 + 8 * s, 9 + 3 * s]]
        [-1, 0, 1].each { |d| c.polyline(tick.map { |x, y| [x, y + d] }, 0) }
        c.text(48, 4, "PiHole", font: Font::LARGE)
        c.text(48, 25, "Guard", font: Font::LARGE)
        c.text_center(64, 55, "by theodorismmmm", font: Font::SMALL)
      end
    end
  end
end
