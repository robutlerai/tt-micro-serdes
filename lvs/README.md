# LVS and netlists

The tile is a custom layout with two kinds of content: a standard-cell block (gf180mcu_fd_sc_mcu7t5v0) and custom
transistor-level cells. This folder holds what is needed to check the layout against the gate-level netlist.

## gl/tt_um_robutler_serdes.v

One module, `tt_um_robutler_serdes`, with no hierarchy below it except the custom cells:

- every standard cell is powered: `VDD` and `VNW` on `VPWR`, `VSS` and `VPW` on `VGND` (`filltie` has only `VDD`/`VSS`);
- the physical-only cells of the standard-cell block are instances too: 21 `fillcap_4`, 2 `fillcap_8`, 1 `fillcap_16`
  (decap fillers, compared by LVS), 34 `fill_1`/`fill_2` and 50 `filltie` (ignored by the PDK netgen setup);
- each custom cell is one instance of a black box module that carries the GDS structure's own name and pin labels:

| Instance | GDS cell | Pins | What it is |
|---|---|---|---|
| `u_ana` | `tileGvw1_ANA` | `VDD VSS D0-D5 TAP0-TAP2 TRIM0-TRIM2 S3 S5 SE SO SC SEED EVT ENB` (22) | Oscillator, PRBS-7 generator and checker, driver, channel, slicer, delay line, threshold ladder, event select, divide-by-16, on a switched supply (`ENB` high = off). 651 transistors. `VDD`/`VSS` on `VPWR`/`VGND`. |
| `u_cd0`, `u_cd1` | `tileGvw1_CD0`, `tileGvw1_CD1` | `d g b` | MOS decoupling capacitors: one `nfet_03v3` each, W 2 um, L 14 um, gate on `VPWR`, drain, source and body on `VGND`. |

The black box modules are declared at the end of the file with `(* blackbox *)`. `tileGvw1_ANA` is inside
`` `ifndef SIM `` because the gate-level test supplies a model of the same name (`test/serdes_analog_model.v`).

## Files

| File | What it is |
|---|---|
| `run_lvs.sh` | Device-level LVS with the custom cells as black boxes, and the TT precheck's Verilog read. Instructions in the file. |
| `blackbox_cells.txt` | The GDS cells that `run_lvs.sh` holds as abstract views. |
| `tt_um_robutler_serdes.extracted.spice` | The whole tile extracted from `gds/` by magic (`ext2spice lvs`, hierarchy on): one `.subckt` per layout cell, including the full transistor netlist of `tileGvw1_ANA` and the standard-cell block. For a flat device-level view or simulation of the custom cell. |

## Result

`run_lvs.sh` in the LibreLane image (magic 8.3.623, netgen 1.5.316, gf180mcuD):

```
Number of devices: 879 | 879
Number of nets:    494 | 494
Final result: Circuits match uniquely.
yosys read_verilog -sv: OK
```

The standard-cell block is compared transistor by transistor. Each black box is compared by cell name and by the net
on every pin: `tileGvw1_ANA` connects to the standard-cell block, to `ui_in[0..5]` and to `VPWR`/`VGND` exactly as
`gl/` says. The custom cell's own transistors are checked against its schematic in our flow; its extracted netlist is
in `tt_um_robutler_serdes.extracted.spice`.
