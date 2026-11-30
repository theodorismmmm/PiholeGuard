module PiHoleGuard
  class App
    SPLASH_SECONDS = 2.5
    TASK_SECONDS = 1.2

    attr_reader :demo, :config, :stack, :subpage, :confirm
    attr_accessor :screen_on, :display

    def initialize(config, clock: -> { Time.now.to_f })
      @config = config
      @clock = clock
      @demo = Demo.new(now)
      @toast = nil
      @toast_until = 0
      @task = nil
      @confirm = nil
      @screen_on = true
      @last_input = now
      @splash_until = now + SPLASH_SECONDS
      @timeout_index = Config::TIMEOUTS.index(config["screen_timeout"]) || 2
      @bright_index = Config::BRIGHTNESS.each_index.min_by { |i| (Config::BRIGHTNESS[i] - config["brightness"]).abs }
      @main = build_main_menu
      @stack = [@main]
      @subpage = 0
    end

    def now
      @clock.call
    end

    def skip_splash
      @splash_until = 0
    end

    def show_splash(seconds = Float::INFINITY)
      @splash_until = now + seconds
    end

    def summary
      @demo.summary(now)
    end

    def history
      @demo.history
    end

    def top_blocked
      @demo.top_blocked
    end

    def top_clients
      @demo.top_clients
    end

    def system
      @demo.system
    end

    def battery
      @demo.battery
    end

    def busy?
      !@task.nil?
    end

    def flash(message, seconds = 2.0)
      @toast = message
      @toast_until = now + seconds
    end

    def fake_task(label, done, &effect)
      @task = { label: label, done: done, finish: now + TASK_SECONDS, effect: effect }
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
      if action == :reboot
        ask("Reboot now?") do
          @stack = [@main]
          show_splash(SPLASH_SECONDS)
        end
      else
        ask("Shut down now?") { flash("Bye! (demo)", 3) }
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
      finish_task
      canvas.clear
      if now < @splash_until
        Screens::Overlays.splash(canvas)
        return canvas
      end

      top = @stack.last
      top.is_a?(Menu) ? Screens::MenuScreen.draw(canvas, top, self) : top.draw(canvas, self, @subpage)
      if @confirm
        Screens::Overlays.confirm(canvas, @confirm[:question], @confirm[:selected])
      elsif @task
        Screens::Overlays.busy(canvas, @task[:label], now)
      elsif now < @toast_until
        Screens::Overlays.toast(canvas, @toast)
      end
      canvas
    end

    def housekeeping(leds = nil)
      finish_task
      timeout = Config::TIMEOUTS[@timeout_index]
      sleep_screen if @screen_on && timeout.positive? && now - @last_input > timeout && !@task
      update_leds(leds) if leds
    end

    private

    def finish_task
      return unless @task && now >= @task[:finish]

      task = @task
      @task = nil
      task[:effect]&.call
      flash(task[:done])
    end

    def push_page(page)
      @stack << page
      @subpage = 0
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
        m.item("Enable blocking") { fake_task("Enabling", "Blocking ON") { @demo.enable } }
        m.item("Disable") do
          ask("Disable blocking?") { fake_task("Disabling", "Blocking OFF") { @demo.disable } }
        end
        m.item("Pause 30 s") { pause(30, "Paused 30 s") }
        m.item("Pause 5 min") { pause(300, "Paused 5 min") }
        m.item("Pause 1 hour") { pause(3600, "Paused 1 h") }
      end
    end

    def pause(seconds, done)
      fake_task("Pausing", done) { @demo.pause(seconds, now) }
    end

    def settings_menu
      Menu.new("Settings") do |m|
        m.item("Update gravity") do
          ask("Update blocklists?") { fake_task("Updating gravity", "Gravity updated") }
        end
        m.item("Groups") { toggle_menu("Groups", @demo.groups, :toggle_group) }
        m.item("Blocklists") { toggle_menu("Blocklists", @demo.lists, :toggle_list) }
        m.item("Brightness", -> { "#{@bright_index + 1}/#{Config::BRIGHTNESS.size}" }) { cycle_brightness }
        m.item("Screen timeout", -> { Format.duration(Config::TIMEOUTS[@timeout_index]) }) { cycle_timeout }
        m.item("Sleep screen") { sleep_screen }
      end
    end

    def toggle_menu(title, rows, toggler)
      @stack << Menu.new(title) do |m|
        rows.each_with_index do |row, index|
          m.item(row[0][0, 16], -> { row[1] ? "ON" : "off" }) do
            fake_task("Saving", "Saved") { @demo.public_send(toggler, index) }
          end
        end
      end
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
      leds.green = summary.blocking ? :on : :pulse
      b = battery
      leds.red = if b.charging then :on
                 elsif !b.usb && b.percent <= 15 then :blip
                 else :off
                 end
    end
  end
end
