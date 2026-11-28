# EE477 Final Project — Phase 1 functional verification (Nov 17, 2026)

Flow: test bench schematic `<cell>_tb` (braedonh1) driven by the provided `.vec` file (VDD = 1.0 V, gpdk045 tt models),
transient run with Spectre, every output read at every strobe in expected.csv (>0.5 V = 1).
Runs live on the server in ~/work_gpdk045/fp_sim/run_<cell>.

| Test | Block | Stop | Strobes x outputs | Mismatches | Result |
|---|---|---|---|---|---|
| T10 | dff_r | 110 ns | 10 x 1 | 0 | PASS |
| T1 | rca8 | 150 ns | 14 x 10 | 0 | PASS |
| T2 | logic8 | 100 ns | 9 x 8 | 0 | PASS |
| T3 | shift8 | 130 ns | 12 x 8 | 0 | PASS |
| T4 | result_stage | 110 ns | 10 x 12 | 0 | PASS |
| T5 | fsm_dec | 90 ns | 8 x 8 | 0 | PASS |
| T6 | fsm_next | 170 ns | 16 x 3 | 0 | PASS |
| T7 | fsm_out | 90 ns | 8 x 8 | 0 | PASS |
| T8 | fsm_ctrl | 670 ns | 29 x 11 | 0 | PASS |
| T9 | alu8 (alu8_tb, 1x->2x input buffers, 1x->4x output buffers, 10 ns clock) | 1270 ns | 20 x 13 | 0 | PASS |

## Fixes made during verification
1. MUX polarity (schematic bug, fixed): MUX_1X selects **A when S=0, B when S=1** (it was assumed the other way).
   T2 logic8 failed (34 mismatches) until the A/B inputs of every MUX_1X were swapped in logic_slice, shift8,
   result_slice and result_stage. Those four schematics were rebuilt (symbols unchanged) and all tests rerun.
2. fsm_out test bench: fsm_out's pass-through outputs (sub, grp1, fn0, fn1, done) are cds_thru wires; with nothing
   loading them Spectre removed them as dangling. Added a 1x inverter load on each output in fsm_out_tb (test bench
   only; design unchanged). In fsm_ctrl / alu8 they are loaded normally.

## Still to do for the Phase 1 report
- Maestro setup screenshot for alu8_tb (shows the .vec file and VDD = 1.0 V) — runs here were done with OCEAN scripts.
- Waveform screenshots are in screenshots/sim (bus values shown as decimal = sum of bit voltages x 2^i; markers V1..Vn = strobe times).
