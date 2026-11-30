#!/bin/bash
set -e

USER_NAME=${SUDO_USER:-$USER}
APP_DIR=/opt/piholeguard
CONFIG=/etc/piholeguard.json
BOOT_CONFIG=/boot/firmware/config.txt
[ -f "$BOOT_CONFIG" ] || BOOT_CONFIG=/boot/config.txt

sudo apt-get update
sudo apt-get install -y ruby ruby-bundler i2c-tools gpiod

sudo raspi-config nonint do_i2c 0
grep -q "^dtparam=i2c_arm_baudrate" "$BOOT_CONFIG" || echo "dtparam=i2c_arm_baudrate=400000" | sudo tee -a "$BOOT_CONFIG" >/dev/null
sudo usermod -aG i2c,gpio "$USER_NAME"

sudo mkdir -p "$APP_DIR"
sudo cp -r bin lib Gemfile "$APP_DIR"/
sudo chmod +x "$APP_DIR/bin/piholeguard"
(cd "$APP_DIR" && sudo bundle config set --local without test && sudo bundle install --quiet) || echo "bundle install skipped, the panel itself needs no extra gems"

if [ ! -f "$CONFIG" ]; then
  read -r -s -p "Pi-hole web password or app password (Settings > Web interface / API > App password): " PW
  echo
  PW="$PW" ruby -rjson -e 'puts JSON.pretty_generate("pihole_url" => "http://127.0.0.1", "password" => ENV["PW"], "rotate" => 2)' | sudo tee "$CONFIG" >/dev/null
  sudo chown "$USER_NAME" "$CONFIG"
  sudo chmod 600 "$CONFIG"
fi

echo "$USER_NAME ALL=(root) NOPASSWD: /usr/bin/systemctl reboot, /usr/bin/systemctl poweroff, /usr/local/bin/pihole -g" | sudo tee /etc/sudoers.d/piholeguard >/dev/null
sudo chmod 440 /etc/sudoers.d/piholeguard

sed "s/^User=pi/User=$USER_NAME/; s/^Group=pi/Group=$USER_NAME/" piholeguard.service | sudo tee /etc/systemd/system/piholeguard.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now piholeguard

echo "Done. Check with: i2cdetect -y 1 (should show 3c and 40) and journalctl -u piholeguard -f"
echo "A reboot is needed the first time so I2C and the new groups are active."
