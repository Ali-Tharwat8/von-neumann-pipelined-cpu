<div align="center">

<img src="./assets/banner.svg" width="100%" alt="5-STAGE PIPELINED RISC CPU"/>

<a href="https://github.com/Ali-Tharwat8/von-neumann-pipelined-cpu">
<img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=600&size=20&pause=1100&color=F59E0B&center=true&vCenter=true&width=880&height=36&lines=32-Bit+Von+Neumann+5-Stage+Pipeline+(IF+%E2%86%92+ID+%E2%86%92+EX+%E2%86%92+MEM+%E2%86%92+WB);Data+Forwarding+%7C+Load-Use+%26+Structural+Hazard+Unit+%7C+Decode-Stage+Branch+%26+SP;Hardware+%26+SW+Interrupts+(Memory+CCR)+%7C+Custom+28-Instruction+Python+Assembler" alt="Typing animation"/>
</a>

<br/>

<img src="https://img.shields.io/badge/HDL-Synthesizable%20VHDL-818CF8?style=for-the-badge" alt="VHDL"/>
<img src="https://img.shields.io/badge/Toolchain-ModelSim%20%7C%20Quartus%20Prime-38BDF8?style=for-the-badge" alt="ModelSim"/>
<img src="https://img.shields.io/badge/Assembler-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python"/>
<img src="https://img.shields.io/badge/ISA-32--Bit%20RISC%20(28%20Instructions)-34D399?style=for-the-badge" alt="ISA"/>

<br/>

<table align="center">
<tr>
<td align="center"><h2>5</h2><sub>Pipeline Stages<br/>IF · ID · EX · MEM · WB</sub></td>
<td align="center"><h2>32-bit</h2><sub>Datapath &amp; I/O<br/>8 GP Registers</sub></td>
<td align="center"><h2>256K</h2><sub>Unified Words<br/>18-Bit Address Space</sub></td>
<td align="center"><h2>28</h2><sub>ISA Instructions<br/>5-Bit Opcode + Asm</sub></td>
<td align="center"><h2>4</h2><sub>Interrupt Vectors<br/>HW &amp; SW Interrupts</sub></td>
</tr>
</table>

<br/>

**[Overview](#overview) · [Full Schematic](#schematic) · [Pipeline Architecture](#architecture) · [Design Decisions](#decisions) · [Hazards & Forwarding](#hazards) · [Custom Assembler](#assembler) · [Quick Start](#quickstart) · [Contributors](#contributors)**

<br/>

<img src="./assets/pipeline-sim.svg" width="100%" alt="5-Stage Pipelined RISC Processor Animated Forwarding and Hazard Simulation"/>

</div>

---

<a id="overview"></a>
## Overview

A complete **32-bit, 5-stage pipelined RISC processor** designed from scratch in synthesizable **VHDL** (Cairo University Computer Architecture, `CMPG201-25`). Built on a **Von Neumann** architecture (single unified 256K-word memory for instructions and data), the processor resolves structural memory conflicts, RAW data hazards, load-use stalls, early branch resolution, atomic `SWAP`, stack operations (`PUSH`/`POP`/`CALL`/`RET`), and hardware/software interrupts with flag preservation.

A custom **Python assembler** (`scripts/assembler.py`) compiles human-readable assembly with labels and memory directives directly into ModelSim `.mem` files.

---

<a id="schematic"></a>
## Full Processor Datapath & Control Schematic

<div align="center">
<img src="./assets/cpu-schematic.png" width="100%" alt="Complete 32-Bit 5-Stage Pipelined RISC Processor Schematic Design"/>
<br/>
<sub><i>Full hardware schematic extracted from <a href="./Design%20changes.pdf">Design changes.pdf</a> — showing IF/ID/EX/MEM/WB pipeline registers, unified memory, Control Unit, Hazard Detection, Flushing Unit, EX &amp; STD/PUSH Forwarding Units, Decode-stage SP, and Interrupt/CCR logic.</i></sub>
</div>

---

<a id="architecture"></a>
## 5-Stage Pipeline Architecture

```mermaid
flowchart LR
    subgraph IF["1. IF (Fetch)"]
        PC["PC.vhd"] --> MEM1["Unified Memory<br/>Memory.vhd"]
    end
    MEM1 --> IFID["IF/ID<br/>REG"]
    subgraph ID["2. ID (Decode)"]
        IFID --> CU["ControlUnit.vhd<br/>+ Early Branch"]
        IFID --> RF["RegisterFile.vhd<br/>8 x 32-bit (2R / 1W)"]
    end
    CU & RF --> IDEX["ID/EX<br/>REG"]
    subgraph EX["3. EX (Execute)"]
        IDEX --> ALU["ALU.vhd &<br/>ALU_Control.vhd"]
        ALU --> FLAGS["FlagsRegister.vhd<br/>Z · N · C"]
    end
    ALU --> EXMEM["EX/MEM<br/>REG"]
    subgraph MEM["4. MEM (Memory / Stack)"]
        EXMEM --> SP["SP.vhd &<br/>Unified Memory Access"]
    end
    SP --> MEMWB["MEM/WB<br/>REG"]
    subgraph WB["5. WB (Write Back)"]
        MEMWB --> OUT["Write Back -> RF<br/>& OutRegister.vhd"]
    end

    FWD["Forward unit.vhd<br/>+ STD/PUSH Forward"] -.->|"EX/MEM/WB Bypass"| ALU
    HZD["Hazard Detection<br/>& Flushing Unit"] -.->|"Stall / Flush"| PC & IFID & IDEX

    style IFID fill:#111B33,stroke:#38BDF8,color:#FFFFFF
    style IDEX fill:#111B33,stroke:#38BDF8,color:#FFFFFF
    style EXMEM fill:#111B33,stroke:#38BDF8,color:#FFFFFF
    style MEMWB fill:#111B33,stroke:#38BDF8,color:#FFFFFF
    style FWD fill:#0D1117,stroke:#34D399,color:#E2E8F0
    style HZD fill:#0D1117,stroke:#F59E0B,color:#E2E8F0
```

### Top-Level Port Interface (`cpu.vhd`)

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` / `reset` | Input | 1 | Single clock domain + asynchronous reset |
| `int_signal` | Input | 1 | External hardware interrupt request (4-entry vector table via `INTindex`) |
| `in_port` | Input | 32 | External 32-bit input port |
| `out_port` | Output | 32 | External 32-bit output port (latched by `OutRegister.vhd`) |

---

<a id="decisions"></a>
## Key Architectural Design Decisions ([`Design changes.pdf`](./Design%20changes.pdf))

Four targeted microarchitectural optimizations were engineered beyond a textbook 5-stage pipeline:

1. **Early Branch Resolution (EX → ID Stage):** Moved conditional branch evaluation from Execute into Decode so taken branches flush fewer cycles.
2. **Interrupt CCR Saved to Memory (`MEM[20:18]`):** During interrupt servicing, Condition Code Register flags (`Z`, `N`, `C`) are preserved in memory alongside the PC rather than in an execute-stage register, enabling clean nested/interrupt recovery on `RTI`.
3. **Zero-Stall Decode-Stage Stack Pointer (`SP.vhd`):** Moved `SP` into the Decode stage using the same split-cycle write-first / read-second convention as the Register File — consecutive stack instructions (`PUSH`, `POP`, `CALL`, `RET`) always read the latest `SP` without stalling.
4. **`IN` Instruction Hazard Resolution:** Added dedicated forwarding/hazard handling for immediate consumer hazards following `IN` (e.g., `IN R1` followed directly by `ADD R1, R2, R4` or `STD R1, 5(R3)`).

---

<a id="hazards"></a>
## Hazard Resolution, Forwarding & Interrupts

| Subsystem | Implementation | Key Capabilities |
| :--- | :--- | :--- |
| **Data Forwarding** | `Forward unit.vhd` | Full **EX -> EX**, **MEM -> EX**, and **WB -> EX** operand bypassing to eliminate RAW stalls |
| **Store/Push Forwarding** | `The_Almighty_STD_PUSH_Forward_Unit.vhd` | Dedicated forwarding path resolving data dependencies for `STD` and `PUSH` instructions |
| **Hazard & Structural Stalls** | `Hazard Detection Unit.vhd` | Stalls on load-use hazards, Von Neumann structural memory conflicts, `SWAP`, `HLT`, and interrupt servicing |
| **Branch & Flush Control** | `Flushing Unit.vhd`, `StageSelector.vhd` | Early branch resolution in decode stage with zero-penalty prediction and clean pipeline flushing |
| **Interrupts & Stack** | `SP.vhd`, `FlagsRegister.vhd` | Hardware (`int_signal`) and software (`INT`) interrupts saving PC + Z/N/C flags onto stack; `RTI` restores state |

<details>
<summary><b>Pipeline Registers &amp; Core Control Signals</b></summary>

<br/>

| Pipeline Register | Latched State |
| :--- | :--- |
| `IF_ID_REG.vhd` | PC, fetched instruction word, `in_port` sample |
| `ID_EX_REG.vhd` | Decoded control bundle, register operands, sign/zero-extended immediates |
| `EX_MEM_REG.vhd` | ALU result, store data, memory/stack controls, updated flags |
| `MEM_WB_REG.vhd` | Memory/ALU result, destination register index, `RegWrite` / `MemToReg` |

Core control signals generated by `ControlUnit.vhd`: `MemoryRead/Write`, `RegWrite`, `ALUSource`, `MemToReg`, `Jump`, `SPWrite`, `IsSwap`.

</details>

---

<a id="assembler"></a>
## Custom Python Assembler (`scripts/assembler.py`)

Compiles assembly programs supporting all **32 opcodes**, label-based jumps/branches, hex immediates, and memory layout directives (`.org`, `.start`, `.hw_int`, `.int0`, `.int1`):

```assembly
.start 0004
    ldm r1, 0005
    ldm r2, 0003
    add r3, r1, r2
    out r3
    hlt
```

```bash
# Assemble into ModelSim-compatible memory initialization file
python3 scripts/assembler.py scripts/program.asm scripts/out.mem
```

---

<a id="structure"></a>
## Repository Structure

```text
von-neumann-pipelined-cpu/
├── cpu.vhd                                 # Top-level 5-stage pipelined processor
├── PC.vhd & SP.vhd                         # Program Counter & Stack Pointer
├── Memory.vhd                              # Unified 256K-word Von Neumann memory
├── RegisterFile.vhd & OutRegister.vhd      # 8x32-bit Register File (2R/1W) & Output Port
├── ControlUnit.vhd & ALU_Control.vhd       # Main & ALU control decoders
├── ALU.vhd & FlagsRegister.vhd             # 32-bit ALU & Z/N/C flags register
├── IF_ID_REG.vhd / ID_EX_REG.vhd / EX_MEM_REG.vhd / MEM_WB_REG.vhd
├── Forward unit.vhd & The_Almighty_STD_PUSH_Forward_Unit.vhd
├── Hazard Detection Unit.vhd & Flushing Unit.vhd & StageSelector.vhd
├── debug_instruction.vhd                   # Waveform instruction mnemonic decoder
├── run_example.do                          # ModelSim compile & simulation macro
└── scripts/
    ├── assembler.py                        # Custom 32-opcode Python assembler
    ├── program.asm                         # Sample assembly program
    └── out.mem & reg.mem                   # Generated memory & register init files
```

---

<a id="quickstart"></a>
## Quick Start (ModelSim)

1. Assemble your program:
   ```bash
   python3 scripts/assembler.py scripts/program.asm scripts/out.mem
   ```
2. Open **ModelSim** in the repository root and run the simulation script:
   ```tcl
   do run_example.do
   ```

---

<a id="contributors"></a>
## Team & Contributors

Developed by a 4-engineer team at the **Faculty of Engineering, Cairo University** (Computer Architecture, Fall 2025):

<div align="center">
<table>
<tr>
<td align="center"><a href="https://github.com/Ali-Tharwat8"><img src="https://github.com/Ali-Tharwat8.png?size=96" width="64" height="64" alt="Ali Tharwat"/><br/><sub><b>Ali Tharwat</b></sub></a><br/><sub><code>@Ali-Tharwat8</code></sub></td>
<td align="center"><a href="https://github.com/abdulrhman-dev"><img src="https://github.com/abdulrhman-dev.png?size=96" width="64" height="64" alt="Abdelrahman Jalal"/><br/><sub><b>Abdelrahman Jalal</b></sub></a><br/><sub><code>@abdulrhman-dev</code></sub></td>
<td align="center"><a href="https://github.com/Abdallah-Tarek-prog"><img src="https://github.com/Abdallah-Tarek-prog.png?size=96" width="64" height="64" alt="Abdallah Tarek"/><br/><sub><b>Abdallah Tarek</b></sub></a><br/><sub><code>@Abdallah-Tarek-prog</code></sub></td>
<td align="center"><a href="https://github.com/AhmedMaged239"><img src="https://github.com/AhmedMaged239.png?size=96" width="64" height="64" alt="Ahmed Maged"/><br/><sub><b>Ahmed Maged</b></sub></a><br/><sub><code>@AhmedMaged239</code></sub></td>
</tr>
</table>
</div>
