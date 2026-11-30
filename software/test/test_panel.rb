require_relative "test_helper"
require "tmpdir"

class TestPanel < Minitest::Test
  include PiHoleGuard

  def app
    @time = 1000.0
    a = App.new(Config.new(Config::DEFAULTS.dup), clock: -> { @time })
    a.skip_splash
    a
  end

  def open_system_battery(a)
    4.times { a.press(:down) }
    a.press(:ok)
    a.press(:right)
    a.press(:right)
  end

  def test_navigation_and_confirm_defaults_to_no
    a = app
    open_system_battery(a)
    assert_kind_of Screens::System, a.stack.last
    a.press(:ok)
    assert_equal "Shut down now?", a.confirm[:question]
    a.press(:ok)
    assert_nil a.confirm
    assert_kind_of Screens::System, a.stack.last
  end

  def test_shutdown_only_shows_feedback
    a = app
    open_system_battery(a)
    a.press(:ok)
    a.press(:up)
    a.press(:ok)
    assert_nil a.confirm
    assert_kind_of Screens::System, a.stack.last
    assert a.render.pixel_data.count(1) > 100
  end

  def test_reboot_replays_the_splash
    a = app
    4.times { a.press(:down) }
    a.press(:ok)
    a.press(:right)
    a.press(:ok)
    a.press(:up)
    a.press(:ok)
    splash = Canvas.new
    Screens::Overlays.splash(splash)
    assert_equal splash, a.render
    @time += App::SPLASH_SECONDS + 0.1
    assert_kind_of Menu, a.stack.last
    assert_equal 1, a.stack.size
  end

  def test_pause_is_simulated
    a = app
    2.times { a.press(:down) }
    a.press(:ok)
    3.times { a.press(:down) }
    a.press(:ok)
    assert a.busy?
    assert a.summary.blocking
    @time += App::TASK_SECONDS
    a.render
    refute a.busy?
    refute a.summary.blocking
    assert_equal 300, a.summary.timer
    @time += 301
    assert a.summary.blocking
  end

  def test_group_toggle_only_changes_demo_data
    a = app
    3.times { a.press(:down) }
    a.press(:ok)
    a.press(:down)
    a.press(:ok)
    a.press(:down)
    a.press(:ok)
    @time += App::TASK_SECONDS
    a.render
    assert_equal ["Kids devices", true], a.demo.groups[1]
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
    [[], [:ok], %i[back down ok], [:right], [:right], %i[back down ok], %i[back down ok], %i[back down ok]].each do |keys|
      keys.each { |k| a.press(k) }
      assert a.render.pixel_data.count(1) > 100
    end
  end

  def test_no_real_functionality_left
    source = Dir[File.join(__dir__, "../lib/**/*.rb")].map { |f| File.read(f) }.join
    %w[Net::HTTP sudo systemctl Process.spawn read_register /api/ poweroff].each do |word|
      refute source.include?(word), "found #{word}"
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

  def test_leds_follow_demo_state
    a = app
    lines = FakeLines.new
    leds = Leds.new(lines)
    a.housekeeping(leds)
    assert_equal :on, leds.modes[Leds::GREEN]
    assert_equal :off, leds.modes[Leds::RED]
  end

  def test_simulator_writes_pngs
    Dir.mktmpdir do |dir|
      count = PiHoleGuard::Simulator.new(dir).run
      files = Dir.children(dir).sort
      assert_includes files, "contact_sheet.png"
      assert_equal count + 1, files.size
      assert_equal "\x89PNG".b, File.binread(File.join(dir, "02_dashboard.png"), 4)
    end
  end
end
