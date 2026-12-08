# verilog-fifo

Synthesizable, parameterized **Synchronous FIFO** IP core in Verilog with full/empty/occupancy flags and simultaneous read/write support.

## Modules
- `rtl/sync_fifo.v` — Parameterized synchronous FIFO (`DATA_WIDTH`, `DEPTH`)
- `tb/tb_sync_fifo.v` — Self-checking fill/drain/order testbench

## Simulation (Icarus Verilog)

```bash
iverilog -g2012 -Wall -o sim.vvp rtl/sync_fifo.v tb/tb_sync_fifo.v
vvp sim.vvp
```

## License
MIT
