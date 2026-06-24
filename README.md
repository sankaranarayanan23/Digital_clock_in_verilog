# Digital Clock in Verilog

A synthesizable, glitch-free 24-hour digital clock implemented in Verilog. The design uses an enable-based counter chaining strategy — all modules share a single clock, avoiding the timing hazards of ripple-clocked architectures.

---

## Features

- 24-hour timekeeping (HH:MM:SS)
- Single shared clock with enable-based cascading (no ripple clocking)
- Synchronous, active-high reset
- Glitch-free `carry_out` pulses for clean counter chaining
- Modular design — counters are independently reusable
- Testbench included for functional simulation

---

## Repository Structure

```
Digital_clock_in_verilog/
├── digital_clock.v       # Top-level module — instantiates all three counters
├── mod_60_counter.v      # Modulo-60 counter (seconds and minutes)
├── mod_24_counter.v      # Modulo-24 counter (hours)
└── tb_digital_clock.v    # Testbench for simulation
```

---

## Module Overview

### `digital_clock` (Top-Level)

Instantiates and wires together the three sub-counters. The seconds counter runs freely; its `carry_out` enables the minutes counter, and the minutes `carry_out` enables the hours counter.

| Port      | Direction | Width | Description                        |
|-----------|-----------|-------|------------------------------------|
| `clk`     | input     | 1     | System clock                       |
| `reset`   | input     | 1     | Synchronous active-high reset      |
| `seconds` | output    | 6     | Current seconds value (0–59)       |
| `minutes` | output    | 6     | Current minutes value (0–59)       |
| `hours`   | output    | 5     | Current hours value (0–23)         |

---

### `mod_60_counter`

Counts from 0 to 59 and wraps back to 0. Used for both seconds and minutes. Asserts `carry_out` for exactly one clock cycle when the count reaches 59 and `enable` is HIGH.

| Port        | Direction | Width | Description                                  |
|-------------|-----------|-------|----------------------------------------------|
| `clk`       | input     | 1     | System clock                                 |
| `reset`     | input     | 1     | Synchronous active-high reset                |
| `enable`    | input     | 1     | Count only when HIGH                         |
| `count`     | output    | 6     | Current count value (0–59)                   |
| `carry_out` | output    | 1     | HIGH for one cycle when count == 59 & enabled |

---

### `mod_24_counter`

Counts from 0 to 23 and wraps back to 0. Used for hours. Asserts `carry_out` for one cycle when the count reaches 23 and `enable` is HIGH.

| Port        | Direction | Width | Description                                  |
|-------------|-----------|-------|----------------------------------------------|
| `clk`       | input     | 1     | System clock                                 |
| `reset`     | input     | 1     | Synchronous active-high reset                |
| `enable`    | input     | 1     | Count only when HIGH                         |
| `count`     | output    | 5     | Current count value (0–23)                   |
| `carry_out` | output    | 1     | HIGH for one cycle when count == 23 & enabled |

---

## Design Architecture

```
           clk ──────────────────────────────────────┐
           reset ────────────────────────────────────┤
                                                      │
        ┌──────────────┐    carry_sec   ┌────────────────┐    carry_min   ┌──────────────┐
        │ mod_60_counter│ ─────────────►│ mod_60_counter │ ─────────────►│ mod_24_counter│
        │  (seconds)   │               │   (minutes)    │               │   (hours)    │
        │  enable=1'b1 │               │  enable=carry_s│               │  enable=carry_m│
        └──────┬───────┘               └───────┬────────┘               └──────┬───────┘
               │                               │                               │
           seconds[5:0]                   minutes[5:0]                    hours[4:0]
```

The key design decision is that `carry_out` from each counter acts as an **enable** for the next stage, not as a clock edge. This ensures the design is safe for synthesis and avoids multi-clock-domain issues.

---

## Getting Started

### Prerequisites

Any Verilog simulator such as:
- [Icarus Verilog](http://iverilog.icarus.com/) (free, open-source)
- ModelSim / Questa
- Xilinx Vivado / Intel Quartus (for FPGA synthesis)

### Simulation with Icarus Verilog

```bash
# Clone the repository
git clone https://github.com/sankaranarayanan23/Digital_clock_in_verilog.git
cd Digital_clock_in_verilog

# Compile
iverilog -o digital_clock_sim tb_digital_clock.v digital_clock.v mod_60_counter.v mod_24_counter.v

# Run simulation
vvp digital_clock_sim

# View waveforms (requires GTKWave)
gtkwave dump.vcd
```

---

## Simulation Notes

- The timescale is set to `1ns / 1ps` across all modules.
- On reset assertion, all counters return to `0` synchronously on the next rising edge.
- One clock cycle corresponds to one second in this model (suitable for behavioral simulation; scale the clock period for FPGA targeting).

---

## License

This project is open source. Feel free to use, modify, and distribute it for educational and personal projects.

---

## Author

**Sankaranarayanan** — [@sankaranarayanan23](https://github.com/sankaranarayanan23)
