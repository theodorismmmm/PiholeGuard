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
      @app = App.new(Config.new(Config::DEFAULTS.dup), clock: -> { @time })
      screens
      contact_sheet
      @shots.size
    end

    private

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
      @app.demo.battery = Demo::Battery.new(volts: 4.05, amps: -0.85, percent: 70.0,
                                            charging: true, full: false, usb: true)
      press(:right)
      snap("10_system_battery")
      press(:ok)
      snap("11_confirm_shutdown")
      press(:back, :back, :up, :up, :up, :up, :down, :down, :ok, :down, :down, :ok)
      snap("12_pausing")
      @time += App::TASK_SECONDS
      @app.render
      @time += 12
      press(:back, :up, :up, :ok)
      snap("13_dashboard_paused")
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
