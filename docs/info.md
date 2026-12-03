## How it works

This micro tile is a serializer/deserializer (SerDes) test: a PRBS-7 (pseudo-random bit sequence,
x^7 + x^6 + 1) transmitter feeds an on-chip channel into a receiver that checks every bit. An error counter and a
lock flag read out on the outputs; no analog pins are used.

**Status: controller shell on silicon today; the analog design below is being laid out with REDA and replaces it
before the shuttle closes.** Every number and figure in "The analog design" is SIMULATED (REDA SPICE on the
gf180mcuD models, 45 corners: tt, ss, ff, sf, fs at -40, 25 and 125 C and 3.0, 3.3 and 3.6 V). The silicon column
of "How we measure" is filled when chips arrive.

### On silicon today: the controller shell

The loopback runs at the `clk` rate, one bit every 1, 2, 4 or 8 clocks. The receiver is self-synchronising: it
predicts each bit from the previous seven, so one flipped bit on the channel counts as three errors.

| Pin | Function |
|---|---|
| `ui_in[0]` | rising edge: flip one transmitted bit |
| `ui_in[1]` | clear the error counter |
| `ui_in[2]` | break the channel (the receiver sees constant 1, every bit is an error) |
| `ui_in[4:3]` | bit period: 1, 2, 4 or 8 clocks |
| `uo_out[0]` | transmitted serial bit |
| `uo_out[1]` | lock: 16 consecutive good bits |
| `uo_out[7:2]` | error count, saturating at 63 |

### The analog design (SIMULATED)

The analog revision of this tile is full-rate NRZ with the on-chip eye monitor:

- **Clock**: an on-chip ring oscillator with a 3-bit trim and a divide-by-16 into a frequency counter. Its range is
  being sized so that, at every corner, it runs from a rate where the link locks error-free up past the link's limit.
- **Transmitter**: PRBS-7 in true single-phase clock (TSPC) flip-flops at full rate, and a current-mode (CML) driver
  biased from the on-chip bias cell.
- **Channel**: a differential on-chip line.
- **Receiver**: a StrongARM slicer with a second input pair that sets the decision threshold, and a
  self-synchronising checker.
- **Eye monitor** (below).

Highest error-free link rate, simulated (the slicer and logic at an ideal clock):

| Mode | tt 25 C 3.3 V | ss 125 C 3.0 V | On this tile |
|---|---|---|---|
| **Full-rate NRZ** | **1.70 Gb/s** | **1.04 Gb/s** | yes |
| Full-rate PAM4 | 1.61 GBd (3.2 Gb/s) | 0.99 GBd (2.0 Gb/s) | simulated, not on this tile |
| Half-rate NRZ | 3.36 Gb/s | 1.92 Gb/s | simulated, not on this tile |
| Half-rate PAM4 | 3.18 GBd (6.4 Gb/s) | 1.95 GBd (3.9 Gb/s) | simulated, not on this tile |

The full-rate limit is the slicer's reset time, not the analog eye. The half-rate and PAM4 results show what the same
cells reach with more area than a micro tile offers.

![SIMULATED half-rate NRZ eye and eye-monitor map, tt 25 C 3.3 V (simulated, not on this tile)](eye-half-nrz-tt.png)

![SIMULATED half-rate NRZ eye and eye-monitor map, ss 125 C 3.0 V (simulated, not on this tile)](eye-half-nrz-ss.png)

![SIMULATED half-rate PAM4 eye and eye-monitor map, tt 25 C 3.3 V (simulated, not on this tile)](eye-half-pam4-tt.png)

Each figure shows a simulated differential eye at the samplers (left) and the eye-monitor map predicted at the same
rate (right): errors per 127 symbols at each sampling phase and threshold code, at 0.8 times that corner's highest
rate. Dark is error-free: the open area is the eye. Figures for the full-rate NRZ eye of this tile follow with the
layout.

### The eye monitor

The receiver's sampling clock passes through an 8-tap delay line (108 ps per tap at tt; 75 to 169 ps over the
corners), so at 1.7 Gb/s the 8 taps span 1.47 unit intervals at 5 to 6 phases per interval, and the eye width is
resolved to about +-0.09 unit interval. The slicer threshold comes from a 6-bit resistor ladder on the slicer's second
input pair: monotonic at all three corners, about 42 mV per code at tt (36 mV ss, 47 mV ff) in its linear range, with
the zero threshold at codes 40 to 41. The host uses the simulated threshold curve, not a straight line. For each
(phase, threshold) point the host runs the PRBS for a fixed window and reads the error count: the zero-error region
is the eye, its width in phase steps and its height in threshold codes.

## How we measure

| Measurement | Host writes | Host reads | Reconstruction | SIMULATED (REDA SPICE) | Twin | Silicon |
|---|---|---|---|---|---|---|
| Oscillator frequency | trim; a window of N clocks | frequency counter (oscillator / 16) | f = 16 x count x f_clk / N | pending (oscillator range being sized) | pending | pending |
| Highest error-free rate | trim stepped up from a locked rate | error count per window | highest setting with zero errors, times the oscillator frequency | 1.70 Gb/s tt, 1.04 Gb/s ss | pending | pending |
| 2D eye | phase tap, threshold code, per point | error count per window | map of counts; width and height of the zero-error region | pending (full-rate NRZ figure) | pending | pending |

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Within about 25 bits `uo_out[1]` (lock) goes
high and the error count stays 0. Pulse `ui_in[0]`: the count reads 3. Hold `ui_in[1]` to clear it. Set
`ui_in[2]`: lock drops and the count climbs to 63.

## External hardware

None. An oscilloscope or logic analyser on `uo_out[0]` shows the serial stream.
