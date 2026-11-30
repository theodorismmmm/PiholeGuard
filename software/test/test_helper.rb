require "minitest/autorun"
require_relative "../lib/piholeguard"

class FakeI2C
  attr_reader :writes

  def initialize
    @writes = []
  end

  def write(address, bytes)
    @writes << [address, bytes]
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
