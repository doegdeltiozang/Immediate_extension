# Subproject 05 - RISC-V Immediate Reconstruction

## Engineering objective

Reconstruct the non-contiguous immediate fields used by the supported I-, S-,
and B-type instruction formats, then sign-extend them to the 32-bit datapath.

```mermaid
flowchart TD
    IN[Instruction word] --> SEL{ImmSrc}
    SEL -->|00| I[I-type: 31:20]
    SEL -->|01| S[S-type: 31:25 + 11:7]
    SEL -->|10| B[B-type: 31 + 7 + 30:25 + 11:8 + 0]
    I --> EXT[Sign extension]
    S --> EXT
    B --> EXT
    EXT --> OUT[Imm_Ext]
```

## Design considerations

- I-type and S-type values are 12-bit signed immediates.
- B-type immediates are assembled from scattered fields and include an implicit
  zero least-significant bit because branch targets are at least 2-byte aligned.
- `ImmSrc=11` is outside the implemented scope and resolves to zero.

## Verification strategy

The regression uses known machine encodings for positive and negative I, S, and
B immediates. Negative vectors specifically exercise sign replication into the
upper 20 or 19 bits.

## Run

```bash
vsim -c -do run_questa.do
gtkwave sign_extend.vcd
```

Expected verdict: `TEST SIGN EXTEND PASSED`.

## Review focus

This subproject demonstrates direct reasoning from an ISA bit layout to RTL
concatenation logic, including alignment and sign semantics.

## Verification matrix

| Format | Positive case | Negative case | Structural property |
|---|---:|---:|---|
| I-type | `+5` | `-4` | Contiguous `instr[31:20]` |
| S-type | `+8` | `-8` | Split upper/lower fields |
| B-type | `+12` | `-8` | Scattered fields plus implicit bit zero |
| Unsupported selector | - | - | Deterministic zero output |

## Integration role

The output feeds effective-address generation, I-type ALU operations, and branch
target generation. A single reconstruction error can therefore corrupt data
accesses, arithmetic immediates, and control flow.

## Scope boundary

U-type and J-type formats are not implemented because `LUI`, `AUIPC`, `JAL`, and
`JALR` are outside the current processor subset.
