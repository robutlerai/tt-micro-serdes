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

Result columns headed "REDA (post-layout)" hold transistor-level simulations by REDA's circuit simulator of the layout
as drawn: the routed tile extracted with the resistance and capacitance of every wire, the supply and ground wiring
included, and with the standard-cell block that drives the controls. No number from another source stands in for
them. The threshold-against-code
curve is a schematic-level simulation of the slicer and is marked so. Corners: typical is tt, 25 C, 3.3 V; slow is ss,
125 C, 3.0 V; fast is ff, -40 C, 3.6 V.

### Power

**1.54 mA in reset (tt)**, and 8.2 mA with the link running at the top rate (tt), post-layout simulation of the extracted
tile.

This tile is not power-gated: the supply stays on in reset. A power-gated version is the next revision.

| Post-layout simulation, whole tile | typical (tt, 25 C, 3.3 V) | slow (ss, 125 C, 3.0 V) | fast (ff, -40 C, 3.6 V) |
|---|---|---|---|
| Running: link and oscillator on at the top rate (3 stages, TRIM 7) | 8.2 mA | 5.5 mA | 11.3 mA |
| In reset, or with register 0 bit 1 clear | 1.54 mA | running | running |
| Oscillator start after the `clk` edge of the write that turns it on | 5.1 ns | 8.9 ns | 3.4 ns |

Register 0 bit 1 starts and stops the ring oscillator, and everything clocked from it stops with it: the clock
buffers, the generator, the delay line, the slicer, the checker and the event select. Reset clears the bit. What
stays on is the reset current: the bias, the driver's two tail currents (a current-mode driver draws them whether or
not the data toggles), the oscillator's current reference, the threshold ladder, the divide-by-16 (its dynamic
flip-flops run on their own without a clock) and the standard-cell block. There are no switch cells and no switched
supply rail.

![Power-down block diagram: what register 0 bit 1 stops and what stays powered](serdes-power-down.png)

![Layout of the tile from the submitted GDS, blocks named](serdes-layout.png)

The tile as drawn, 151.2 x 66.64 um, rendered from the submitted GDS: n-well, active, poly and Metal1 to Metal3, with
each block's outline and name. The analog blocks fill the left two thirds and the standard-cell block the right
third; the horizontal Metal3 bands are the power rows.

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

### Oscillator ranges

| Corner | 5 stages, TRIM 0 to 7, REDA (post-layout) | 3 stages, TRIM 0 to 7, REDA (post-layout) | Rates that cannot be set | Supply current at the top rate, REDA (post-layout) |
|---|---|---|---|---|
| typical | 0.295 to 0.725 GHz, every code | 0.759 to 1.109 GHz, codes 1 to 7 | 0.725 to 0.759 GHz | 8.2 mA |
| slow | 0.316 to 0.478 GHz, every code | 0.495 to 0.727 GHz, every code | 0.478 to 0.495 GHz | 5.5 mA |
| fast | 0.245 to 0.947 GHz, every code | 1.090 to 1.461 GHz, codes 2 to 7 | 0.947 to 1.090 GHz | 11.3 mA |

The two ranges are meant to meet, and the frequency counter is how the host finds out where they do on a given chip.
A TRIM code that does not oscillate reads a count of 0 and the host skips it: TRIM 0 of the 3-stage range at the
typical corner, TRIM 0 and 1 of the 3-stage range at the fast corner. The oscillator starts 5.1 ns (typical), 8.9 ns
(slow) or 3.4 ns (fast) after the `clk` edge of the write that turns it on.

### Link rate

| Corner | Highest rate the oscillator sets, REDA (post-layout) | Link at that rate, 8 sampling taps, REDA (post-layout) |
|---|---|---|
| typical | 1.109 Gb/s (3 stages, TRIM 7) | error-free at 7 of the 8 sampling taps; tap 4 is the sampling point on the data edge at the top rate |
| slow | 0.727 Gb/s (3 stages, TRIM 7) | error-free at all 8 taps |
| fast | 1.461 Gb/s (3 stages, TRIM 7) | error-free at all 8 taps |

At the top of the 5-stage range (TRIM 7) the link is error-free at all 8 taps at the typical and fast corners, and at
7 of the 8 at the slow corner (tap 7 lies on the data edge there). Error-free means no error counted and a count of
received ones between 25 % and 75 % of the bits.

The tile can test the link only at rates its own oscillator sets. When the link is error-free at every setting, the
oscillator's top rate is a lower bound for the link, not its limit.

### Eye monitor resolution

| Quantity | typical | slow | fast |
|---|---|---|---|
| Phase step (one delay-line tap), REDA (post-layout) | 106 to 216 ps, mean 151 ps | 172 to 335 ps, mean 236 ps | 72 to 151 ps, mean 106 ps |
| Phase span (tap 0 to tap 7), REDA (post-layout) | 1.06 ns | 1.65 ns | 0.74 ns |
| Phase span in bit periods at the oscillator's top rate, REDA (post-layout) | 1.18 | 1.20 | 1.09 |
| Receiver clock duty at the top rate, all taps, REDA (post-layout) | 0.45 to 0.47 | 0.46 to 0.49 | 0.46 to 0.49 |
| Signal level at the slicer (settled, plus and minus), REDA (post-layout) | 0.58 V | 0.88 V | 0.41 V |
| Data edge at the slicer, 20 to 80 %, REDA (post-layout) | 149 ps | 157 ps | 98 ps |
| Threshold step near zero (schematic-level simulation of the slicer) | 42 mV per code | 36 mV | 47 mV |
| Threshold range (schematic-level simulation of the slicer) | -0.81 to +0.91 V | -0.60 to +0.83 V | -1.10 to +0.93 V |
| Code of zero threshold (schematic-level simulation of the slicer) | 40 to 41 | 40 to 41 | 40 to 41 |

The taps are not evenly spaced: each tap's delay depends on its own wiring. The host uses a sampling instant per tap
(`host/twin_tables.py`, `tapx`), not a constant step. The 8 taps cover more than one bit period at the oscillator's
top rate, so the scan crosses the data edge there.

The threshold against code is not a straight line: codes 0 to 15 sit at the lower end of the range and the step
shrinks below code 24. The host converts codes to volts with the simulated curve (`host/twin_tables.py`). At the
typical and fast corners the range reaches past the signal level on both sides. At the slow corner the lower end of
the range (-0.60 V) lies inside the signal level (0.88 V), so the bottom of the eye is not reached there.
The ladder is the 6-bit R-2R cell with 5 kohm units; the same cell simulated as a DAC is monotonic with an integral
error of at most 0.47 LSB.

### Eye map

The eye monitor reads an error count at each of the 8 sampling taps and 64 threshold codes. A threshold below the
low level makes the slicer read a constant one, which the checker counts as errors; a threshold above the high level
reads a constant zero, which it does not, so the host tells that case apart with the count of received ones. A tap
that samples on the data edge shows errors at every code. REDA (post-layout), at the oscillator's top rate and the
centre code 40: no errors at taps 0 to 3 and 5 to 7 and errors at tap 4 (typical), no errors at any tap
(slow and fast). The full 8 x 64 map is not simulated point by point on the layout; the twin draws it from the tables above.
The measured maps from silicon will be shown beside it.

### Start-up and counting

The tile is simulated whole, through its pins, with the standard cells that drive the controls: an oscillator-count
window, a received-ones window and an error window, each read back through the counter, with the 3-stage range at
TRIM 7. Result, REDA (post-layout), at all three corners: the error window reads 0 with the zero flag set; the
received-ones window reads 2 (typical) and 3 (slow and fast), the counts of the events that reach the counter; the
oscillator-count window reads 5 (typical), 5 (slow) and 7 (fast), and the oscillator rate measured inside the tile
agrees with the table above to within about 2 %. An event that arrives as the window closes may or may not be counted, so a reading is good to one count, 16 events;
a longer window makes that small.

After power-up, run one oscillator-count window before the first error window: the divide-by-16 in front of the
counter holds no defined state until it has been clocked once.

### Supply wiring and operating limits

The fast block draws its supply through Metal2 straps from the four Metal3 power rows. The current density in that
wiring was solved on the routed layout (a sheet-current solve: the VDD and VSS metal and vias as a resistor sheet on a
40 nm grid, fed with each block's own supply current at the oscillator's top rate) and is given as a multiple of the
kit's limits: for the time-average (DC) current 0.67 mA/um of metal width and 0.18 mA per via cut, and for the rms
current the kit's bi-directional limits, 1.00 mA/um and 0.28 mA per cut. A figure of 1.0 is the limit. The block
currents are REDA (post-layout) simulations of the extracted layout with the supply wiring held at its nominal
voltage: 13.4 mA in total at the fast corner and 9.0 mA at the typical corner. With the drop in the supply wiring
included the tile draws 15 % and 8 % less (11.3 mA and 8.2 mA), so the figures below are the upper side.

Worst figure per block, wherever it falls in the block's supply wiring (its rails, its pin and the last 0.4 um of
wiring onto the pin):

| Block | Supply | Fast corner, DC | Fast corner, rms | Typical corner, DC |
|---|---|---|---|---|
| generator b | VSS, at its pin | 5.24 | 4.92 | 3.51 |
| RX clock buffer 2 | VSS | 4.34 | 3.82 | 2.78 |
| ring oscillator | VDD | 3.80 | 2.56 | 2.63 |
| slicer | VDD | 3.78 | 3.36 | 2.42 |
| checker 1 | VDD | 3.56 | 3.01 | 2.32 |
| delay line: the Metal2 strap feeding its VDD columns | VDD | 3.55 | 2.39 | 2.30 |
| TX clock buffer 2 | VSS | 3.39 | 3.07 | 2.12 |
| driver | VSS | 2.35 | 2.20 | 2.24 |
| bias | VSS | 2.14 | 1.92 | 2.04 |
| TX clock buffer 1 | VDD | 2.09 | 1.69 | 1.45 |
| checker 3 | VDD | 2.05 | 1.79 | 1.34 |
| delay line: its own rails and vias | VDD | 1.82 | 1.23 | 1.18 |

Every other block is at or under 1.65 at the fast corner (generator a 1.65, checker 2 1.36, divider b 1.26, RX clock
buffer 1 1.08, ladder switches 1.05; the rest under 1.0). Inside the delay line every via is under 1.0 (VSS 0.41, VDD
0.37) and its VSS wiring is at 0.78 or under. The top-level wiring between the power rows and the blocks is at 1.36
(DC) and 1.25 (rms) or under at the fast corner, and the standard-cell block's supply wiring at 0.60 and 0.89.

The supply bounce while the link runs at the oscillator's top rate, REDA (post-layout), the whole tile, worst block,
peak and average over the window: VDD drop 0.15 V and 0.08 V (fast; the checkers), 0.10 V and 0.06 V (typical),
0.08 V and 0.05 V (slow). The ground of the fast block rises by the same amount at every block, 0.25 V peak and
0.18 V average (fast), 0.16 V and 0.13 V (typical), 0.11 V and 0.09 V (slow): that is the tile's ground connection
to its supply pin, not the wiring of any one block. The link is error-free with this bounce at all three corners.

Operating limits. In the blocks listed above the supply wiring of the fast block carries more current density than
the foundry's rating. Turn the link and the oscillator on only for a measurement, at room temperature, and turn them
off between measurements. Register 0 bit 1 starts and stops the oscillator and the link, which carry most of the
current. The tile is not power-gated: with that bit clear, and in reset, it still draws 1.54 mA at the typical corner
(REDA (post-layout), whole tile, settled; the other corners are in the power table at the top). The divider
chain runs on its own in reset while the oscillator is stopped. A window of 8 `clk` cycles at 10 MHz (0.8 us) reads
the oscillator, and a complete 8 x 64 eye scan with two 1 ms windows per point keeps the link on for about one
second. The fast corner figures (3.6 V, -40 C) are the highest currents; the typical corner (3.3 V, 25 C) is about a
third lower, and a lower TRIM code or the 5-stage range lowers the current of the oscillator, the clock buffers and
the delay line.

## How we measure

| Measurement | The host writes | The host reads | Script | Reconstruction | REDA (post-layout) | Twin | Silicon |
|---|---|---|---|---|---|---|---|
| Oscillator frequency | reg 0 = on + RANGE, reg 1 = TRIM + SRC 3; a window of N `clk` cycles | count, overflow | `host/serdes_host.py` `osc_hz`, `rates` | 16 x count / window time; a count of 0 is a code that does not oscillate | table above; whole tile through the pins: 5 / 5 / 7 counts in the test window (typical / slow / fast) | its own table, read through the counter in 16-event steps: top 1.054 / 0.696 / 1.487 GHz | |
| Lock | reg 0 = on, slow range, TAP; reg 1 = TRIM + SRC 0; window with the centre threshold code 41 | count, zero flag; then SRC 2 and the count again | `serdes_host.py` `passes` | locked when the error count is 0 and the ones count is between 20 % and 80 % of the bits, at some tap | error-free with the ones count in range at 7 or 8 of the 8 taps at TRIM 7 of both ranges, three corners | locks at every setting that oscillates, three corners | |
| Rate limit | every oscillating setting in frequency order, each tested as for lock | counts | `serdes_host.py` `max_rate`, `host/eye_scan.py` | the last passing and the first failing rate bracket the limit; when every setting passes, the top rate is a lower bound | every tested setting passes at some tap: lower bound 1.109 / 0.727 / 1.461 Gb/s (typical / slow / fast) | every setting passes: last pass 1.05 / 0.70 / 1.49 Gb/s, no first fail | |
| 2D eye | for each TAP 0 to 7 and threshold code 0 to 63: a window with SRC 0, then with SRC 2 | error count and ones count per point | `serdes_host.py` `eye_scan`, `eye_opening`; `host/eye_scan.py` | a point is open when it has no errors and the stream toggles; width in taps (each tap's sampling instant), height in volts from the threshold curve | at code 40: open at 7 of 8 taps (typical; tap 4 on the data edge), 8 of 8 (slow, fast); level 0.58 V typical | at the top rate and code 41: open at 6 of 8 taps (typical, fast; taps 4 and 5 next to the data edge), 8 of 8 (slow); 4 taps wide, 0.81 V high typical | |

The host scripts take a transport: `twin` (the behavioural twin, `host/twin_model.py`) or the Tiny Tapeout demo
board. The same calls run on both. The twin's tables (`host/twin_tables.py`) are used by the
scripts. They are not yet refitted to this page: the twin's oscillator rates differ from this page's by up to 9 %
(typically 3 to 8 % lower), and its results are listed in their own column above. The twin places each tap's sampling instant with a
slicer delay fitted to the simulated tap results, and its sampling jitter is a little wider than the simulated one, so
next to the data edge it marks one tap more than the simulation does.

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Run `python3 host/eye_scan.py --transport twin`
for the twin's rate sweep and eye, or the same script with the board transport on silicon. By hand: write register 0
= 0x02 (link on, 5-stage range, tap 0) and register 1 = 0x1F (TRIM 7, oscillator cycles), open a window of 8 `clk`
cycles at 10 MHz and read the count: the oscillator frequency is 16 x count / 800 ns.

## External hardware

None.
