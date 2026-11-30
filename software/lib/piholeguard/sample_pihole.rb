require "json"

module PiHoleGuard
  class SamplePiHole
    def initialize(blocking: true, timer: nil)
      @blocking = blocking
      @timer = timer
    end

    attr_accessor :blocking, :timer

    def call(method, path, body: nil, headers: {}, timeout: 8)
      JSON.generate(route(method, path.split("?").first, body))
    end

    private

    def route(method, path, body)
      case [method, path]
      when ["GET", "/api/auth"], ["POST", "/api/auth"] then { session: { valid: true, sid: "sample-sid", validity: 1800 } }
      when ["GET", "/api/stats/summary"] then summary
      when ["GET", "/api/dns/blocking"] then { blocking: @blocking ? "enabled" : "disabled", timer: @timer }
      when ["POST", "/api/dns/blocking"] then update_blocking(JSON.parse(body))
      when ["GET", "/api/history"] then { history: history }
      when ["GET", "/api/stats/top_domains"] then { domains: top_domains }
      when ["GET", "/api/stats/top_clients"] then { clients: top_clients }
      else {}
      end
    end

    def update_blocking(body)
      @blocking = body["blocking"]
      @timer = body["timer"]
      { blocking: @blocking ? "enabled" : "disabled", timer: @timer }
    end

    def summary
      {
        queries: { total: 48_213, blocked: 9874, percent_blocked: 20.48, unique_domains: 3120 },
        clients: { active: 14, total: 19 },
        gravity: { domains_being_blocked: 187_654, last_update: 1_764_400_000 }
      }
    end

    def history
      (0...144).map do |k|
        total = (200 + 150 * Math.sin(k / 18.0) + 60 * Math.sin(k / 3.0) + 160).to_i
        blocked = (40 + 30 * Math.sin(k / 18.0 + 1) + 40).to_i
        { timestamp: 1_764_400_000 + k * 600, total: total, blocked: blocked, cached: 0, forwarded: total - blocked }
      end
    end

    def top_domains
      [["doubleclick.net", 1874], ["googleadservices.com", 1203], ["app-measurement.com", 811], ["graph.facebook.com", 402]]
        .map { |domain, count| { domain: domain, count: count } }
    end

    def top_clients
      [["living-room-tv", "192.168.1.20", 9120], ["phone", "192.168.1.31", 6233],
       ["laptop.lan", "192.168.1.12", 3012], ["", "192.168.1.42", 990]]
        .map { |name, ip, count| { name: name, ip: ip, count: count } }
    end
  end
end
