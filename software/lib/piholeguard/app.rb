module PiHoleGuard
  class App
    SPLASH_SECONDS = 2.5
    LOW_BATTERY_GRACE = 60

    attr_reader :pihole, :config, :stack, :subpage, :confirm
    attr_accessor :summary, :history, :top_blocked, :top_clients, :system, :battery, :error,
                  :screen_on, :clock, :power, :display, :live

    def initialize(config, pihole, clock: -> { Time.now.to_f }, power: nil)
      @config = config
      @pihole = pihole
      @clock = clock
      @power = power || ->(action) { Process.detach(Process.spawn("sudo", "systemctl", action.to_s)) }
      @summary = nil
      @history = []
      @top_blocked = []
      @top_clients = []
      @system = {}
      @battery = Battery::Reading.new(ok: false)
      @error = nil
      @toast = nil
      @toast_until = 0
      @busy = nil
      @confirm = nil
      @screen_on = true
      @last_input = now
      @low_since = nil
      @splash_until = now + SPLASH_SECONDS
      @timeout_index = Config::TIMEOUTS.index(config["screen_timeout"]) || 2
      @bright_index = Config::BRIGHTNESS.each_index.min_by { |i| (Config::BRIGHTNESS[i] - config["brightness"]).abs }
      @main = build_main_menu
      @stack = [@main]
      @subpage = 0
      @live = true
      @shutdown_at = nil
    end

    def now
      @clock.call
    end

    def skip_splash
      @splash_until = 0
    end

    def show_splash
      @splash_until = Float::INFINITY
    end

    def poll
      @pihole.login unless @pihole.version
      @summary = @pihole.summary
      @error = nil
      if usage_open?
        @history = @pihole.history
        @top_blocked = @pihole.top_blocked(5)
        @top_clients = @pihole.top_clients(5)
      end
    rescue StandardError => e
      @error = "Pi-hole: #{e.class.name.split('::').last}"
    ensure
      @system = SystemInfo.read
    end

    def flash(message, seconds = 2.0)
      @toast = message
      @toast_until = now + seconds
    end

    def in_background(label, done = "Done")
      Thread.new do
        @busy = label
        begin
          yield
          flash(done)
        rescue StandardError => e
          flash("Failed: #{e.class.name.split('::').last}")
        ensure
          @busy = nil
          poll if @live
        end
      end
    end

    def ask(question, &on_yes)
      @confirm = { question: question, selected: 1, on_yes: on_yes }
    end

    def open(name)
      case name
      when "Dashboard" then push_page(Screens::Dashboard.new)
      when "Usage" then push_page(Screens::Usage.new)
      when "System" then push_page(Screens::System.new)
      when "Blocking" then @stack << blocking_menu
      when "Settings" then @stack << settings_menu
      end
    end

    def power_action(action)
      question = action == :reboot ? "Reboot now?" : "Shut down now?"
      ask(question) do
        flash(action == :reboot ? "Rebooting.." : "Bye!", 5)
        @power.call(action)
      end
    end

    def press(key)
      @last_input = now
      return wake unless @screen_on
      return confirm_key(key) if @confirm

      top = @stack.last
      top.is_a?(Menu) ? menu_key(top, key) : page_key(top, key)
    end

    def sleep_screen
      @screen_on = false
      @display&.off
    end

    def wake
      @screen_on = true
      @display&.on
    end

    def render(canvas = Canvas.new)
      canvas.clear
      if now < @splash_until
        Screens::Overlays.splash(canvas)
        return canvas
      end

      top = @stack.last
      top.is_a?(Menu) ? Screens::MenuScreen.draw(canvas, top, self) : top.draw(canvas, self, @subpage)
      if @confirm
        Screens::Overlays.confirm(canvas, @confirm[:question], @confirm[:selected])
      elsif @busy
        Screens::Overlays.busy(canvas, @busy, now)
      elsif now < @toast_until
        Screens::Overlays.toast(canvas, @toast)
      end
      canvas
    end

    def housekeeping(leds = nil)
      timeout = Config::TIMEOUTS[@timeout_index]
      sleep_screen if @screen_on && timeout.positive? && now - @last_input > timeout && !@busy
      update_leds(leds) if leds
      check_low_battery
      return unless @shutdown_at && now >= @shutdown_at

      @shutdown_at = nil
      @power.call(:poweroff)
    end

    def low_battery?
      b = @battery
      b.ok && !b.usb && (b.percent <= @config["low_batt_shutdown_pct"] || b.volts < @config["low_batt_shutdown_volts"])
    end

    private

    def push_page(page)
      @stack << page
      @subpage = 0
      Thread.new { poll } if @live
    end

    def usage_open?
      @stack.last.is_a?(Screens::Usage)
    end

    def confirm_key(key)
      case key
      when :up, :down, :right then @confirm[:selected] ^= 1
      when :back then @confirm = nil
      when :ok
        chosen = @confirm
        @confirm = nil
        chosen[:on_yes].call if chosen[:selected].zero?
      end
    end

    def menu_key(menu, key)
      case key
      when :up then menu.up
      when :down then menu.down
      when :ok, :right then menu.current.action&.call
      when :back then @stack.pop if @stack.size > 1
      end
    end

    def page_key(page, key)
      case key
      when :right, :down then @subpage = (@subpage + 1) % page.pages
      when :up then @subpage = (@subpage - 1) % page.pages
      when :back then @stack.pop
      when :ok then page.ok(self)
      end
    end

    def build_main_menu
      Menu.new("PiHoleGuard", icons: true) do |m|
        %w[Dashboard Usage Blocking Settings System].each do |name|
          m.item(name) { open(name) }
        end
      end
    end

    def blocking_menu
      Menu.new("Ad blocking") do |m|
        m.item("Enable blocking") { in_background("Enabling", "Blocking ON") { @pihole.set_blocking(true) } }
        m.item("Disable") do
          ask("Disable blocking?") { in_background("Disabling", "Blocking OFF") { @pihole.set_blocking(false) } }
        end
        m.item("Pause 30 s") { pause(30, "Paused 30 s") }
        m.item("Pause 5 min") { pause(300, "Paused 5 min") }
        m.item("Pause 1 hour") { pause(3600, "Paused 1 h") }
      end
    end

    def pause(seconds, done)
      in_background("Pausing", done) { @pihole.set_blocking(false, seconds) }
    end

    def settings_menu
      Menu.new("Settings") do |m|
        m.item("Update gravity") do
          ask("Update blocklists?") { in_background("Updating gravity", "Gravity updated") { @pihole.update_gravity } }
        end
        m.item("Groups") { toggle_menu("Groups", :groups, :toggle_group) }
        m.item("Blocklists") { toggle_menu("Blocklists", :lists, :toggle_list) }
        m.item("Brightness", -> { "#{@bright_index + 1}/#{Config::BRIGHTNESS.size}" }) { cycle_brightness }
        m.item("Screen timeout", -> { Format.duration(Config::TIMEOUTS[@timeout_index]) }) { cycle_timeout }
        m.item("Sleep screen") { sleep_screen }
      end
    end

    def toggle_menu(title, getter, toggler)
      rows = @pihole.public_send(getter)
      return flash("Needs Pi-hole v6") if rows.empty?

      @stack << Menu.new(title) do |m|
        rows.each do |label, enabled, record|
          m.item(label.to_s[0, 16], -> { enabled ? "ON" : "off" }) do
            in_background("Saving", "Saved") do
              @pihole.public_send(toggler, record)
              @stack.pop if @stack.last.is_a?(Menu) && @stack.last.title == title
            end
          end
        end
      end
    rescue StandardError => e
      flash("Failed: #{e.class.name.split('::').last}")
    end

    def cycle_brightness
      @bright_index = (@bright_index + 1) % Config::BRIGHTNESS.size
      @config["brightness"] = Config::BRIGHTNESS[@bright_index]
      @display&.contrast = @config["brightness"]
      @config.save
    end

    def cycle_timeout
      @timeout_index = (@timeout_index + 1) % Config::TIMEOUTS.size
      @config["screen_timeout"] = Config::TIMEOUTS[@timeout_index]
      @config.save
    end

    def update_leds(leds)
      leds.green = if @summary.nil? then :off
                   elsif @summary.blocking then :on
                   else :pulse
                   end
      return unless @battery.ok

      warning = !@battery.usb && @battery.percent <= @config["low_batt_shutdown_pct"] + 10
      leds.red = if @battery.charging then :on
                 elsif warning then :blip
                 else :off
                 end
    end

    def check_low_battery
      unless low_battery?
        @low_since = nil
        return
      end

      @low_since ||= now
      return if now - @low_since <= LOW_BATTERY_GRACE

      flash("Battery empty", 30)
      wake
      @low_since = now + 3600
      @shutdown_at = now + 3
    end
  end
end
