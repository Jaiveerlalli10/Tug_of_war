# CSE 369: Communicating Sequential Logic & CyberWar (DE1-SoC FPGA)

Digital hardware design progression built in **SystemVerilog** for the **Terasic DE1-SoC (Cyclone V FPGA)** as part of **CSE 369: Intro to Digital Design (Autumn 2026, University of Washington)**.

Rather than implementing a single monolithic state machine, this project decomposes sequential control into modular, unit-tested hardware blocks and extends a 2-player Tug-of-War game (**Lab 6**) into a tunable single-player vs. hardware AI mode with scorekeeping (**Lab 7: CyberWar**).

---

## Hardware & Design Highlights

### Lab 6 — Tug of War (`tug_of_war`)
- **9-LED Playfield (`LEDR[9:1]`)**: Ribbon/knot initializes at `LEDR[5]` and shifts left (`KEY[3]`) or right (`KEY[0]`) across modular per-light FSMs rather than one giant controller.
- **Metastability & Edge Conditioning**: Asynchronous push-button inputs pass through a 2-FF synchronizer (`synch`) followed by a single-cycle edge detector (`pulse`) synchronized to the clock domain.
- **Victory Detection (`victory`)**: Detects win conditions at the playfield boundaries when a player pushes past an end while pressing their tug input, displaying `1` or `2` on `HEX0`.
- **Reset & Timing**: Synchronous/explicit reset via `SW[9]` without power-cycling the board, verified in ModelSim before hardware deployment and timing closure analysis (`.sta.rpt`).

### Lab 7 — CyberWar (`cyber_war`)
- **3-Bit Score Counters (`0–7`)**: Replaces static winner display with per-player counters driving 7-segment displays (`HEX` outputs). A round win increments the winner's counter and resets only the playfield; `SW[9]` resets both playfield and scores.
- **9-Bit Linear Feedback Shift Register (`lfsr_9bit`)**: Generates pseudo-random sequences using shift registers and XNOR feedback taps (`n = 9` max-length cycle of $2^9 - 1 = 511$ non-zero states).
- **Structural Adder (`adder_9bit`)**: Implemented without built-in `+` or `-` operators to add the 9-bit LFSR output with switch-weighted difficulty bias (`SW[8:0]`, `0–511`).
- **Tunable Cyber Opponent & Clock Scaling**: Uses the adder carry-out / MSB threshold ($\text{sum} \ge 512$) to trigger automated opponent moves without passing synthetic computer presses through the human button synchronizer/edge detector, running off a divided clock (`divided_clocks[15]`, ~768 Hz) on a single shared clock domain for sequential elements.

---

## Module Architecture

| Module | Role | Key Inputs / Outputs |
| :--- | :--- | :--- |
| `synch` | 2-flip-flop synchronizer for asynchronous inputs | `clk`, `async_in` $\rightarrow$ `sync_out` |
| `pulse` | Single-cycle rising/press edge detector FSM | `clk`, `reset`, `level_in` $\rightarrow$ `pulse_out` |
| `normal_light` / `center_light` | Per-LED state machine tracking lit state, neighbors, and moves | `clk`, `reset`, `init_on`, `left_in`, `right_in`, `neighbor_l`, `neighbor_r` $\rightarrow$ `light_on` |
| `victory` | Evaluates boundary win conditions and drives `HEX0` | `left_end`, `right_end`, `p1_pulse`, `p2_pulse` $\rightarrow$ `HEX0` |
| `counter_3bit` | 3-bit saturating/wrapping score counter (`0–7`) for CyberWar | `clk`, `reset`, `inc` $\rightarrow$ `count[2:0]` |
| `lfsr_9bit` | 9-bit pseudo-random shift register with XNOR feedback | `clk`, `reset` $\rightarrow$ `q[8:0]` |
| `adder_9bit` | Structural binary adder (no `+`/`-` operators) | `a[8:0]`, `b[8:0]`, `cin` $\rightarrow$ `sum[8:0]`, `cout` |
| `clock_divider` | Generates slower divided clock taps for human-playable speed | `CLOCK_50` $\rightarrow$ `divided_clocks` |

---

## Verification & Timing Notes
- **Unit & Top-Level Simulation**: Each block (`synch`, `pulse`, light FSMs, `victory`, `counter_3bit`, `lfsr_9bit`, `adder_9bit`) was simulated in ModelSim prior to top-level integration (`tug_of_war` and `cyber_war`).
- **Adder Corner Cases Verified**:
  - Addition with one operand equal to `0`
  - Result equal to `511` (`9'd511`)
  - Non-trivial sum equal to `0` (other than `0 + 0`)
  - Unsigned overflow
  - Signed positive overflow (`+` + `+` $\rightarrow$ `-`)
  - Signed negative overflow (`-` + `-` $\rightarrow$ `+`)
- **Timing & Resource Analysis**: Evaluated Quartus Prime resource utilization and TimeQuest/Timing Analyzer worst-case setup slack from `.sta.rpt`.

---

## Tools & Hardware
- **Language**: SystemVerilog (`.sv`)
- **FPGA & EDA**: Intel Quartus Prime, ModelSim, Terasic DE1-SoC Board
