module PiHoleGuard
  module Screens
    class System
      def title
        "Network"
      end

      def pages
        3
      end

      def draw(c, app, page)
        case page
        when 0 then network(c, app)
        when 1 then health(c, app)
        else battery(c, app)
        end
        Header.page_dots(c, 112, 57, pages, page)
      end

      def ok(app)
        app.power_action(:reboot) if app.subpage == 1
        app.power_action(:poweroff) if app.subpage == 2
      end

      private

      def network(c, app)
        info = app.system
        Header.draw(c, "Network", app)
        c.text(2, 13, "IP  #{info[:ip] || '--'}")
        c.text(2, 26, "WiFi #{info[:ssid].to_s[0, 15]}")
        c.text(2, 39, "Signal #{info[:wifi_quality] || '--'}/70  #{info[:host].to_s[0, 9]}", font: Font::SMALL)
        status = "API v#{app.pihole.version || '?'}  #{app.error || 'connected'}"
        c.text(2, 50, status[0, 21], font: Font::SMALL)
      end

      def health(c, app)
        info = app.system
        Header.draw(c, "Health", app)
        c.text(2, 13, info[:temp] ? format("CPU %.1f°C", info[:temp]) : "CPU --")
        c.text(76, 14, format("Load %.2f", info[:load]), font: Font::SMALL) if info[:load]
        c.text(2, 26, info[:mem] ? format("RAM %d%%", info[:mem].round) : "RAM --")
        c.text(2, 39, "Up #{info[:uptime] || '--'}")
        c.text(2, 53, "OK = reboot", font: Font::SMALL)
      end

      def battery(c, app)
        b = app.battery
        Header.draw(c, "Battery", app)
        if b.ok
          c.rect(4, 15, 54, 39)
          c.rect(5, 16, 53, 38)
          c.fill_rect(55, 22, 58, 32)
          width = (45 * b.percent / 100).to_i
          c.fill_rect(7, 18, 7 + width, 36) if width.positive?
          c.text(64, 14, format("%d%%", b.percent.round), font: Font::LARGE)
          c.text(2, 42, format("%.2f V  %+d mA", b.volts, (b.amps * 1000).round))
          c.text(2, 54, battery_state(b), font: Font::SMALL)
        else
          c.text(2, 24, "INA219 not found")
        end
        c.text(64, 54, "OK = off", font: Font::SMALL)
      end

      def battery_state(b)
        return "Full" if b.full
        return "Charging" if b.charging

        b.usb ? "USB power" : "On battery"
      end
    end
  end
end
