# 5-Stage Pipelined CPU in VHDL

A complete implementation of a 32-bit RISC-style pipelined processor with Von Neumann architecture, perfect branch prediction, hardware interrupt support, and advanced forwarding mechanisms.

## Architecture Overview

This CPU implements a Von Neumann architecture with a classic 5-stage pipeline, featuring unified memory for both instructions and data. The processor includes perfect branch prediction capabilities and comprehensive hazard handling.

### Pipeline Stages

1. **Instruction Fetch (IF)**: Retrieves instructions from memory and updates Program Counter
2. **Instruction Decode (ID)**: Decodes instructions, reads register file, and generates control signals
3. **Execute (EX)**: Performs ALU operations and branch/jump calculations
4. **Memory Access (MEM)**: Handles memory reads/writes and stack operations
5. **Write Back (WB)**: Writes results back to register file

## Key Features

### Core Capabilities
- **Von Neumann Architecture**: Unified memory space for instructions and data
- **Perfect Branch Prediction**: Zero-cycle branch penalty with accurate prediction
- **32-bit Data Path**: Full 32-bit instruction and data processing
- **8 General Purpose Registers**: Accessible via 3-bit addressing
- **18-bit Address Space**: Supports up to 256K words of unified memory
- **Hardware Interrupts**: Dedicated interrupt handling with flag preservation
- **Stack Operations**: Built-in stack pointer management for PUSH/POP and procedure calls

### Hazard Management
- **Data Hazard Detection**: Identifies RAW (Read-After-Write) dependencies
- **Forwarding Unit**: Bypasses data from pipeline registers to avoid stalls
- **Load-Use Hazard Handling**: Detects and stalls pipeline when necessary
- **Memory Hazard Detection**: Prevents conflicts during memory operations

### Advanced Features
- **Perfect Branch Prediction**: Eliminates branch misprediction penalties
- **Von Neumann Memory Access**: Single unified memory for both code and data
- **Flag Register**: Maintains Zero, Negative, and Carry flags for conditional operations
- **Swap Instruction Support**: Special handling for register swap operations
- **I/O Ports**: 32-bit input and output ports for external communication

## Control Signals

The control unit generates the following key signals:

| Signal | Purpose |
|--------|---------|
| `MemoryRead/Write` | Memory access control |
| `RegWrite` | Register file write enable |
| `ALUSource` | Selects ALU operand sources |
| `MemToReg` | Selects data to write back to registers |
| `Jump` | Enables jump/branch operations |
| `SPWrite` | Stack pointer update control |
| `IsSwap` | Identifies swap instructions |

## Forwarding Paths

The processor implements multiple forwarding paths to minimize stalls:

- **EX-to-EX Forwarding**: Forwards ALU results to next instruction
- **MEM-to-EX Forwarding**: Forwards memory stage results to execute stage
- **WB-to-EX Forwarding**: Forwards write-back data to execute stage
- **Special STD/PUSH Forwarding**: Handles store/push data dependencies

## Interrupt Handling

- Hardware interrupt signal (`int_signal`) triggers interrupt sequence
- Automatic PC and flag preservation
- Interrupt vector table support (4 entries via `INTindex`)
- Return from interrupt (RTI) restores flags and PC

## Pipeline Registers

| Register | Contents |
|----------|----------|
| **IF/ID** | PC, Instruction, Input Port Data |
| **ID/EX** | Control Signals, Register Data, Immediate Values |
| **EX/MEM** | ALU Result, Memory Data, Control Signals, Flags |
| **MEM/WB** | Memory/ALU Results, Write Address, Control Signals |

## Special Instructions

- **CALL**: Procedure call with return address push
- **RET/RTI**: Return from procedure/interrupt
- **INT**: Software interrupt
- **SWAP**: Atomic register swap operation
- **HLT**: Halt processor (freezes pipeline)

## Stall Conditions

The processor stalls under these conditions:

1. Load-use hazard (data not ready from memory)
2. Memory operation conflicts
3. Hardware interrupt servicing
4. Swap instruction execution
5. Halt instruction

## Timing

- **Clock**: Single clock domain
- **Reset**: Asynchronous reset supported
- **Memory Access**: Single-cycle read/write operations
- **Pipeline Latency**: 5 cycles from fetch to write-back

## Port Interface

```vhdl
Inputs:
  - clk: System clock
  - reset: Asynchronous reset
  - int_signal: Hardware interrupt request
  - in_port: 32-bit input data port

Outputs:
  - out_port: 32-bit output data port
```

## Custom Assembler

The project includes a Python-based assembler that converts assembly code to machine code compatible with our CPU architecture.

**Features:**
- Supports all 32 instruction opcodes
- Label-based addressing for jumps and branches
- Hexadecimal immediate value support
- Memory organization directives (`.org`, `.start`, `.hw_int`, `.int0`, `.int1`)
- Generates ModelSim-compatible memory initialization files

**Usage:**
```bash
python assembler.py input.asm output.mem
```

**Example Assembly Code:**
```assembly
.start 0004
    ldm r1, 0005
    ldm r2, 0003
    add r3, r1, r2
    out r3
    hlt
```

The assembler automatically resolves labels, handles immediate values, and formats output for direct loading into simulation memory.

## Design Highlights

- **Von Neumann Architecture**: Single unified memory space simplifies memory management
- **Perfect Branch Prediction**: Reduces pipeline bubbles and improves throughput
- **Fully synthesizable VHDL code**
- **Modular component-based architecture**
- **Comprehensive hazard detection and resolution**
- **Support for nested interrupts**
- **Efficient forwarding reduces pipeline stalls**

## Implementation Notes

- **Von Neumann Architecture**: Single memory space accessed sequentially for instructions and data
- Uses behavioral VHDL style for clarity
- Memory is implemented as unified RAM accessible for both instruction fetch and data operations
- Register file supports dual read ports and single write port
- All control logic is combinational except pipeline registers
- Perfect prediction achieved through early branch resolution in decode stage

## Testing Considerations

Test scenarios should cover:
- Data hazards with various forwarding paths
- Load-use hazards requiring stalls
- Branch/jump instructions and mispredictions
- Hardware interrupts during various pipeline states
- Stack operations and nested calls
- Memory access conflicts

## Contributors

This CPU design was developed by:

- **Abdelrahman Jalal** - https://github.com/abdulrhman-dev
- **Ali Tharwat** - https://github.com/Ali-Tharwat8
- **Abdallah Tarek** - https://github.com/Abdallah-Tarek-prog
- **Ahmed Maged** - https://github.com/AhmedMaged239
  

Developed as part of a computer architecture course/project.

*5-Stage Pipelined RISC Processor - VHDL Implementation*
