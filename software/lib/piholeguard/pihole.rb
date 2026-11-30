require "json"
require "net/http"
require "openssl"
require "uri"

module PiHoleGuard
  class PiHole
    class HttpError < StandardError
      attr_reader :status

      def initialize(status, message = nil)
        @status = status
        super(message || "HTTP #{status}")
      end
    end

    class Http
      def initialize(base_url)
        @uri = URI(base_url)
      end

      def call(method, path, body: nil, headers: {}, timeout: 8)
        http = Net::HTTP.new(@uri.host, @uri.port)
        http.use_ssl = @uri.scheme == "https"
        http.verify_mode = OpenSSL::SSL::VERIFY_NONE
        http.open_timeout = 4
        http.read_timeout = timeout
        request = Net::HTTPGenericRequest.new(method, !body.nil?, true, path, headers.merge("Content-Type" => "application/json"))
        request.body = body
        response = http.request(request)
        raise HttpError.new(response.code.to_i) unless response.code.start_with?("2")

        response.body.to_s
      end
    end

    Summary = Struct.new(:total, :blocked, :percent, :unique, :clients, :gravity, :gravity_updated,
                         :blocking, :timer, keyword_init: true)

    attr_accessor :version
    attr_reader :sid

    def initialize(url:, password:, http: nil)
      @password = password.to_s
      @http = http || Http.new(url.to_s.chomp("/"))
      @version = nil
      @sid = nil
    end

    def detect
      request("GET", "/api/auth")
      @version = 6
    rescue HttpError => e
      @version = [401, 403].include?(e.status) ? 6 : 5
    rescue StandardError
      @version = 5
    end

    def login
      detect unless @version
      return unless v6?

      reply = request("POST", "/api/auth", { "password" => @password })
      @sid = reply.dig("session", "sid")
    rescue HttpError
      @sid = nil
    end

    def logout
      request("DELETE", "/api/auth") if v6? && @sid
    rescue StandardError
      nil
    ensure
      @sid = nil
    end

    def summary
      return summary_v5 unless v6?

      stats = api("GET", "/api/stats/summary")
      blocking = api("GET", "/api/dns/blocking")
      queries = stats.fetch("queries")
      Summary.new(
        total: queries["total"],
        blocked: queries["blocked"],
        percent: queries["percent_blocked"].to_f,
        unique: queries["unique_domains"],
        clients: stats.dig("clients", "active"),
        gravity: stats.dig("gravity", "domains_being_blocked"),
        gravity_updated: stats.dig("gravity", "last_update"),
        blocking: [true, "enabled"].include?(blocking["blocking"]),
        timer: blocking["timer"]
      )
    end

    def history
      if v6?
        api("GET", "/api/history").fetch("history").map { |slot| [slot["total"].to_i, slot["blocked"].to_i] }
      else
        data = v5("overTimeData10mins")
        data["domains_over_time"].keys.sort_by(&:to_i).map do |key|
          [data["domains_over_time"][key].to_i, data["ads_over_time"].fetch(key, 0).to_i]
        end
      end
    end

    def top_blocked(count = 5)
      if v6?
        api("GET", "/api/stats/top_domains?blocked=true&count=#{count}").fetch("domains").map { |d| [d["domain"], d["count"]] }
      else
        v5("topItems=#{count}").fetch("top_ads").to_a.first(count)
      end
    end

    def top_clients(count = 5)
      if v6?
        api("GET", "/api/stats/top_clients?count=#{count}").fetch("clients").map do |c|
          [c["name"].to_s.empty? ? c["ip"] : c["name"], c["count"]]
        end
      else
        v5("getQuerySources=#{count}").fetch("top_sources").to_a.first(count).map { |k, v| [k.split("|").first, v] }
      end
    end

    def set_blocking(enabled, seconds = nil)
      if v6?
        body = { "blocking" => enabled }
        body["timer"] = seconds.to_i if seconds
        api("POST", "/api/dns/blocking", body)
      else
        v5(enabled ? "enable" : "disable=#{seconds.to_i}")
      end
    end

    def update_gravity
      if v6?
        log = api("POST", "/api/action/gravity", nil, raw: true, timeout: 900)
        raise "gravity failed" if log.downcase.include?("failed")

        true
      else
        system("sudo", "pihole", "-g", out: File::NULL, err: File::NULL)
      end
    end

    def groups
      return [] unless v6?

      api("GET", "/api/groups").fetch("groups").map { |g| [g["name"], g["enabled"], g] }
    end

    def toggle_group(group)
      body = { "name" => group["name"], "comment" => group["comment"], "enabled" => !group["enabled"] }
      api("PUT", "/api/groups/#{escape(group['name'])}", body)
    end

    def lists
      return [] unless v6?

      api("GET", "/api/lists?type=block").fetch("lists").map { |l| [list_label(l), l["enabled"], l] }
    end

    def toggle_list(list)
      type = list["type"] || "block"
      body = { "comment" => list["comment"], "type" => type, "groups" => list["groups"] || [0], "enabled" => !list["enabled"] }
      api("PUT", "/api/lists/#{escape(list['address'])}?type=#{type}", body)
    end

    private

    def v6?
      @version == 6
    end

    def api(method, path, body = nil, raw: false, timeout: 8)
      request(method, path, body, raw: raw, timeout: timeout)
    rescue HttpError => e
      raise unless e.status == 401

      login
      request(method, path, body, raw: raw, timeout: timeout)
    end

    def request(method, path, body = nil, raw: false, timeout: 8)
      headers = @sid ? { "X-FTL-SID" => @sid } : {}
      text = @http.call(method, path, body: body && JSON.generate(body), headers: headers, timeout: timeout)
      return text if raw

      text.to_s.strip.empty? ? {} : JSON.parse(text)
    end

    def summary_v5
      s = v5("summaryRaw")
      Summary.new(
        total: s["dns_queries_today"], blocked: s["ads_blocked_today"], percent: s["ads_percentage_today"].to_f,
        unique: s["unique_domains"], clients: s["unique_clients"], gravity: s["domains_being_blocked"],
        gravity_updated: s.dig("gravity_last_updated", "absolute"), blocking: s["status"] == "enabled", timer: nil
      )
    end

    def v5(query)
      query += "&auth=#{escape(@password)}" unless @password.empty?
      request("GET", "/admin/api.php?#{query}")
    end

    def escape(text)
      URI.encode_www_form_component(text.to_s).gsub("+", "%20")
    end

    def list_label(list)
      address = list["address"].to_s
      return list["comment"] unless list["comment"].to_s.empty?

      address.include?("//") ? address.split("/")[2] : address
    end
  end
end
