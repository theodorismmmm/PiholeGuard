require "minitest/autorun"
require "json"
require_relative "../lib/piholeguard"

class FakeHttp
  FIXTURES = JSON.parse(File.read(File.join(__dir__, "fixtures", "pihole_v6.json")))

  attr_reader :calls

  def initialize(routes = {})
    @routes = routes
    @calls = []
  end

  def on(method, path, status: 200, body: nil, fixture: nil)
    @routes[[method, path]] = [status, fixture ? JSON.generate(FIXTURES.fetch(fixture)) : body.to_s]
    self
  end

  def call(method, path, body: nil, headers: {}, timeout: 8)
    @calls << { method: method, path: path, body: body && JSON.parse(body), headers: headers }
    status, text = @routes.fetch([method, path]) { [404, ""] }
    status = status.shift if status.is_a?(Array)
    raise PiHoleGuard::PiHole::HttpError, status unless status.between?(200, 299)

    text
  end
end

class FakeI2C
  attr_reader :writes

  def initialize(registers = {})
    @registers = registers
    @writes = []
  end

  def write(address, bytes)
    @writes << [address, bytes]
  end

  def read_register(address, register, count)
    @registers.fetch([address, register]).first(count)
  end
end

class FakeLines
  attr_accessor :states
  attr_reader :written

  def initialize(states = {})
    @states = states
    @written = []
  end

  def values
    @states
  end

  def write(states)
    @written << states
  end
end
