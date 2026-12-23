# # Assignment 2 — Register Analyzer (x86-64, SASM)

Made by: Nurtaza Turegali (`Nurtazaa`)  
Course: Assembly Programming  
Tool: SASM (NASM, x64, GDB, `io64.inc`)

## What this project does
This is my Assignment 2 repo for checking how x86-64 registers, memory addressing, CPU flags, and bitwise instructions behave in SASM.

Main parts in the code (`src/register_analyzer.asm`):
- loading values into `RAX`, `RBX`, `RCX`, `AL`, `DX`
- testing sub-register overwrites (`AL`, `AX`, `EAX`)
- reading an array (`numbers`) with direct, indirect, and indexed addressing
- checking `ZF`, `CF`, `SF`, and `OF` after `sub` and `add`
- running `AND`, `OR`, `XOR`, `NOT` on `AL` and saving results to memory

Repo layout:
```text
assignment2_register_analyzer/
├── README.md
├── src/
│   └── register_analyzer.asm
└── screenshots/
    ├── 01_rax_init.png
    ├── 02_al_overwrite.png
    ├── 03_rax_zeroed.png
    ├── 04_memory_addressing.png
    ├── 05_flags_zf.png
    ├── 06_flags_cf_sf.png
    ├── 07_flags_of.png
    └── 08_bitwise.png
```

## Registers and sub-registers
In x86-64, general-purpose registers are 64-bit (`RAX`, `RBX`, `RCX`, `RDX`), and smaller names point to parts of them:
- `EAX` / `EBX` / `ECX` / `EDX` — lower 32 bits
- `AX` / `BX` / `CX` / `DX` — lower 16 bits
- `AH`/`AL`, `BH`/`BL`, `CH`/`CL`, `DH`/`DL` — high/low 8-bit parts

What I saw during debugging:
- `value_a`, `value_b`, `value_c` loaded into `RAX` (`0x64` / 100), `RBX` (`0xfa` / 250), `RCX` (`0x1f4` / 500)
- `mov al, [byte_data]` changed only the low byte (`0x3A` / 58)
- after `mov rax, 0x123456789ABCDEF0`, changing `AL` to `0x55` and `AX` to `0x1122` kept the upper bits, while `mov eax, 0xAABBCCDD` zeroed the top 32 bits of `RAX` (that's normal x86-64 behavior so the CPU doesn't stall on old partial-register dependencies)

Special and segment registers:
- `RIP` — next instruction address (moves forward as code runs)
- `RFLAGS` — status flags
- `RSP` — top of the stack
- `RBP` — stack frame base
- `CS`, `DS`, `SS`, `ES` — segment registers (kept for theory, didn't touch them in code)

Screenshots:
- ![01_rax_init](screenshots/01_rax_init.png)
- ![02_al_overwrite](screenshots/02_al_overwrite.png)
- ![03_rax_zeroed](screenshots/03_rax_zeroed.png)

## Addressing modes
- Register & immediate: `mov rax, rbx` (reg to reg), `mov rcx, 100` (immediate), `mov rdx, 0x1234` (immediate). Immediate values are hardcoded in the instruction; register operands come from registers.
- Array `numbers` (`dq 10, 20, 30, 40, 50`) — each item is 8 bytes, so formula is `base + index*8 + disp`:
  - direct: `mov rax, [numbers]` -> `10`
  - indirect: `lea rbx, [numbers]`, `mov rax, [rbx]` -> `indirect_res` = `10`
  - based-indexed: `[rbx + rcx*8]` with `rcx = 2` -> `idx_res_2` = `30`
  - indexed with `rcx` = 1, 2, 4 -> `elem_1` = `20`, `elem_2` = `30`, `elem_4` = `50`

![04_memory_addressing](screenshots/04_memory_addressing.png)

## Flags
Breakpoints were put right after each math line before anything else changed `RFLAGS`.

| Operation | Result | ZF | CF | SF | OF | Why |
| --- | --- | :---: | :---: | :---: | :---: | --- |
| `25 - 25` (64-bit) | `0x0` | 1 | 0 | 0 | 0 | result is 0 |
| `3 - 5` (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 | borrow in unsigned sub, sign bit is 1 |
| `127 + 1` (8-bit) | `0x80` | 0 | 0 | 1 | 1 | signed overflow past +127, sign bit is 1 |

`CF` is for unsigned carry/borrow, `OF` is for signed overflow (when signs wrap the wrong way).

- ![05_flags_zf](screenshots/05_flags_zf.png)
- ![06_flags_cf_sf](screenshots/06_flags_cf_sf.png)
- ![07_flags_of](screenshots/07_flags_of.png)

## Bitwise operations (`bit_a = 0x3C`, `bit_b = 0x0F`)

| Op | Bin A | Bin B | Bin out | Hex | Dec |
| --- | --- | --- | --- | --- | --- |
| `AND` | `0011 1100` | `0000 1111` | `0000 1100` | `0x0C` | `12` |
| `OR` | `0011 1100` | `0000 1111` | `0011 1111` | `0x3F` | `63` |
| `XOR` | `0011 1100` | `0000 1111` | `0011 0011` | `0x33` | `51` |
| `NOT` | `0011 1100` | - | `1100 0011` | `0xC3` | `195` unsigned / `-61` signed |

`AND` keeps bits set in both, `OR` keeps bits set in either, `XOR` shows differences, `NOT` flips every bit and does not touch flags.

![08_bitwise](screenshots/08_bitwise.png)

## How to run in SASM
1. Open SASM in x64 NASM mode.
2. Load `src/register_analyzer.asm`.
3. Build/run (`F9`), add breakpoints on the math/bitwise lines, and step with `F8`.
4. Add `numbers` (type `q`, size `5`), `indirect_res`, `idx_res_2`, `elem_1`, `elem_2`, `elem_4` (`q`), and `and_res`, `or_res`, `xor_res`, `not_res` (`b`) in Memory.

## Reflection
Doing this lab made sub-registers much less confusing — especially seeing `EAX` wipe the top half of `RAX` while `AL` and `AX` leave it alone. Watching `RFLAGS` in GDB also made it obvious why you have to check flags right after the instruction before another op overwrites them.

The hardest part for me was keeping breakpoints in the right spot and reading `not_res` as a byte (`0xC3` / `195` / `-61`) instead of getting thrown off by wider register views. Scaling by 8 for `qword` arrays and using bit masks are things I can actually see myself using in low-level code later.
