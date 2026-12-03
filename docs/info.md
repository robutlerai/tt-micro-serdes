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

All values below are transistor-level simulations (SIMULATED) or the behavioural twin fitted to them (TWIN). Corners:
typical is tt, 25 C, 3.3 V; slow is ss, 125 C, 3.0 V; fast is ff, -40 C, 3.6 V.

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

### Oscillator ranges (SIMULATED)

| Corner | 5 stages, TRIM 0 to 7 | 3 stages, TRIM 0 to 7 | Rates that cannot be set |
|---|---|---|---|
| typical | 0.62 to 1.27 GHz, every code | 1.63 to 1.99 GHz, codes 1 to 7 | 1.27 to 1.63 GHz |
| slow | 0.53 to 0.81 GHz, every code | 0.95 to 1.24 GHz, every code | 0.81 to 0.95 GHz |
| fast | 0.66 to 1.83 GHz, every code | 2.56 to 2.91 GHz, codes 2 to 7 | 1.83 to 2.56 GHz |

Some low TRIM codes of the 3-stage range do not oscillate. The frequency counter reads 0 there and the host skips
them.

### Link rate (SIMULATED)

| Corner | Highest error-free rate of the link | Nearest settings below and above it |
|---|---|---|
| typical | 1.70 Gb/s | 1.63 Gb/s passes, 1.77 Gb/s fails |
| slow | 1.04 Gb/s | 0.95 Gb/s passes, 1.08 Gb/s fails |
| fast | between 2.1 and 2.4 Gb/s | 1.83 Gb/s passes, 2.56 Gb/s fails: the limit is only bounded at this corner |

The link locks at every corner in the 5-stage range, and the eye monitor runs at or below 0.8 of the limit at every
corner.

### Eye monitor resolution (SIMULATED)

| Quantity | typical | slow | fast |
|---|---|---|---|
| Phase step (one delay-line tap) | 108 ps | 169 ps | 75 ps |
| Phase span (8 taps) | 0.86 ns | 1.35 ns | 0.60 ns |
| Threshold step near zero | 42 mV per code | 36 mV | 47 mV |
| Threshold range | -0.81 to +0.91 V | -0.60 to +0.83 V | -1.10 to +0.93 V |
| Code of zero threshold | 40 to 41 | 40 to 41 | 40 to 41 |
| Signal level at the slicer | +-0.69 V | +-0.87 V | +-0.61 V |

The threshold against code is not a straight line: codes 0 to 15 sit at the lower end of the range and the step
shrinks below code 24. The host converts codes to volts with the simulated curve (`host/twin_tables.py`). At the
slow corner the lower end of the range lies inside the signal level, so the bottom of the eye is not reached there.
The ladder is the 6-bit R-2R cell with 5 kohm units; the same cell simulated as a DAC is monotonic with an integral
error of at most 0.47 LSB.

### Eye and predicted eye map (SIMULATED)

![Simulated eye and predicted eye map, typical corner](eye-nrz-tt.png)

![Simulated eye and predicted eye map, slow corner](eye-nrz-ss.png)

Left: the simulated differential voltage at the slicer input, two bit periods overlaid, at 0.8 of that corner's
highest error-free rate. Right: the map the eye monitor is predicted to read from that waveform: the error count
over 127 bits at each of the 8 sampling phases and 64 threshold codes, using the simulated threshold of each code.
Dark is error-free. A threshold below the low level makes the slicer read a constant one, which the checker counts
as errors (the bright floor at the typical corner); a threshold above the high level reads a constant zero, which it
does not, so the host tells that case apart with the count of received ones. At the slow corner the threshold range
ends inside the signal level, so the floor is not reached. The measured maps from silicon will be shown beside these.

## How we measure

| Measurement | The host writes | The host reads | Script | Reconstruction | SIMULATED | TWIN | Silicon |
|---|---|---|---|---|---|---|---|
| Oscillator frequency | reg 0 = on + RANGE, reg 1 = TRIM + SRC 3; a window of N `clk` cycles | count, overflow | `host/serdes_host.py` `osc_hz`, `rates` | 16 x count / window time; a count of 0 is a code that does not oscillate | table above | same table | |
| Lock | reg 0 = on, slow range, TAP; reg 1 = TRIM + SRC 0; window with the centre threshold code 41 | count, zero flag; then SRC 2 and the count again | `serdes_host.py` `passes` | locked when the error count is 0 and the ones count is between 20 % and 80 % of the bits, at some tap | locks in the 5-stage range at every corner | locks at every 5-stage setting, three corners | |
| Rate limit | every oscillating setting in frequency order, each tested as for lock | counts | `serdes_host.py` `max_rate`, `host/eye_scan.py` | the last passing and the first failing rate bracket the limit | 1.70 / 1.04 / 2.1 to 2.4 Gb/s | brackets 1.62 to 1.77, 0.94 to 1.07, 1.83 to 2.54 Gb/s | |
| 2D eye | for each TAP 0 to 7 and threshold code 0 to 63: a window with SRC 0, then with SRC 2 | error count and ones count per point | `serdes_host.py` `eye_scan`, `eye_opening`; `host/eye_scan.py` | a point is open when it has no errors and the stream toggles; width in taps x the tap step, height in volts from the threshold curve | level +-0.69 V typical | at 1.26 Gb/s typical: 6 taps wide, 1.30 V high; at 1.43 Gb/s fast: 6 taps, 1.14 V | |

The host scripts take a transport: `twin` (the behavioural twin, `host/twin_model.py`) or the Tiny Tapeout demo
board. The same calls run on both.

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Run `python3 host/eye_scan.py --transport twin`
for the twin's rate sweep and eye, or the same script with the board transport on silicon. By hand: write register 0
= 0x02 (link on, 5-stage range, tap 0) and register 1 = 0x1F (TRIM 7, oscillator cycles), open a window of 8 `clk`
cycles at 10 MHz and read the count: about 67 at the typical corner (1.27 GHz).

## External hardware

None.
