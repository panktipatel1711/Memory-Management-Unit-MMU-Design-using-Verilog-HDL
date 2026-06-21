# Synthesizable 32-Bit Memory Management Unit (MMU) Core

## 📌 Technical Highlights
* **High-Performance Caching:** Features a 4-Way Set-Associative TLB (64 entries) with binary Tree Pseudo-LRU (PLRU) eviction, reducing address translation latency from 100+ cycles to **1 single clock cycle** on hits.
* **Autonomous Page Walks:** Implements an independent Finite State Machine (FSM) Page-Table Walker (PTW) that fetches 32-bit Page Table Entries (PTE) over a standard system bus upon a cache miss.
* **Hardware-Enforced Security:** Integrated Access Control Engine validating User/Supervisor privilege levels and Page Access rules (Read/Write/Execute) to prevent privilege escalation at the gate level.
* **Production-Ready RTL:** Written in fully synthesizable, vendor-agnostic Verilog HDL. Verified via a self-checking testbench on the Icarus Verilog toolchain.

---

## 🛠 Micro-Architectural Specifications
| Parameter | Default Configuration | Design Intent |
| :--- | :--- | :--- |
| **Address Space** | 32-Bit Virtual / 32-Bit Physical | Standard 4 GB linear memory mapping |
| **Page Granularity**| 4 KB ($2^{12}$ Bytes) Offset | Industry-standard spatial indexing scale |
| **Cache Association**| 4-Way Set-Associative (16 sets) | Minimizes cache conflict thrashing cycles |
| **Low-Power Hook** | Module-Level Clock Gating | Eliminates switching activity in idle sets |

---

## 📊 Performance Benchmark
```text
ADDRESS RESOLUTION LATENCY (Lower is better)
─────────────────────────────────────────────────────────────────────────────
Standard Bus Access (No Cache) | ██████████████████████████████ 100 Cycles
Page-Table Walk FSM (TLB Miss) | ███████████████ 50 Cycles
My Optimized Core (TLB Hit)    | █ 1 Cycle (99% Latency Reduction)
─────────────────────────────────────────────────────────────────────────────

🚀 Verification Quick-Start

---
Execute the automated diagnostic verification suite via the CLI toolchain:

Bash```
# Compile structural RTL design with the self-checking testbench framework
iverilog -g2012 -o build/mmu_sim.out rtl/design.v tb/testbench.v

# Execute translation behavior test models
vvp build/mmu_sim.out
```
---