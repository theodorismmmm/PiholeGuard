module PiHoleGuard
  class Demo
    Summary = Struct.new(:total, :blocked, :percent, :clients, :gravity, :blocking, :timer, keyword_init: true)
    Battery = Struct.new(:volts, :amps, :percent, :charging, :full, :usb, keyword_init: true)

    TOP_BLOCKED = [
      ["doubleclick.net", 1874], ["googleadservices.com", 1203],
      ["app-measurement.com", 811], ["graph.facebook.com", 402]
    ].freeze

    TOP_CLIENTS = [
      ["living-room-tv", 9120], ["phone", 6233], ["laptop.lan", 3012], ["192.168.1.42", 990]
    ].freeze

    SYSTEM = {
      temp: 46.2, load: 0.21, uptime: "3d 4h 12m", mem: 38.0, ip: "192.168.1.53",
      ssid: "HomeWiFi", wifi_quality: 58, wifi_level: 3, host: "pihole"
    }.freeze

    attr_reader :groups, :lists
    attr_accessor :battery

    def initialize(start)
      @start = start
      @blocking = true
      @paused_until = nil
      @battery = Battery.new(volts: 3.96, amps: 0.42, percent: 72.0, charging: false, full: false, usb: false)
      @groups = [["Default", true], ["Kids devices", false]]
      @lists = [["StevenBlack hosts", true], ["big.oisd.nl", false], ["Easylist", true]]
    end

    def summary(now)
      ticks = ((now - @start) / 4).to_i
      blocked = 9874 + ticks
      total = 48_213 + ticks * 5
      Summary.new(total: total, blocked: blocked, percent: 100.0 * blocked / total, clients: 14,
                  gravity: 187_654, blocking: blocking?(now), timer: timer(now))
    end

    def history
      (0...144).map do |k|
        total = (200 + 150 * Math.sin(k / 18.0) + 60 * Math.sin(k / 3.0) + 160).to_i
        blocked = (40 + 30 * Math.sin(k / 18.0 + 1) + 40).to_i
        [total, blocked]
      end
    end

    def top_blocked
      TOP_BLOCKED
    end

    def top_clients
      TOP_CLIENTS
    end

    def system
      SYSTEM
    end

    def enable
      @blocking = true
      @paused_until = nil
    end

    def disable
      @blocking = false
      @paused_until = nil
    end

    def pause(seconds, now)
      @blocking = false
      @paused_until = now + seconds
    end

    def toggle_group(index)
      @groups[index][1] = !@groups[index][1]
    end

    def toggle_list(index)
      @lists[index][1] = !@lists[index][1]
    end

    private

    def blocking?(now)
      enable if @paused_until && now >= @paused_until
      @blocking
    end

    def timer(now)
      @paused_until && (@paused_until - now).ceil
    end
  end
end
