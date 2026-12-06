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

The analog blocks sit behind on-chip power switches and are switched off whenever the link is disabled (register 0 bit 1 clear).

Result columns headed "REDA (post-layout)" hold transistor-level simulations by REDA's circuit simulator of the layout
as drawn: the routed tile extracted with the resistance and capacitance of every wire, the supply and ground wiring
and the power switches included, and with the standard-cell block that drives the controls. No number from another
source stands in for them. The extraction does not include the junction between the n-wells and the substrate; that
leakage is estimated separately and marked so. The threshold-against-code curve is a schematic-level simulation of
the slicer and is marked so. Corners: typical is tt, 25 C, 3.3 V; slow is ss, 125 C, 3.0 V; fast is ff, -40 C, 3.6 V.

### Power

**2.0 nA for the whole tile with the link disabled (register 0 bit 1 clear) and `clk` stopped (tt)**, and 7.06 mA with the link running at the top rate (tt).
Reset clears the enable bit, so the same switches turn off.

![Supply current of the whole tile through switch-on and switch-off, linear and log scale, three corners](power-on-off-current.png)

The supply current of the whole tile, REDA (post-layout), as the host turns the link on (register 0 bit 1 set, at the
`clk` edge at 220 ns) and off again (the bit cleared, at the `clk` edge at 703 ns). Bold: the current averaged over
20 ns centred on each point. Faint: every solver point (on the log panel only
until 5 ns after turn-off; later raw points alternate by up to a few uA, which is simulator ringing). Off, the current falls to the leakage floor and stays there; the run
continues to 30.7 us and the off value is the average over its last 5.7 us. Counting the n-well junction leakage,
off is about 3,500,000 times lower than running at the typical corner.

| Whole tile | typical (tt, 25 C, 3.3 V) | slow (ss, 125 C, 3.0 V) | fast (ff, -40 C, 3.6 V) | Source |
|---|---|---|---|---|
| Running: link and oscillator on at the top rate (3 stages, TRIM 7) | 7.06 mA | 4.75 mA | 10.9 mA | REDA (post-layout), average from 350 to 700 ns |
| Off: register 0 bit 1 clear, `clk` stopped | 1.90 nA | 3.09 nA | 2.06 nA | REDA (post-layout), average from 25 to 30.7 us |
| N-well to substrate junction leakage, not in the extracted netlist (add it to the row above) | 0.11 nA | 0.85 nA | 1.25 nA | estimate from the drawn area of the always-on n-wells with the foundry diode model, not simulated on the tile |
| Wake time: both switched rails at 95 % of supply after the `clk` edge that enables them | 7.3 ns | 12.8 ns | 4.7 ns | REDA (post-layout) |
| Highest supply current while the switched rails charge | 9.8 mA | 6.4 mA | 15.4 mA | REDA (post-layout), every solver point |

The extracted netlist leaves out the junction between the n-wells and the substrate. Estimated from the drawn area of
the always-on wells, it adds about 0.11 / 0.85 / 1.25 nA (typical / slow / fast), which puts the off current at about
2.0 / 3.9 / 3.3 nA.

![Power gating block diagram: the power switch, what it turns off and what stays on](power-gating.png)

Register 0 bit 1 turns the link on. The standard-cell block combines it with `rst_n`: the analog supply is on only
when the bit is set and the tile is out of reset, so reset always switches it off. The power switches are PMOS
transistors between the tile supply and two switched rails, one for the receive side and the oscillator (slicer,
threshold ladder, checkers, event select, oscillator, two dividers) and one for the transmit side (driver,
generators, bias, two dividers). What stays on the tile supply is the standard-cell block, the delay line and the
four clock buffers: with the oscillator off they have no clock and only leak. While the switch is off, a transistor on
each switched rail pulls it to ground, a third pulls the oscillator output low (it drives the first stage of the delay
line and the transmit clock buffer, both on the tile supply), and the standard-cell block gates the event line from
the switched side with the enable before it reaches the counter's clock, and holds the oscillator's two range enables
off.

![Layout of the tile from the submitted GDS, power switches marked](layout-power-switches.png)

The tile as drawn, 151.2 x 66.64 um, rendered from the submitted GDS: n-well, active, poly and Metal1 to Metal3, with
each block's outline and name. In red, the power switches, in two bands: the lower band feeds the receive-side rail,
the upper band the transmit-side rail. The delay line, the four clock buffers and the digital control (the
standard-cell block, right third) stay on the tile supply; every other named block is behind a switch.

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
| 0 | `[1]` | link and oscillator on (switches the analog supply on) |
| 0 | `[0]` RANGE | 0: ring of 5 stages (slow range), 1: ring of 3 stages (fast range) |
| 1 | `[4:2]` TRIM | oscillator current, 7 = fastest |
| 1 | `[1:0]` SRC | counted events: 0 bit errors, 2 received ones, 3 oscillator cycles |

One count is 16 events. The counter is 8 bits with an overflow flag. The count clears when the window opens. The
generator restarts from its start state at every window, and the checker locks within a few tens of bits.

### Oscillator ranges

| Corner | 5 stages, TRIM 0 to 7, REDA (post-layout) | 3 stages, TRIM 0 to 7, REDA (post-layout) | TRIM codes simulated (5 stages / 3 stages) | Supply current at the top rate while counting oscillator cycles, REDA (post-layout) |
|---|---|---|---|---|
| typical | 0.382 to 0.747 GHz | 0.743 to 1.16 GHz; TRIM 0 (the lowest current) oscillates | 0, 7 / 0, 1, 7 | 8.75 mA |
| slow | 0.341 to 0.472 GHz | 0.539 to 0.718 GHz; TRIM 0 (the lowest current) oscillates | 0, 7 / 0, 7 | 5.59 mA |
| fast | 0.323 to 1.04 GHz | TRIM 0 does not oscillate: use TRIM 1 or higher (1.19 GHz at TRIM 1, 1.29 GHz at TRIM 2, 1.64 GHz at TRIM 7), or the 5-stage range below 1.19 GHz | 0, 7 / 0, 1, 2, 7 | 12.8 mA |

The codes between the simulated ones were not simulated; the rate rises with TRIM, so they fall between the ends.

The two ranges are meant to meet, and the frequency counter is how the host finds out where they do on a given chip.
In simulation they overlap at the typical corner (0.747 and 0.743 GHz) and leave a gap at the slow corner (0.472 to
0.539 GHz) and at the fast corner (1.04 to 1.19 GHz). A TRIM code that does not oscillate reads a count of 0 and the
host skips it: in simulation that is TRIM 0 of the 3-stage range at the fast corner, where the switched rails are up
and the ring does not start. At the same setting the 5-stage ring is slower at the fast corner (0.323 GHz) than at
the slow (0.341) and typical (0.382) corners. Both come from TRIM 0, the smallest ring current, at the fast corner's
-40 C; from TRIM 1 up the fast corner is the fastest, as expected. Turn the link on and wait one `clk` cycle before the first window: both switched rails
reach 95 % of supply within 12.8 ns of the `clk` edge that enables them.

### Link rate

| Corner | Highest rate the oscillator sets, REDA (post-layout) | Link at that rate, REDA (post-layout) |
|---|---|---|
| typical | 1.16 Gb/s (3 stages, TRIM 7) | error-free at 7 of 8 taps; tap 4 is on the data edge |
| slow | 0.718 Gb/s (3 stages, TRIM 7) | error-free at 7 of 8 taps; tap 4 is on the data edge |
| fast | 1.64 Gb/s (3 stages, TRIM 7) | error-free at 7 of 8 taps; tap 4 is on the data edge |

Error-free means no error counted and a count of received ones between 25 % and 75 % of the bits.

At the slow corner the lowest settings (TRIM 0 of either range, about 0.34 and 0.53 GHz) report about 2 errors per window. These come from the checker while it locks onto the sequence in the first few bits; at a tap inside the eye, the received bits themselves contain no errors. At those settings, start the count a few bits later or subtract that count. The eye scan chooses the sampling tap for each rate; at 0.53 GHz tap 6 sits at the edge of the eye.

The tile can test the link only at rates its own oscillator sets. When the link is error-free at every setting, the
oscillator's top rate is a lower bound for the link, not its limit.

### Eye monitor resolution

| Quantity | typical | slow | fast |
|---|---|---|---|
| Phase step (one delay-line tap), REDA (post-layout) | 107 to 202 ps, mean 148 ps | 169 to 314 ps, mean 230 ps | 71 to 143 ps, mean 104 ps |
| Phase span (tap 0 to tap 7), REDA (post-layout) | 1.04 ns | 1.61 ns | 0.73 ns |
| Phase span in bit periods at the oscillator's top rate, REDA (post-layout) | 1.19 | 1.16 | 1.16 |
| Receiver clock duty at the top rate, all taps, REDA (post-layout) | 0.44 to 0.47 | 0.45 to 0.48 | 0.44 to 0.48 |
| Signal level at the slicer (settled, plus and minus), REDA (post-layout) | 0.76 V | 0.97 V | 0.61 V |
| Data edge at the slicer, 20 to 80 %, REDA (post-layout) | about 120 ps | about 164 ps | about 114 ps |
| Threshold step near zero (schematic-level simulation of the slicer) | 42 mV per code | 36 mV | 47 mV |
| Threshold range (schematic-level simulation of the slicer) | -0.81 to +0.91 V | -0.60 to +0.83 V | -1.10 to +0.93 V |
| Code of zero threshold (schematic-level simulation of the slicer) | 40 to 41 | 40 to 41 | 40 to 41 |

The taps are not evenly spaced: each tap's delay depends on its own wiring. The host uses a sampling instant per tap
(`host/twin_tables.py`, `tapx`), not a constant step. The 8 taps cover more than one bit period at the oscillator's
top rate, so the scan crosses the data edge there.

The threshold against code is not a straight line: codes 0 to 15 sit at the lower end of the range and the step
shrinks below code 24. The host converts codes to volts with the simulated curve (`host/twin_tables.py`). At the
typical and fast corners the threshold range reaches past the signal level at the slicer (0.76 and 0.61 V) on both
sides, so a scan across the codes crosses both levels. At the slow corner both ends of the range (-0.60 and +0.83 V)
lie inside the 0.97 V signal level, so the scan does not reach either level and the eye height it reads is a lower
bound.
The ladder is the 6-bit R-2R cell with 5 kohm units; the same cell simulated as a DAC is monotonic with an integral
error of at most 0.47 LSB.

### Eye map

The eye monitor reads an error count at each of the 8 sampling taps and 64 threshold codes. A threshold below the
low level makes the slicer read a constant one, which the checker counts as errors; a threshold above the high level
reads a constant zero, which it does not, so the host tells that case apart with the count of received ones. A tap
that samples on the data edge shows errors at every code. REDA (post-layout), at the oscillator's top rate and the centre code 40 (the eye runs ran at 1.14 / 0.72 / 1.60 GHz,
1 to 2 % below the oscillator table's top rates, which come from separate runs): taps 5, 6, 7, 0, 1, 2 and 3 have no errors at
all three corners, and tap 4 samples on the data edge and has errors at every corner. The passing taps run from tap 5
to tap 3 one bit period later: 544 ps of the 874 ps bit period (typical), 872 of 1387 ps (slow) and 390 of 623 ps
(fast), about 62 % of the bit period.

The switched rails dip to about 90 % of supply at the slow corner under full activity, and the link still runs
error-free. The lowest VA_L / VA_U during these runs, REDA (post-layout): 92.9 / 90.2 % (typical), 93.2 / 89.2 %
(slow), 92.7 / 90.4 % (fast).

The full 8 x 64 map
is not simulated point by point on the layout; the twin draws it from the tables above. The measured maps from
silicon will be shown beside it.

### Start-up and counting

The tile is simulated whole, through its pins, with the standard cells that drive the controls and the power
switches: the link is switched on, then an oscillator-count window, a received-ones window and an error window run,
each read back through the counter, with the 3-stage range at TRIM 7. Result, REDA (post-layout), at all three
corners: the error window reads 0 with the zero flag set; the received-ones window reads 3 / 2 / 4 counts (typical /
slow / fast); the oscillator-count window reads 5 / 5 / 8 counts, 1.14 / 0.716 / 1.61 GHz, within about 2 % of the
oscillator table. An event that arrives as the window closes may or may not be counted, so a reading is good to one
count, 16 events; a longer window makes that small.

After the link is switched on, run one oscillator-count window before the first error window: the divide-by-16 in
front of the counter holds no defined state until it has been clocked once.

### Supply wiring and operating limits

The supply wiring was solved on the routed layout (a sheet-current solve: each supply net's metal and vias as a
resistor sheet on a 40 nm grid, fed with each block's own supply current at the oscillator's top rate) for the tile
supply VDD, ground VSS and the two switched rails (VA_L, receive side; VA_U, transmit side), at all three corners. The
figures are multiples of the kit's limits: for the time-average (DC) current 0.67 mA/um of metal width and 0.18 mA
per via cut, and for the rms current the kit's bi-directional limits, 1.00 mA/um and 0.28 mA per cut. A figure of 1.0
is the limit. Every net at every corner is under 10x the foundry limit, average and rms.

Worst figure per net, wherever it falls:

| Net | Worst place | Fast corner, DC | Fast corner, rms | Typical corner, DC | Typical corner, rms |
|---|---|---|---|---|---|
| VA_L (receive-side switched rail) | slicer and checker 1, the Via2 onto their rail | 7.90 | 6.73 | 5.13 | 4.39 |
| VSS | generator b and the transmit-side switch, Metal2 | 4.99 | 4.90 | 3.34 | 3.25 |
| VDD | the Metal2 strap feeding the delay line's supply columns | 3.49 | 2.35 | 2.27 | 1.53 |
| VA_U (transmit-side switched rail) | generator a, Metal1 | 1.50 | 1.49 | 1.02 | 1.00 |

The slow corner draws less current than the fast corner and is under 10x on every net as well.

Operating limits. The supply wiring of the fast block carries more current density than the foundry's rating in the
places listed above. Turn the link and the oscillator on only for a measurement, at room temperature, and turn them
off between measurements: with register 0 bit 1 clear the power switches are off and the tile draws 2.0 nA
(typical, `clk` stopped). A window of 8 `clk` cycles at 10 MHz (0.8 us) reads the oscillator, and a complete 8 x 64 eye scan with
two 1 ms windows per point keeps the link on for about one second. The fast corner figures (3.6 V, -40 C) are the
highest currents; the typical corner (3.3 V, 25 C) is about a third lower, and a lower TRIM code or the 5-stage range
lowers the current of the oscillator, the clock buffers and the delay line.

## How we measure

| Measurement | The host writes | The host reads | Script | Reconstruction | REDA (post-layout) | Twin | Silicon |
|---|---|---|---|---|---|---|---|
| Oscillator frequency | reg 0 = on + RANGE, reg 1 = TRIM + SRC 3; a window of N `clk` cycles | count, overflow | `host/serdes_host.py` `osc_hz`, `rates` | 16 x count / window time; a count of 0 is a code that does not oscillate | table above; whole tile through the pins: 5 / 5 / 8 counts in the test window (typical / slow / fast) | its own table, read through the counter in 16-event steps: top 1.054 / 0.696 / 1.487 GHz | |
| Lock | reg 0 = on, slow range, TAP; reg 1 = TRIM + SRC 0; window with the centre threshold code 41 | count, zero flag; then SRC 2 and the count again | `serdes_host.py` `passes` | locked when the error count is 0 and the ones count is between 20 % and 80 % of the bits, at some tap | at the top rate (3 stages, TRIM 7) and code 40: locked at taps 0 to 3 and 5 to 7, three corners; tap 4 is on the data edge | locks at every setting that oscillates, three corners | |
| Rate limit | every oscillating setting in frequency order, each tested as for lock | counts | `serdes_host.py` `max_rate`, `host/eye_scan.py` | the last passing and the first failing rate bracket the limit; when every setting passes, the top rate is a lower bound | error-free at the top rate, 1.16 / 0.718 / 1.64 Gb/s, so the top rate is a lower bound | every setting passes: last pass 1.05 / 0.70 / 1.49 Gb/s, no first fail | |
| 2D eye | for each TAP 0 to 7 and threshold code 0 to 63: a window with SRC 0, then with SRC 2 | error count and ones count per point | `serdes_host.py` `eye_scan`, `eye_opening`; `host/eye_scan.py` | a point is open when it has no errors and the stream toggles; width in taps (each tap's sampling instant), height in volts from the threshold curve | at the top rate and code 40: open at 7 of 8 taps, three corners (tap 4 on the data edge); 544 / 872 / 390 ps wide, about 62 % of a bit period; 0.76 V signal level typical | at the top rate and code 41: open at 6 of 8 taps (typical, fast; taps 4 and 5 next to the data edge), 8 of 8 (slow); 4 taps wide, 0.81 V high typical | |

The host scripts take a transport: `twin` (the behavioural twin, `host/twin_model.py`) or the Tiny Tapeout demo
board. The same calls run on both. The twin's tables (`host/twin_tables.py`) are used by the scripts. They are not
refitted to this page, and its results are listed in their own column above. The twin's top rates are 3 to 9 %
below this page's (1.054 / 0.696 / 1.487 against 1.16 / 0.718 / 1.64 GHz). The twin places each tap's sampling
instant with a slicer delay fitted to the simulated tap results, and its sampling jitter is a little wider than the
simulated one. Next to the data edge it therefore marks one more tap as errored than the simulation at the typical and
fast corners (6 of 8 taps clean against 7), and at the slow corner it finds all 8 taps clean against 7.

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Run `python3 host/eye_scan.py --transport twin`
for the twin's rate sweep and eye, or the same script with the board transport on silicon. By hand: write register 0
= 0x02 (link on, 5-stage range, tap 0) and register 1 = 0x1F (TRIM 7, oscillator cycles), open a window of 8 `clk`
cycles at 10 MHz and read the count: the oscillator frequency is 16 x count / 800 ns. Write register 0 = 0x00 to
switch the link and the analog supply off again.

## External hardware

None.
