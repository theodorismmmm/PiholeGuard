module PiHoleGuard
  module Screens
    class Usage
      TITLES = ["Queries 24h", "Top blocked", "Top clients"].freeze

      def title
        TITLES.first
      end

      def pages
        3
      end

      def draw(c, app, page)
        Header.draw(c, TITLES[page], app)
        Header.page_dots(c, 58, 60, pages, page)
        page.zero? ? graph(c, app.history) : top_list(c, page == 1 ? app.top_blocked : app.top_clients)
      end

      def ok(_app); end

      private

      def graph(c, history)
        slots = history.last(120)
        return c.text(4, 28, "no data yet") if slots.empty?

        bars = slots.each_slice(2).map { |pair| [pair.sum(&:first), pair.sum(&:last)] }.last(62)
        peak = [1, bars.map(&:first).max].max
        bars.each_with_index do |(total, blocked), k|
          x = 2 + k * 2
          total_h = 44 * total / peak
          blocked_h = 44 * blocked / peak
          c.line(x, 57 - total_h, x, 57) if total_h.positive?
          c.line(x + 1, 57 - blocked_h, x + 1, 57) if blocked_h.positive?
        end
        c.line(0, 58, 127, 58)
        label = "peak #{Format.human(peak)}/20min"
        c.fill_rect(0, 12, Font::SMALL.text_width(label) + 3, 20, 0)
        c.text(2, 13, label, font: Font::SMALL)
      end

      def top_list(c, rows)
        return c.text(4, 28, "no data") if rows.empty?

        peak = [1, rows.map(&:last).max].max
        rows.first(4).each_with_index do |(name, count), k|
          y = 12 + k * 12
          amount = Format.human(count)
          room = 124 - Font::SMALL.text_width(amount) - 6
          c.text(2, y, Format.fit(name, Font::SMALL, room), font: Font::SMALL)
          c.text_right(127, y, amount, font: Font::SMALL)
          c.line(2, y + 9, 2 + 123 * count / peak, y + 9)
        end
      end
    end
  end
end
