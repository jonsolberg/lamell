#!/usr/bin/env bash
# Lamell for Garmin - capture simulator screens on a virtual X display (used by CI).
# Needs a debug build (without -r) so the demo spots in source/Demo.mc are there.
# Copyright (C) 2026 Jon Solberg - GPL v3 or later, see LICENSE.
set -u
mkdir -p shots
export DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1
Xvfb :99 -screen 0 1600x1000x24 +extension GLX +render -noreset >/dev/null 2>&1 &
sleep 3
SDKBIN="$(connect-iq-sdk-manager sdk current-path --bin)"
"$SDKBIN/simulator" > shots/sim.log 2>&1 &
sleep 30

snap() { import -window root "shots/$1.png"; }
click() { xdotool mousemove "$1" "$2" click 1; sleep "${3:-0.8}"; }

run_app() {  # $1 prg, $2 device, $3 log name
  for try in 1 2 3 4 5 6 7 8; do
    monkeydo "$1" "$2" > "shots/$3.log" 2>&1 &
    sleep 12
    if ! grep -q "Unable to connect" "shots/$3.log"; then echo "connected on try $try" >> shots/sim.log; return 0; fi
    sleep 5
  done
  return 1
}

# fenix 7 buttons in the simulator window
START="388 200"; BACK="378 400"; UP="16 300"; DOWN="40 398"

run_app dist/fenix7.prg fenix7 monkeydo-fenix7
sleep 6
# Menu on a watch with maps: 0 Mark find, 1 My spots, 2 Back to start, 3 Map,
# 4 Record trip, 5 In season now, 6 Spot reminder, 7 New start point, 8 Sync
snap f7-01-home
click $START 1.2
snap f7-02-menu
click $DOWN; click $START 1.2           # My spots
snap f7-03-spots
click $START 2.5                        # first spot -> arrow
snap f7-04-arrow
click $BACK 1.2                         # -> menu, on My spots
click $DOWN; click $DOWN; click $DOWN; click $DOWN; click $START 1.5   # In season now
snap f7-05-season
click $BACK 1.2                         # -> menu, on In season now
click $UP; click $UP; click $UP; click $START 2.5                      # Back to start
snap f7-06-start
click $BACK 1.2                         # -> menu, on Back to start
click $UP; click $UP; click $START 2    # Mark find -> species
snap f7-07-species
click $BACK 1.2                         # species list -> start screen
click $START 1.2
click $DOWN; click $DOWN; click $DOWN; click $START 6                  # Map
snap f7-08-map
click $BACK 1.2                         # -> menu, on Map
click $DOWN; click $START 6             # Record trip -> start screen
snap f7-09-trip
click $START 1.2
click $DOWN; click $DOWN; click $DOWN; click $DOWN                     # End trip
snap f7-10-trip-menu
click $DOWN; click $DOWN                # Spot reminder
snap f7-11-reminder
click $BACK 1.2

run_app dist/instinct2.prg instinct2 monkeydo-instinct2
sleep 6
snap i2-01-home
exit 0
