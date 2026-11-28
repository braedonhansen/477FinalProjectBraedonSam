# EE477 Final Project: 8-bit ALU + FSM (gpdk045)

## Setup
1. Copy the `braedonh1` folder into your Virtuoso work directory (e.g. `~/work_gpdk045/`).
2. Add this line to that directory's `cds.lib`:
   ```
   DEFINE braedonh1 ./braedonh1
   ```
3. Keep the library name `braedonh1`. Every instance references it.

## Simulations
Each test bench `<cell>_tb` has a `maestro` view (models: gpdk045.scs, section tt; transient analysis; outputs already added). Open it and click Run.

The vector files are in `vectors/`. The maestro views point at
`/home/braedonh@vlab.usc.edu/work_gpdk045/fp_sim/vec/...`. If you can't read that path, open
Setup > Simulation Files > Vector Files and point it at your copy in `vectors/`.

## Contents
- `braedonh1/`: OA library (schematics, symbols, test benches, maestro views)
- `vectors/`: test vectors (.vec) and generator script
- `testbench/`: test-bench netlists and Spectre stimulus files
- `netlists/`: block netlists and the netlist-to-schematic builder
- `Phase1_functional_results.md`: Phase 1 functional results (T1-T10 all pass)
