require_relative "test_helper"

class TestINA219 < Minitest::Test
  include PiHoleGuard

  def test_bus_voltage_drops_the_three_status_bits
    assert_in_delta 4.000, INA219.bus_volts(1000 << 3), 1e-9
    assert_in_delta 3.704, INA219.bus_volts((926 << 3) | 0b011), 1e-9
  end

  def test_shunt_voltage_is_signed_ten_microvolt_steps
    assert_in_delta 0.00840, INA219.shunt_volts(840), 1e-12
    assert_in_delta(-0.01700, INA219.shunt_volts(0x10000 - 1700), 1e-12)
  end

  def test_current_through_the_20_milliohm_shunt
    assert_in_delta 0.42, INA219.amps(840, 0.020), 1e-9
    assert_in_delta(-0.85, INA219.amps(0x10000 - 1700, 0.020), 1e-9)
    assert_in_delta 4.0, INA219.amps(8000, 0.020), 1e-9
  end

  def test_reads_registers_over_i2c
    i2c = FakeI2C.new([0x40, 0x02] => [0x1E, 0xF0], [0x40, 0x01] => [0x03, 0x48])
    gauge = INA219.new(i2c, shunt_ohms: 0.020)
    assert_equal [[0x40, [0x00, 0x0F, 0xFF]]], i2c.writes
    assert_in_delta 3.960, gauge.bus_volts, 1e-9
    assert_in_delta 0.42, gauge.amps, 1e-9
  end

  def test_percent_curve
    assert_equal 0.0, Battery.percent_for(3.0)
    assert_equal 100.0, Battery.percent_for(4.3)
    assert_in_delta 50.0, Battery.percent_for(3.84), 1e-9
    assert_in_delta 72.5, Battery.percent_for(3.965), 1e-9
  end

  def test_battery_reading_on_battery
    reading = Battery.new(nil).interpret(3.96, 0.42, false)
    assert reading.ok
    refute reading.charging
    refute reading.usb
    assert_in_delta Battery.percent_for(3.96 + 0.42 * 0.12), reading.percent, 1e-9
  end

  def test_battery_reading_while_charging_and_full
    charging = Battery.new(nil).interpret(4.05, -0.85, true)
    assert charging.charging
    refute charging.full
    full = Battery.new(nil).interpret(4.18, -0.001, true)
    refute full.charging
    assert full.full
  end

  def test_percent_is_smoothed
    battery = Battery.new(nil)
    first = battery.interpret(4.20, 0, false).percent
    second = battery.interpret(3.84, 0, false).percent
    assert_in_delta first * 0.85 + 50 * 0.15, second, 1e-9
  end

  def test_missing_gauge_reports_not_ok
    refute Battery.new(nil, usb_sense: -> { true }).read.ok
  end
end
