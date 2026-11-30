require_relative "test_helper"
require "socket"

class TestPiHole < Minitest::Test
  include PiHoleGuard

  def v6_http
    FakeHttp.new
      .on("GET", "/api/auth", status: 401, body: "{}")
      .on("POST", "/api/auth", fixture: "auth")
      .on("GET", "/api/stats/summary", fixture: "summary")
      .on("GET", "/api/dns/blocking", fixture: "blocking_enabled")
      .on("GET", "/api/history", fixture: "history")
      .on("GET", "/api/stats/top_domains?blocked=true&count=5", fixture: "top_domains_blocked")
      .on("GET", "/api/stats/top_clients?count=5", fixture: "top_clients")
      .on("GET", "/api/groups", fixture: "groups")
      .on("GET", "/api/lists?type=block", fixture: "lists")
  end

  def client(http)
    PiHole.new(url: "http://127.0.0.1", password: "app-pass", http: http).tap(&:login)
  end

  def test_login_detects_v6_and_stores_sid
    http = v6_http
    ph = client(http)
    assert_equal 6, ph.version
    assert_equal "vFA+EP4MQ5JJvJg+3Q2Jnw=", ph.sid
    assert_equal({ "password" => "app-pass" }, http.calls.last[:body])
  end

  def test_summary
    http = v6_http
    s = client(http).summary
    assert_equal 48_213, s.total
    assert_equal 9874, s.blocked
    assert_in_delta 20.48, s.percent, 0.01
    assert_equal 14, s.clients
    assert_equal 187_654, s.gravity
    assert s.blocking
    assert_nil s.timer
    assert_equal "vFA+EP4MQ5JJvJg+3Q2Jnw=", http.calls.last[:headers]["X-FTL-SID"]
  end

  def test_paused_blocking
    http = v6_http.on("GET", "/api/dns/blocking", fixture: "blocking_paused")
    s = client(http).summary
    refute s.blocking
    assert_in_delta 287.4, s.timer
  end

  def test_history_and_tops
    ph = client(v6_http)
    assert_equal [[310, 64], [295, 58], [402, 91]], ph.history
    assert_equal ["doubleclick.net", 1874], ph.top_blocked.first
    assert_equal [["living-room-tv", 9120], ["192.168.1.42", 990]], ph.top_clients
  end

  def test_pause_sends_timer
    http = v6_http.on("POST", "/api/dns/blocking", body: '{"blocking":"disabled","timer":300}')
    client(http).set_blocking(false, 300)
    assert_equal({ "blocking" => false, "timer" => 300 }, http.calls.last[:body])
    client(http).set_blocking(true)
    assert_equal({ "blocking" => true }, http.calls.last[:body])
  end

  def test_expired_session_logs_in_again
    http = v6_http.on("GET", "/api/history", status: [401, 200], body: '{"history":[]}')
    ph = client(http)
    assert_equal [], ph.history
    assert_equal %w[/api/history /api/auth /api/history], http.calls.last(3).map { |c| c[:path] }
  end

  def test_groups_and_lists
    http = v6_http
    ph = client(http)
    assert_equal [["Default", true], ["Kids devices", false]], ph.groups.map { |n, e, _| [n, e] }
    assert_equal ["Migrated from /etc/pihole/adlists.list", "big.oisd.nl"], ph.lists.map(&:first)

    http.on("PUT", "/api/groups/Kids%20devices", body: "{}")
    ph.toggle_group(ph.groups.last[2])
    assert_equal({ "name" => "Kids devices", "comment" => nil, "enabled" => true }, http.calls.last[:body])

    path = "/api/lists/https%3A%2F%2Fbig.oisd.nl?type=block"
    http.on("PUT", path, body: "{}")
    ph.toggle_list(ph.lists.last[2])
    assert_equal path, http.calls.last[:path]
    assert_equal true, http.calls.last[:body]["enabled"]
  end

  def test_gravity_failure_raises
    http = v6_http.on("POST", "/api/action/gravity", body: "[i] Downloading...\n[x] Failed to update")
    assert_raises(RuntimeError) { client(http).update_gravity }
  end

  def test_falls_back_to_v5
    http = FakeHttp.new.on("GET", "/admin/api.php?summaryRaw&auth=tok",
                           body: '{"dns_queries_today":100,"ads_blocked_today":7,"ads_percentage_today":7.0,"status":"enabled","unique_clients":3,"domains_being_blocked":5000}')
    ph = PiHole.new(url: "http://x", password: "tok", http: http)
    ph.login
    assert_equal 5, ph.version
    s = ph.summary
    assert_equal 7, s.blocked
    assert s.blocking
    assert_equal [], ph.groups
  end

  def test_logout_deletes_session
    http = v6_http.on("DELETE", "/api/auth", status: 204, body: "")
    ph = client(http)
    ph.logout
    assert_equal "DELETE", http.calls.last[:method]
    assert_nil ph.sid
  end

  def test_real_http_against_a_local_server
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    seen = []
    thread = Thread.new do
      2.times do
        sock = server.accept
        request = sock.gets
        headers = {}
        while (line = sock.gets) && line != "\r\n"
          key, value = line.split(": ", 2)
          headers[key.downcase] = value.strip
        end
        body = sock.read(headers["content-length"].to_i)
        seen << [request.split[0, 2], headers["x-ftl-sid"], body]
        reply = JSON.generate(FakeHttp::FIXTURES.fetch(request.include?("/api/auth") ? "auth" : "blocking_enabled"))
        sock.write("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: #{reply.bytesize}\r\nConnection: close\r\n\r\n#{reply}")
        sock.close
      end
    end
    ph = PiHole.new(url: "http://127.0.0.1:#{port}", password: "pw")
    ph.version = 6
    ph.login
    ph.set_blocking(true)
    thread.join
    assert_equal [%w[POST /api/auth], nil, '{"password":"pw"}'], seen[0]
    assert_equal [%w[POST /api/dns/blocking], "vFA+EP4MQ5JJvJg+3Q2Jnw=", '{"blocking":true}'], seen[1]
  ensure
    server&.close
  end
end
