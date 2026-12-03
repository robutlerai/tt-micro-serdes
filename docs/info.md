## How it works

This micro tile is a serializer/deserializer (SerDes) test: a PRBS-7 (pseudo-random bit sequence,
x^7 + x^6 + 1) transmitter feeds an on-chip channel into a receiver that checks every bit. An error counter and a
lock flag read out on the outputs; no analog pins are used.

**Status: controller shell; the analog design and the eye monitor are in progress.** This revision runs the
loopback at the `clk` rate, one bit every 1, 2, 4 or 8 clocks. In progress: an on-chip fast clock (a configurable
ring oscillator with a frequency counter), a current-mode driver and receiver, a multilevel (PAM4) option, and an
on-chip eye monitor that sweeps the sampling phase and the slicer threshold and counts errors at each point, giving a
2D eye with its width and height. Each measurement will be documented with what the host writes and reads, the
simulated eye, the digital twin's predicted eye, and a column for the silicon result.

The receiver is self-synchronising: it predicts each bit from the previous seven. One flipped bit on the
channel counts as three errors.

| Pin | Function |
|---|---|
| `ui_in[0]` | rising edge: flip one transmitted bit |
| `ui_in[1]` | clear the error counter |
| `ui_in[2]` | break the channel (the receiver sees constant 1, every bit is an error) |
| `ui_in[4:3]` | bit period: 1, 2, 4 or 8 clocks |
| `uo_out[0]` | transmitted serial bit |
| `uo_out[1]` | lock: 16 consecutive good bits |
| `uo_out[7:2]` | error count, saturating at 63 |

## How to test

Hold `rst_n` low for a few clocks with `ui_in` = 0, then release it. Within about 25 bits `uo_out[1]` (lock) goes
high and the error count stays 0. Pulse `ui_in[0]`: the count reads 3. Hold `ui_in[1]` to clear it. Set
`ui_in[2]`: lock drops and the count climbs to 63.

## External hardware

None. An oscilloscope or logic analyser on `uo_out[0]` shows the serial stream.
