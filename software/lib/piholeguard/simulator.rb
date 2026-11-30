require "fileutils"

module PiHoleGuard
  class Simulator
    ON = [235, 245, 255].freeze
    OFF = [0, 0, 0].freeze

    def initialize(out_dir)
      @out = out_dir
      @shots = []
      @time = 1_764_480_000.0
    end

    def run
      FileUtils.mkdir_p(@out)
      setup
      screens
      contact_sheet
      @shots.size
    end

    private

    def setup
      @http = SamplePiHole.new
      pihole = PiHole.new(url: "http://sample", password: "sample", http: @http)
      pihole.login
      config = Config.new(Config::DEFAULTS.dup)
      @app = App.new(config, pihole, clock: -> { @time }, power: ->(_action) {})
      @app.live = false
      @app.skip_splash
      @app.summary = pihole.summary
      @app.history = pihole.history
      @app.top_blocked = pihole.top_blocked(5)
      @app.top_clients = pihole.top_clients(5)
      @app.system = { temp: 46.2, load: 0.21, uptime: "3d 4h 12m", mem: 38.0, ip: "192.168.1.53",
                      ssid: "HomeWiFi", wifi_quality: 58, wifi_level: 3, host: "pihole" }
      @app.battery = Battery.new(nil).interpret(3.96, 0.42, false)
    end

    def screens
      @app.show_splash
      snap("00_splash")
      @app.skip_splash
      snap("01_main_menu")
      press(:ok)
      snap("02_dashboard")
      press(:back, :down, :ok)
      snap("03_usage_graph")
      press(:right)
      snap("04_top_blocked")
      press(:right)
      snap("05_top_clients")
      press(:back, :down, :ok, :down, :down, :down)
      snap("06_blocking_menu")
      press(:back, :down, :ok)
      snap("07_settings")
      press(:back, :down, :ok)
      snap("08_system_network")
      press(:right)
      snap("09_system_health")
      @app.battery = Battery.new(nil).interpret(4.05, -0.85, true)
      press(:right)
      snap("10_system_battery")
      press(:ok)
      snap("11_confirm_shutdown")
      press(:back, :back, :up, :up, :up, :up)
      @http.blocking = false
      @http.timer = 287
      @app.summary = @app.pihole.summary
      press(:ok)
      snap("12_dashboard_paused")
    end

    def press(*keys)
      keys.each { |key| @app.press(key) }
    end

    def snap(name)
      @shots << [name, @app.render]
      Png.oled(File.join(@out, "#{name}.png"), @shots.last[1], scale: 4, on: ON, off: OFF)
    end

    def contact_sheet
      cols = 4
      scale = 3
      pad = 14
      label = 30
      cell_w = 128 * scale
      cell_h = 64 * scale
      rows = (@shots.size + cols - 1) / cols
      sheet = RgbImage.new(pad + cols * (cell_w + pad), pad + rows * (cell_h + label + pad), [24, 26, 30])
      @shots.each_with_index do |(name, canvas), k|
        x = pad + (k % cols) * (cell_w + pad)
        y = pad + (k / cols) * (cell_h + label + pad)
        sheet.paste(canvas, x, y, scale: scale, on: ON, off: OFF)
        sheet.outline(x - 1, y - 1, x + cell_w, y + cell_h, [70, 74, 82])
        sheet.text(x, y + cell_h + 6, name.tr("_", " "), [190, 196, 206])
      end
      sheet.save(File.join(@out, "contact_sheet.png"))
    end
  end
end
