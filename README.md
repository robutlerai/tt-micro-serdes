![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# SerDes with on-chip eye monitor

A Tiny Tapeout GF 26e (GF180MCU) micro tile by Robutler: a full-rate NRZ link (PRBS-7 generator, current-mode driver,
on-chip channel, clocked slicer, self-synchronising checker) with an on-chip eye monitor that counts errors at each
sampling phase and slicer threshold. See [docs/info.md](docs/info.md).

## What is in this repository

| Path | What it is |
|---|---|
| `gds/tt_um_robutler_serdes.gds` | The tile layout: a custom transistor-level block, a standard-cell block and the power rows. Metal1 to Metal3 only. |
| `lef/tt_um_robutler_serdes.lef` | The tile abstract: 18 pins on the east edge and the four Metal3 power rows. |
| `gl/tt_um_robutler_serdes.v` | The gate-level netlist: one module, every standard cell powered, the custom cells as black box instances named as in the GDS. |
| `lvs/` | LVS of the layout against `gl/` with the custom cells as black boxes, its script and result, and the tile's extracted SPICE. |
| `src/` | The RTL of the slow side (`project.v`) and a behavioural model of the custom block (`serdes_fast.v`). |
| `test/` | cocotb tests for the RTL and for the gate-level netlist (`serdes_analog_model.v` models the custom block there). |
| `host/` | Host scripts: register access, oscillator and link-rate measurement, the eye scan, and the behavioural twin. |

The layout, the abstract and the netlist were made with REDA (device generation, placement, routing, DRC and LVS) on
gf180mcuD, and are published by the `custom_gds` workflow as they are.

Provenance: devices drawn by REDA's GF180MCU device generator (engine tree 107e824e6dfed3c315059f56f344859f2a8ea957);
standard cells from gf180mcu_fd_sc_mcu7t5v0. Checks on the published layout: REDA DRC and device-level LVS (match,
1,461 devices), and Tiny Tapeout's precheck (13 of 13).
