#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Run the rate sweep and the eye monitor. usage: eye_scan.py [--transport twin|board] [--corner tt|ss|ff] [--out DIR]"""
import argparse, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from serdes_host import Serdes, TwinTransport, BoardTransport, threshold_v

ap = argparse.ArgumentParser()
ap.add_argument("--transport", default="twin"); ap.add_argument("--corner", default="tt"); ap.add_argument("--out", default="out")
a = ap.parse_args()
x = TwinTransport(a.corner) if a.transport == "twin" else BoardTransport()
s = Serdes(x)
os.makedirs(a.out, exist_ok=True)
label = "TWIN" if a.transport == "twin" else "MEASURED"
rate = s.max_rate()
ff = rate["first_fail"]
print(f"{label} rate limit: last pass {rate['last_pass'] / 1e9:.2f} Gb/s, first fail " + (f"{ff / 1e9:.2f} Gb/s" if ff else "none (no limit found)"))
# the eye at the fastest passing setting at or below 0.8 x the last passing rate
ok = [(hz, path, trim) for hz, path, trim, p in rate["sweep"] if p and hz <= 0.8 * rate["last_pass"]] or [r[:3] for r in rate["sweep"] if r[3]][:1]
hz, path, trim = ok[-1]
scan = s.eye_scan(path, trim)
w, h = Serdes.eye_opening(scan)
codes = [c for c in range(64) if any(scan["errors"][c][p] == 0 and 0.2 * scan["bits"] < scan["ones"][c][p] < 0.8 * scan["bits"] for p in range(8))]
height_v = threshold_v(max(codes), a.corner) - threshold_v(min(codes), a.corner) if codes else 0.0
print(f"{label} eye at {hz / 1e9:.2f} Gb/s: width {w} taps, height {h} codes = {height_v:.2f} V")
json.dump({"label": label, "corner": a.corner, "rate": rate, "eye": {"rate_hz": hz, "path": path, "trim": trim, "width_taps": w, "height_codes": h, "height_v": height_v, **scan}},
          open(os.path.join(a.out, f"eye-{label.lower()}-{a.corner}.json"), "w"))
