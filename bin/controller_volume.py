#!/usr/bin/env python3
#
# Guide button (Steam/PS/Xbox) + D-pad up/down changes the volume.
# Reads the controllers directly, because Steam's chord key presses don't
# reach sway when Steam runs in gamescope.

import select
import subprocess

import evdev
from evdev import ecodes

controllers = {}  # path -> device
guide_held = {}  # path -> bool
skipped = set()  # paths that aren't controllers

while True:
    # Pick up controllers connected since the last pass
    paths = evdev.list_devices()
    skipped &= set(paths)  # forget unplugged devices, their paths get reused
    for path in paths:
        if path in controllers or path in skipped:
            continue
        skipped.add(path)
        try:
            device = evdev.InputDevice(path)
        except OSError:  # no permission (e.g. Steam's virtual pads)
            continue
        caps = device.capabilities()
        axes = [axis for axis, _ in caps.get(ecodes.EV_ABS, [])]
        if ecodes.BTN_MODE in caps.get(ecodes.EV_KEY, []) and ecodes.ABS_HAT0Y in axes:
            controllers[path] = device
            guide_held[path] = False
            skipped.discard(path)
        else:
            device.close()

    ready, _, _ = select.select(list(controllers.values()), [], [], 2)
    for device in ready:
        try:
            events = list(device.read())
        except OSError:  # disconnected
            del controllers[device.path], guide_held[device.path]
            continue
        for event in events:
            if event.type == ecodes.EV_KEY and event.code == ecodes.BTN_MODE:
                guide_held[device.path] = event.value != 0
            elif event.type == ecodes.EV_ABS and event.code == ecodes.ABS_HAT0Y and guide_held[device.path]:
                if event.value == -1:
                    subprocess.run(["swayosd-client", "--output-volume", "raise", "--max-volume", "100"])
                elif event.value == 1:
                    subprocess.run(["swayosd-client", "--output-volume", "lower"])
