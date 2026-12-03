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

- **Clock**: an on-chip ring oscillator (3, 5 or 7 stages, 3-bit trim), 2.0 GHz at tt 25 C 3.3 V (1.29 GHz at ss
  125 C 3.0 V, 2.74 GHz at ff -40 C 3.6 V), with a divide-by-16 into a frequency counter.
- **Transmitter**: PRBS-7 in true single-phase clock (TSPC) flip-flops, full-rate or half-rate (two generators on
  both clock edges and a 2:1 mux); a current-mode (CML) driver for NRZ, a 2-bit driver for PAM4 (four levels).
- **Channel**: a differential on-chip line, plus a logic loopback that bypasses the driver and receiver, so the rate
  where errors start can be split between the analog channel and the logic.
- **Receiver**: StrongARM samplers, one for NRZ and three for PAM4, with thresholds from a resistor ladder, and a
  self-synchronising checker.
- **Eye monitor** (below).

Highest error-free rate, simulated:

| Mode | tt 25 C 3.3 V | ss 125 C 3.0 V |
|---|---|---|
| Full-rate logic loopback | 2.45 Gb/s | 1.50 Gb/s |
| Full-rate NRZ | 1.70 Gb/s | 1.04 Gb/s |
| Full-rate PAM4 | 1.61 GBd (3.2 Gb/s) | 0.99 GBd (2.0 Gb/s) |
| Half-rate logic loopback | 3.17 Gb/s | 1.95 Gb/s |
| **Half-rate NRZ** | **3.36 Gb/s** | **1.92 Gb/s** |
| **Half-rate PAM4** | **3.18 GBd (6.4 Gb/s)** | **1.95 GBd (3.9 Gb/s)** |

The on-chip oscillator covers each of these rates at its corner. The full-rate limit is the sampler's reset time,
not the analog eye; the half-rate path halves the sampler and logic rate.

![SIMULATED half-rate NRZ eye and eye-monitor map, tt 25 C 3.3 V](eye-half-nrz-tt.png)

![SIMULATED half-rate NRZ eye and eye-monitor map, ss 125 C 3.0 V](eye-half-nrz-ss.png)

![SIMULATED half-rate PAM4 eye and eye-monitor map, tt 25 C 3.3 V](eye-half-pam4-tt.png)

Each figure shows the simulated differential eye at the samplers (left) and the eye-monitor map the chip is predicted
to return at the same rate (right): errors per 127 symbols at each of 16 sampling phases and 64 threshold codes, at
0.8 times that corner's highest rate. Dark is error-free: the open area is the eye.

### The eye monitor

The receiver's sampling clock passes through a 16-tap delay line (108 ps per tap at tt; 75 to 169 ps over the
corners) and a fine phase interpolator that splits each tap into four steps (32 to 37 ps at tt, 25 to 53 ps over the
corners). The slicer threshold comes from a 64-code ladder (about 16 mV per code). For each (phase, threshold) point
the host runs the PRBS for a fixed window and reads the error count: the zero-error region is the eye, its width in
phase steps and its height in threshold codes. PAM4 gives three sub-eyes, one per slicer.

## How we measure

| Measurement | Host writes | Host reads | Reconstruction | SIMULATED (REDA SPICE) | Twin | Silicon |
|---|---|---|---|---|---|---|
| Oscillator frequency | stage count, trim; a window of N clocks | frequency counter (oscillator / 16) | f = 16 x count x f_clk / N | 2.0 GHz tt, 1.29 to 2.74 GHz over corners | pending | pending |
| Highest error-free rate, per mode | mode (full/half rate, NRZ/PAM4, logic loopback); trim stepped up | error count per window | highest setting with zero errors, times the oscillator frequency | table above | pending | pending |
| 2D eye | phase tap and fine step, threshold code, per point | error count per window | map of counts; width and height of the zero-error region | figures above | pending | pending |
| PAM4 sub-eyes | as the 2D eye, per slicer | error count per window | three maps, one per slicer | figure above | pending | pending |

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Within about 25 bits `uo_out[1]` (lock) goes
high and the error count stays 0. Pulse `ui_in[0]`: the count reads 3. Hold `ui_in[1]` to clear it. Set
`ui_in[2]`: lock drops and the count climbs to 63.

## External hardware

None. An oscilloscope or logic analyser on `uo_out[0]` shows the serial stream.
