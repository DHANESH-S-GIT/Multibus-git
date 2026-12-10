# Multi-Master Bus Arbiter with Fairness Policy

A 4-master synchronous **Round-Robin Bus Arbiter** implemented in Verilog HDL. It arbitrates shared bus access among four competing masters (`M0`–`M3`) using a rotating priority pointer to guarantee fairness and prevent starvation.

## Key Features
* **4-Master Arbitration:** Supports up to 4 independent request lines (`req[3:0]`) with one-hot grant outputs (`grant[3:0]`).
* **Round-Robin Fairness Policy:** Uses a 2-bit rotating `pointer` register to shift priority after every grant, ensuring no single master monopolizes the bus.
* **Single-Cycle Grant:** Grants are asserted for one clock cycle per arbitration decision.
* **Asynchronous Active-High Reset:** Immediately clears `grant` and resets the priority `pointer` to Master 0 (`2'b00`).

## Module Interface (`hclmicro`)

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1 | System clock |
| `reset` | Input | 1 | Asynchronous active-high reset |
| `req` | Input | 4 | Request bus from masters (`req[0]` = M0, ..., `req[3]` = M3) |
| `grant` | Output | 4 | One-hot grant bus (`grant[0]` = M0, ..., `grant[3]` = M3) |

## Architecture & Fairness Mechanism
The arbiter maintains an internal 2-bit `pointer` indicating which master currently holds the highest priority:
* **`2'b00`:** Priority order `M0 → M1 → M2 → M3`
* **`2'b01`:** Priority order `M1 → M2 → M3 → M0`
* **`2'b10`:** Priority order `M2 → M3 → M0 → M1`
* **`2'b11`:** Priority order `M3 → M0 → M1 → M2`

Whenever a master `M[i]` is granted the bus, `pointer` updates to `(i + 1) mod 4`, moving the granted master to the lowest priority on the next clock cycle.

## Verification (`hclmicrotb`)
The testbench drives a 100 MHz clock (10 ns period) and verifies four key scenarios:
1. **Single Requests:** Individual requests from M0 (`4'b0001`) and M2 (`4'b0100`).
2. **Full Contention:** All four masters requesting simultaneously (`4'b1111`), verifying continuous rotation (`0001 → 0010 → 0100 → 1000`).
3. **Partial Contention:** Alternating subsets of masters (`4'b1100` and `4'b0011`).
4. **Fairness Check:** Single high-index request (`4'b1000`) following contention.

## Repository Structure
```text
multi-master-bus-arbiter/
├── rtl/
│   └── hclmicro.v          # Round-robin bus arbiter RTL
├── tb/
│   └── hclmicrotb.v        # Testbench with VCD waveform dump
├── docs/
│   └── waveform.png        # Behavioral simulation waveform
├── .gitignore
└── README.md