# Tug-of-War & Cyber Opponent Hardware Engine (SystemVerilog / DE1-SoC)

Modular digital hardware implementation in **SystemVerilog** targeting a **Cyclone V FPGA (DE1-SoC)**, featuring a two-player LED tug-of-war game and an expandable single-player mode against a hardware pseudo-random opponent with live scorekeeping.

Rather than driving the entire system from a single monolithic state machine, the design separates input conditioning, per-position playfield state, win/score tracking, pseudo-random generation, and arithmetic evaluation into distinct, unit-tested hardware blocks.

---
# DEMO LINK
https://youtube.com/shorts/SS0OqZG3GpY?feature=share 

## Core Features

- **9-LED Playfield (`LEDR[9:1]`)**: Initializes the active position ("ribbon/knot") at the center LED (`LEDR[5]`) and shifts left or right based on directional inputs across modular per-position state machines.
- **Input Synchronization & Edge Detection**: Conditions asynchronous push-button signals through a two-flip-flop synchronizer (`synch`) followed by a single-cycle pulse generator (`pulse`) operating synchronously on the clock domain.
- **Boundary Victory & Scorekeeping**: Detects win conditions at either end of the playfield and increments 3-bit player score counters (`0–7`) mapped to seven-segment displays (`HEX`). Round wins reset the playfield while preserving scores; full system reset (`SW[9]`) clears both playfield and score state.
- **Hardware Pseudo-Random Opponent (`lfsr_9bit` + `adder_9bit`)**: Uses a 9-bit Linear Feedback Shift Register (LFSR) with XNOR feedback taps and a structural binary adder (built without `+` or `-` operators) combined with switch-controlled bias (`SW[8:0]`) to trigger automated opponent moves when the sum reaches threshold ($\ge 512$).
- **Clock Domain & Speed Scaling**: Uses a clock divider (`divided_clocks[15]`, ~768 Hz) so human reaction speeds are playable while keeping sequential elements on a single shared clock domain.

---

## Module Architecture

| Module | Responsibility | Key Signals |
| :--- | :--- | :--- |
| `synch` | Two-stage flip-flop synchronizer for external inputs | `clk`, `async_in` $\rightarrow$ `sync_out` |
| `pulse` | Single-cycle edge/press detector state machine | `clk`, `reset`, `level_in` $\rightarrow$ `pulse_out` |
| `normal_light` / `center_light` | Per-LED state machine evaluating current state, neighbors, and directional moves | `clk`, `reset`, `init_on`, `left_in`, `right_in`, `neighbor_l`, `neighbor_r` $\rightarrow$ `light_on` |
| `victory` | Evaluates end-of-track win conditions and drives winner display | `left_end`, `right_end`, `p1_pulse`, `p2_pulse` $\rightarrow$ `HEX0` |
| `counter_3bit` | 3-bit score counter (`0–7`) per player | `clk`, `reset`, `inc` $\rightarrow$ `count[2:0]` |
| `lfsr_9bit` | 9-bit shift register with XNOR feedback taps | `clk`, `reset` $\rightarrow$ `q[8:0]` |
| `adder_9bit` | Structural binary adder implemented without `+` or `-` operators | `a[8:0]`, `b[8:0]`, `cin` $\rightarrow$ `sum[8:0]`, `cout` |
| `clock_divider` | Generates divided clock taps for playable game speed | `CLOCK_50` $\rightarrow$ `divided_clocks` |

---

## Simulation & Timing Verification

- **Modular Testbenches**: Individual blocks (`synch`, `pulse`, playfield light FSMs, `victory`, `counter_3bit`, `lfsr_9bit`, `adder_9bit`) and top-level integration were verified in ModelSim before board deployment.
- **Arithmetic Edge Cases Tested**:
  - Zero-operand addition
  - Output equal to `511` (`9'd511`)
  - Non-trivial sum equal to `0` (other than `0 + 0`)
  - Unsigned overflow
  - Signed positive overflow (`+` + `+` $\rightarrow$ `-`)
  - Signed negative overflow (`-` + `-` $\rightarrow$ `+`)
- **Static Timing & Resource Inspection**: Reviewed Quartus synthesis resource usage and timing analysis reports (`.sta.rpt`) to check worst-case setup slack across paths.

---

## Stack & Hardware
- **HDL**: SystemVerilog (`.sv`)
- **EDA & Simulation**: Intel Quartus Prime, ModelSim
- **Target Board**: DE1-SoC (Cyclone V FPGA)
