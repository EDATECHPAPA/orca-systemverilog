# orca-systemverilog

SystemVerilog / Verilog / UVM syntax highlighting and language configuration plugin for [Orca](https://github.com/stablyai/orca-plugins).

> **Important Manifest Note**: Per Orca manifest rules (`manifestVersion: 2`), third-party / community plugins must NOT use the reserved `orca-` prefix in `orca-plugin.json`'s `"id"`. Therefore, this repository is named `orca-systemverilog`, while the plugin `"id"` in `orca-plugin.json` is `"systemverilog"` (installing as `edatechpapa.systemverilog`).

## Supported File Extensions

- `.sv` — SystemVerilog design & testbench
- `.svh` — SystemVerilog header / UVM package include
- `.svp` — SystemVerilog protected / package sources
- `.v` — Verilog-2001 / Verilog-1995 RTL
- `.vh` — Verilog header

## Features

- IEEE 1800-2017 SystemVerilog & IEEE 1364 Verilog TextMate syntax highlighting
- SVA (SystemVerilog Assertions), covergroups, constraints, interfaces, and modports
- Common UVM macros (`uvm_info`, `uvm_component_utils`, `uvm_object_utils`, etc.) & compiler directives
- Language configuration: comment toggling (`//`, `/* */`), bracket matching, auto-closing pairs, and `begin`/`end` block folding

## Installation

Install directly from GitHub in Orca:

```bash
orca plugin install https://github.com/EDATECHPAPA/orca-systemverilog.git
```

### Community Catalog release entry

The following `releases` entry was generated from the committed baseline
`ac1cf898d9995b1350bb186e920bcd5b8763ac3b`. Generate a fresh entry with
`orca plugin release-entry . --json` after committing the intended release;
the commit and content hash below refer to that baseline, not later commits.

```json
{
  "version": "1.0.0",
  "commit": "ac1cf898d9995b1350bb186e920bcd5b8763ac3b",
  "contentHash": "f09242205eeeea4e751a75d2b1495e01408ff236ab0ebbe6589e1c2eaff12b5e",
  "execution": "data",
  "minimumOrca": "1.4.246",
  "name": "SystemVerilog",
  "contributes": [
    {
      "kind": "syntaxes",
      "name": "SystemVerilog",
      "detail": ".sv, .svh, .svp, .v, .vh"
    }
  ],
  "fileTypes": ["sv", "svh", "svp", "v", "vh"]
}
```

## Development & Verification

```bash
# Live reload during development
orca plugin dev watch .

# Offline manifest & grammar validation
orca plugin validate .

# Render / syntax check
orca plugin check .

# Generate catalog release entry from committed HEAD
orca plugin release-entry .
```

See [docs/PRD.md](docs/PRD.md) for formal requirements, PR breakdown, and multi-agent orchestration plan.
