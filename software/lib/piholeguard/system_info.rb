require "socket"

module PiHoleGuard
  module SystemInfo
    module_function

    def read
      ip = local_ip
      quality = wifi_quality
      {
        temp: cpu_temp,
        load: File.read("/proc/loadavg").split.first.to_f,
        uptime: uptime,
        mem: memory_percent,
        ip: ip || "no network",
        ssid: ssid,
        wifi_quality: quality,
        wifi_level: wifi_level(quality, ip),
        host: Socket.gethostname
      }
    rescue StandardError
      {}
    end

    def cpu_temp
      File.read("/sys/class/thermal/thermal_zone0/temp").to_i / 1000.0
    rescue SystemCallError
      nil
    end

    def uptime
      seconds = File.read("/proc/uptime").to_f.to_i
      "#{seconds / 86_400}d #{seconds % 86_400 / 3600}h #{seconds % 3600 / 60}m"
    end

    def memory_percent
      info = File.readlines("/proc/meminfo").to_h { |l| [l.split(":").first, l.split[1].to_i] }
      100.0 * (1 - info["MemAvailable"].to_f / info["MemTotal"])
    end

    def local_ip
      socket = UDPSocket.new
      socket.connect("1.1.1.1", 53)
      socket.addr.last
    rescue SystemCallError, SocketError
      nil
    ensure
      socket&.close
    end

    def ssid
      name = `iwgetid -r 2>/dev/null`.strip
      name.empty? ? "--" : name
    rescue SystemCallError
      "--"
    end

    def wifi_quality
      line = File.readlines("/proc/net/wireless")[2]
      line && line.split[2].to_f.round
    rescue SystemCallError
      nil
    end

    def wifi_level(quality, ip)
      return (ip ? 3 : nil) unless quality

      (quality / 70.0 * 4).round.clamp(0, 4)
    end
  end
end
