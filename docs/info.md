## How it works

This micro tile is a serializer/deserializer (SerDes) test with an on-chip eye monitor. A fast block runs far above
the pin rate: a ring oscillator clocks a PRBS-7 generator (pseudo-random bit sequence, x^7 + x^6 + 1), a current-mode
driver sends the bits over an on-chip differential channel, a clocked slicer samples them and a self-synchronising
checker compares every bit with the one it predicts from the previous seven. No analog pins are used: every
measurement is a count of fast events during a window that the host times in `clk` cycles.

The eye monitor has two knobs. The sampling phase is one of 8 taps of a delay line in the receiver clock. The
decision threshold comes from a 6-bit resistor ladder: the slicer has a second input pair, with the ladder voltage on
one side and a fixed reference on the other, so the ladder code sets a differential offset. For each phase and
threshold the host reads an error count and a received-ones count. The grid of 8 x 64 points is the 2D eye.

The oscillator has two ranges, a ring of 5 stages and a ring of 3 stages, and a 3-bit current setting (TRIM) in each.
A frequency counter (the same event counter, counting oscillator cycles) tells the host the rate of every setting.

All values below are post-layout: transistor-level simulations of the extracted layout (the routed tile with its
wiring capacitance and the standard-cell block that drives the controls), marked SIMULATED, or the behavioural twin
fitted to them (TWIN). The one exception is the threshold-against-code curve, which is a schematic-level
simulation of the slicer and is marked so. Corners: typical is tt, 25 C, 3.3 V; slow is ss, 125 C, 3.0 V; fast is ff, -40 C, 3.6 V.

### Pins

The host changes `ui_in` only while `clk` is low.

| `ui_in` | Cycle | Meaning |
|---|---|---|
| `[7:6]` = 01 | write | register `ui_in[5]` follows `ui_in[4:0]` while `clk` is high |
| `[7]` = 1 | window | the event counter runs; `ui_in[5:0]` is the threshold code for as long as the window is held |
| `[7:6]` = 00 | read | `ui_in[0]` = 0: `uo_out` = count; `ui_in[0]` = 1: `uo_out[7:5]` = zero, overflow, window open |

| Register | Bits | Meaning |
|---|---|---|
| 0 | `[4:2]` TAP | sampling phase, delay-line tap 0 to 7 |
| 0 | `[1]` | link and oscillator on |
| 0 | `[0]` RANGE | 0: ring of 5 stages (slow range), 1: ring of 3 stages (fast range) |
| 1 | `[4:2]` TRIM | oscillator current, 7 = fastest |
| 1 | `[1:0]` SRC | counted events: 0 bit errors, 2 received ones, 3 oscillator cycles |

One count is 16 events. The counter is 8 bits with an overflow flag. The count clears when the window opens. The
generator restarts from its start state at every window, and the checker locks within a few tens of bits.

### Oscillator ranges (SIMULATED, post-layout)

| Corner | 5 stages, TRIM 0 to 7 | 3 stages, TRIM 0 to 7 | Rates that cannot be set | Supply current at the top rate |
|---|---|---|---|---|
| typical | 0.30 to 0.76 GHz, every code | 0.83 to 1.19 GHz, codes 1 to 7 | 0.76 to 0.83 GHz | 9.5 mA |
| slow | 0.32 to 0.50 GHz, every code | 0.52 to 0.76 GHz, every code | 0.50 to 0.52 GHz | 6.1 mA |
| fast | 0.26 to 1.04 GHz, every code | 1.20 to 1.66 GHz, codes 2 to 7 | 1.04 to 1.20 GHz | 14.0 mA |

Some low TRIM codes of the 3-stage range do not oscillate. The frequency counter reads 0 there and the host skips
them. The oscillator starts about 5 ns (typical), 9 ns (slow) or 3.5 ns (fast) after the `clk` edge of the write that
turns it on.

### Link rate (SIMULATED, post-layout)

| Corner | Highest rate the oscillator can set | Link at that rate | Link with an ideal clock in place of the oscillator |
|---|---|---|---|
| typical | 1.19 Gb/s | error-free at 7 of the 8 sampling taps; the eighth lies on the data edge | passes 1.70 Gb/s, fails 1.90 Gb/s |
| slow | 0.76 Gb/s | error-free at all 8 taps | passes 1.12 Gb/s, fails 1.20 Gb/s |
| fast | 1.66 Gb/s | error-free at 7 of the 8 taps; the eighth lies on the data edge | passes 2.2 Gb/s, marginal at 2.6 Gb/s, fails 3.0 Gb/s |

The link is error-free at every setting the oscillator has, so on this tile the oscillator's top rate is a lower
bound for the link, not its limit: the rate at which the link stops lies above what the oscillator reaches, and the
tile cannot measure it. The last column comes from a simulation in which an ideal clock replaces the oscillator; it
is not a measurement the tile can make.

### Eye monitor resolution (SIMULATED, post-layout)

| Quantity | typical | slow | fast |
|---|---|---|---|
| Phase step (one delay-line tap) | 80 to 220 ps, mean 139 ps | 130 to 340 ps, mean 219 ps | 60 to 160 ps, mean 99 ps |
| Phase span (8 taps) | 0.97 ns | 1.53 ns | 0.69 ns |
| Phase span in bit periods at the oscillator's top rate | 1.15 | 1.17 | 1.15 |
| Receiver clock duty at the top rate, all taps | 0.51 to 0.53 | 0.51 to 0.52 | 0.52 to 0.54 |
| Signal level at the slicer | +-0.68 V | +-0.93 V | +-0.58 V |
| Data edge at the slicer, 20 to 80 % | 140 ps | 150 ps | 120 ps |
| Threshold step near zero (schematic-level simulation of the slicer) | 42 mV per code | 36 mV | 47 mV |
| Threshold range (schematic-level simulation of the slicer) | -0.81 to +0.91 V | -0.60 to +0.83 V | -1.10 to +0.93 V |
| Code of zero threshold (schematic-level simulation of the slicer) | 40 to 41 | 40 to 41 | 40 to 41 |

The taps are not evenly spaced: each tap's delay depends on its own wiring. The host uses the simulated sampling
instant of each tap (`host/twin_tables.py`, `tapx`), not a constant step. The 8 taps cover more than one bit period at
every rate the oscillator can set, so the scan always crosses the data edge.

The threshold against code is not a straight line: codes 0 to 15 sit at the lower end of the range and the step
shrinks below code 24. The host converts codes to volts with the simulated curve (`host/twin_tables.py`). At the
slow corner the range lies inside the signal level, so neither the top nor the bottom of the eye is reached there.
On the extracted layout, at the typical corner and 0.76 Gb/s, codes 24 to 50 read error-free, codes 0 and 16 read a
constant one and codes 56 and 63 read a constant zero, as the curve predicts. The ladder is the 6-bit R-2R cell with
5 kohm units; the same cell simulated as a DAC is monotonic with an integral error of at most 0.47 LSB.

### Eye and predicted eye map (SIMULATED, post-layout)

![Simulated eye and predicted eye map, typical corner](eye-nrz-tt.png)

![Simulated eye and predicted eye map, slow corner](eye-nrz-ss.png)

Left: the simulated differential voltage at the slicer input on the extracted layout, two bit periods overlaid, at
the oscillator's top rate of that corner; the red lines are the sampling instants of the 8 taps. Right: the map the
eye monitor is predicted to read from that waveform: the error count over 127 bits at each of the 8 sampling taps
and 64 threshold codes, using the simulated threshold of each code. Dark is error-free. A threshold below the low
level makes the slicer read a constant one, which the checker counts as errors (the bright floor at the typical
corner); a threshold above the high level reads a constant zero, which it does not, so the host tells that case
apart with the count of received ones. A tap that samples on the data edge shows errors at every code (tap 4 at the
typical corner). At the slow corner the threshold range ends inside the signal level, so the floor is not reached.
The measured maps from silicon will be shown beside these.

### Start-up and counting (SIMULATED, post-layout)

Simulated on the whole extracted tile through its pins, with the standard cells that drive the controls: an
oscillator-count window, a received-ones window and an error window read back the counts the fast block produced
(for example 78 oscillator cycles in the window and 3 more before the window closes give a count of 5); an
error-free window reads 0 with the zero flag set, and closing the window with every pin changing at once lets no
error event through. The window closes within 3 ns of the pin edge, so up to 3 more oscillator cycles are counted
at the close. The event counter on its own counts correctly up to 150 MHz (typical), 80 MHz (slow) and 200 MHz
(fast) at its clock input; the fastest event clock the tile produces is 75, 48 and 105 MHz.

After power-up, run one oscillator-count window before the first error window: the divide-by-16 in front of the
counter holds no defined state until it has been clocked once.

## How we measure

| Measurement | The host writes | The host reads | Script | Reconstruction | SIMULATED | TWIN | Silicon |
|---|---|---|---|---|---|---|---|
| Oscillator frequency | reg 0 = on + RANGE, reg 1 = TRIM + SRC 3; a window of N `clk` cycles | count, overflow | `host/serdes_host.py` `osc_hz`, `rates` | 16 x count / window time; a count of 0 is a code that does not oscillate | table above | same table | |
| Lock | reg 0 = on, slow range, TAP; reg 1 = TRIM + SRC 0; window with the centre threshold code 41 | count, zero flag; then SRC 2 and the count again | `serdes_host.py` `passes` | locked when the error count is 0 and the ones count is between 20 % and 80 % of the bits, at some tap | locks at every setting that oscillates, both ranges, three corners | locks at every setting that oscillates, three corners | |
| Rate limit | every oscillating setting in frequency order, each tested as for lock | counts | `serdes_host.py` `max_rate`, `host/eye_scan.py` | the last passing and the first failing rate bracket the limit; when every setting passes, the top rate is a lower bound | every setting passes: lower bound 1.19 / 0.76 / 1.66 Gb/s | every setting passes: last pass 1.19 / 0.75 / 1.66 Gb/s, no first fail | |
| 2D eye | for each TAP 0 to 7 and threshold code 0 to 63: a window with SRC 0, then with SRC 2 | error count and ones count per point | `serdes_host.py` `eye_scan`, `eye_opening`; `host/eye_scan.py` | a point is open when it has no errors and the stream toggles; width in taps (each tap's simulated sampling instant), height in volts from the threshold curve | level +-0.68 V typical | at 1.19 Gb/s typical: 4 taps wide, 1.30 V high; at 1.66 Gb/s fast: 4 taps, 1.05 V | |

The host scripts take a transport: `twin` (the behavioural twin, `host/twin_model.py`) or the Tiny Tapeout demo
board. The same calls run on both.

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Run `python3 host/eye_scan.py --transport twin`
for the twin's rate sweep and eye, or the same script with the board transport on silicon. By hand: write register 0
= 0x02 (link on, 5-stage range, tap 0) and register 1 = 0x1F (TRIM 7, oscillator cycles), open a window of 8 `clk`
cycles at 10 MHz and read the count: about 40 at the typical corner (0.76 GHz).

## External hardware

None.
