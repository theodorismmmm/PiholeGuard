require_relative "test_helper"
require "tmpdir"

class TestPanel < Minitest::Test
  include PiHoleGuard

  def app
    @time = 1000.0
    pihole = PiHole.new(url: "http://sample", password: "x", http: SamplePiHole.new)
    pihole.login
    @powered = []
    a = App.new(Config.new(Config::DEFAULTS.dup), pihole, clock: -> { @time }, power: ->(action) { @powered << action })
    a.live = false
    a.skip_splash
    a.summary = pihole.summary
    a
  end

  def test_navigation_and_confirm_defaults_to_no
    a = app
    4.times { a.press(:down) }
    a.press(:ok)
    assert_kind_of Screens::System, a.stack.last
    a.press(:right)
    a.press(:right)
    a.press(:ok)
    assert_equal "Shut down now?", a.confirm[:question]
    a.press(:ok)
    assert_empty @powered
    a.press(:ok)
    a.press(:up)
    a.press(:ok)
    assert_equal [:poweroff], @powered
  end

  def test_low_battery_shuts_down_after_a_minute
    a = app
    a.battery = Battery.new(nil).interpret(3.30, 0.3, false)
    a.housekeeping
    @time += 61
    a.housekeeping
    assert_empty @powered
    @time += 3
    a.housekeeping
    assert_equal [:poweroff], @powered
  end

  def test_usb_power_never_triggers_shutdown
    a = app
    a.battery = Battery.new(nil).interpret(3.30, -0.5, true)
    a.housekeeping
    @time += 120
    a.housekeeping
    assert_empty @powered
  end

  def test_screen_timeout_and_wake
    a = app
    @time += 61
    a.housekeeping
    refute a.screen_on
    a.press(:down)
    assert a.screen_on
    assert_equal 0, a.stack.last.selected
  end

  def test_every_screen_renders
    a = app
    [[], [:ok], %i[back down ok], [:right], [:right], %i[back down ok], %i[back down ok]].each do |keys|
      keys.each { |k| a.press(k) }
      canvas = a.render
      assert canvas.pixel_data.count(1) > 100
    end
  end

  def test_sh1106_writes_eight_pages_with_column_offset
    i2c = FakeI2C.new
    display = SH1106.new(i2c, rotate: 0)
    i2c.writes.clear
    canvas = Canvas.new
    canvas.set(0, 0)
    display.show(canvas)
    page_cmds = i2c.writes.select { |_, b| b[0].zero? && (0xB0..0xB7).cover?(b[1]) }
    assert_equal 8, page_cmds.size
    assert_equal [0x00, 0xB0, 0x02, 0x10], page_cmds.first[1]
    assert_equal 0x01, i2c.writes[1][1][1]
    i2c.writes.clear
    display.show(canvas)
    assert_empty i2c.writes
  end

  def test_rotation_flips_the_frame
    canvas = Canvas.new
    canvas.set(0, 0)
    assert_equal 1, canvas.dup.rotate180.get(127, 63)
  end

  def test_buttons_press_and_repeat
    lines = FakeLines.new(5 => false, 6 => false, 13 => false, 19 => false, 17 => false)
    buttons = Buttons.new(lines)
    assert_empty buttons.poll(0.0)
    lines.states[6] = true
    assert_equal [:down], buttons.poll(0.0)
    assert_empty buttons.poll(0.3)
    assert_equal [:down], buttons.poll(0.5)
    lines.states[17] = true
    assert_equal [:ok], buttons.poll(0.55)
    lines.states[6] = false
    assert_empty buttons.poll(2.0)
  end

  def test_gpio_request_matches_the_kernel_struct
    data = GPIO::Lines.request([5, 6], GPIO::INPUT | GPIO::PULL_UP, "piholeguard")
    assert_equal 592, data.bytesize
    assert_equal 0xC250B407 >> 16 & 0x3FFF, data.bytesize
    assert_equal [5, 6], data[0, 8].unpack("L2")
    assert_equal "piholeguard", data[256, 32].delete("\0")
    assert_equal GPIO::INPUT | GPIO::PULL_UP, data[288, 8].unpack1("Q")
    assert_equal 2, data[560, 4].unpack1("L")
  end

  def test_led_patterns
    lines = FakeLines.new
    leds = Leds.new(lines)
    leds.green = :on
    leds.red = :blip
    leds.update(10.05)
    assert_equal({ 27 => true, 26 => true }, lines.written.last)
    leds.update(10.5)
    assert_equal({ 27 => true, 26 => false }, lines.written.last)
  end

  def test_simulator_writes_pngs
    Dir.mktmpdir do |dir|
      PiHoleGuard::Simulator.new(dir).run
      files = Dir.children(dir).sort
      assert_includes files, "contact_sheet.png"
      assert_equal 14, files.size
      assert_equal "\x89PNG".b, File.binread(File.join(dir, "02_dashboard.png"), 4)
    end
  end
end
