module PiHoleGuard
  module Screens
    class Dashboard
      def title
        "Dashboard"
      end

      def pages
        1
      end

      def draw(c, app, _page)
        Header.draw(c, title, app)
        s = app.summary
        unless s
          c.text(4, 28, app.error || "Connecting...")
          return
        end

        Icons.shield(c, 2, 14, on: s.blocking)
        big = s.blocked.to_i < 100_000 ? Format.grouped(s.blocked) : Format.human(s.blocked)
        c.text(16, 10, big, font: Font::LARGE)
        c.text(18 + Font::LARGE.text_width(big), 19, "blocked", font: Font::SMALL)

        percent = s.percent.to_f
        c.rect(2, 30, 89, 36)
        c.fill_rect(2, 30, 2 + (87 * [percent, 100].min / 100).to_i, 36)
        c.text_right(127, 29, format("%.1f%%", percent))

        c.text(2, 42, "Queries #{Format.human(s.total)}", font: Font::SMALL)
        c.text_right(127, 42, "Clients #{s.clients}", font: Font::SMALL)
        c.text(2, 53, status_line(s), font: Font::SMALL)
        c.text_right(127, 53, "Lists #{Format.human(s.gravity)}", font: Font::SMALL)
      end

      def ok(app)
        app.open("Blocking")
      end

      private

      def status_line(s)
        return "Blocking ON" if s.blocking
        return "PAUSED #{Format.clock(s.timer)}" if s.timer

        "Blocking OFF"
      end
    end
  end
end
