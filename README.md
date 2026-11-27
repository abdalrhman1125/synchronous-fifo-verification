# Synchronous FIFO Verification (SystemVerilog)

A class-based **SystemVerilog** verification environment for a parameterised synchronous FIFO. It uses constrained-random stimulus, a reference-model scoreboard, functional coverage, and SVA. Verification found **7 RTL bugs**, all of which are fixed, and the final run reaches **100 % code, assertion, and directive coverage**.

## 🚀 Design Under Test

A synchronous FIFO, **16 bits wide** and **8 entries deep** (both are parameters), with these status and handshake outputs:

| Signal | Description |
|--------|-------------|
| `wr_ack` | The write was accepted |
| `full` / `almostfull` | The FIFO is full / one entry away from full |
| `empty` / `almostempty` | The FIFO is empty / one entry left |
| `overflow` | A write was attempted while the FIFO was full |
| `underflow` | A read was attempted while the FIFO was empty |

## 🏗️ Testbench Architecture

```
fifo_top
 ├── fifo_if      (interface with DUT / TEST / MONITOR modports)
 ├── FIFO         (DUT + embedded SVA)
 ├── fifo_tb      (stimulus: 1000 randomised transactions)
 └── monitor
      ├── fifo_scoreboard  (reference model with a queue → compares data_out)
      └── fifo_cov         (covergroup sampling)
```

| File | Description |
|------|-------------|
| `fifo_trans.sv` | Transaction class with randomised `data_in`, `rst_n`, `wr_en`, `rd_en` |
| `fifo_tb.sv` | Randomises and drives the transactions |
| `monitor.sv` | Samples the interface and sends each transaction to the scoreboard and coverage |
| `fifo_scoreboard.sv` | Queue-based reference model that checks `data_out` and counts correct and failed checks |
| `fifo_cov.sv` | Coverpoints on every control/status signal, crossed with `wr_en` × `rd_en` |
| `shared_pkg.sv` | Shared error and correct counters |

## 🎲 Constraints

- `rst_n` is active **20 %** of the time
- `wr_en` is high **70 %** of the time and `rd_en` **30 %** by default. Both rates can be set through the class constructor

## ✅ Assertions

**Concurrent (SVA), each with a matching `cover property`:**
- `Write_ack` — a write into a non-full FIFO raises `wr_ack`
- `Overflow_Detect` / `Underflow_Detect` — a write when full or a read when empty raises the matching flag
- `Write_ptr_wrap` / `Read_ptr_wrap` — the pointers wrap from 7 back to 0
- `Ptr_threshold` — the pointers never go past the FIFO depth

**Immediate (`assert final`):** reset values, plus the `empty`, `full`, `almostfull`, and `almostempty` flags compared against the internal count.

## 🐞 Bugs Found & Fixed

Verification found 7 bugs in the original RTL. Each one is fixed and marked `// fixed bug` in `rtl/FIFO.sv`:
- `wr_ptr` and `overflow` were not cleared on reset
- `data_out` and `underflow` were not cleared on reset
- `underflow` was combinational, but it should be a sequential (registered) output
- The `count` update was wrong for a simultaneous read and write when the FIFO was **empty** or **full**

## 📊 Coverage Results

| Metric | Coverage |
|--------|----------|
| Statements | 100 % (29/29) |
| Branches | 100 % (34/34) |
| Conditions | 100 % (24/24) |
| Toggles | 100 % |
| Assertions | 100 % (11/11) |
| Cover directives | 100 % (6/6) |

The full report is in [`reports/coverage_report.txt`](reports/coverage_report.txt), and the complete project report is in [`docs/Project_Report.pdf`](docs/Project_Report.pdf).

## 📁 Repository Structure

```
├── rtl/        # FIFO design (with SVA)
├── tb/         # Interface, transaction, driver, monitor, scoreboard, coverage, top
├── sim/        # run.do + src_files.list (QuestaSim)
├── reports/    # Code coverage report
└── docs/       # Project report (PDF)
```

## ▶️ How to Run

Run this from the `sim` folder in QuestaSim:

```tcl
do run.do
```

## 🛠️ Tools & Technologies

- **Language:** SystemVerilog
- **Simulator:** QuestaSim
- **Verification:** constrained-random stimulus, functional coverage, SVA, and a reference-model scoreboard

## 👨‍💻 Author

**Abdalrhman Mohy**
