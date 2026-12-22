# `asm/` — Reconstructed GODS (DOS) Game-Logic Assembly

Clean, annotated **Borland TASM 2.0 (16-bit 8086)** source reconstruction of the
**game logic and mechanics** in `game/GAME.EXE`, plus the **6 pure-logic routines**
hosted inside `game/VGA.EXE`.

Low-level hardware/driver internals (`VGA`/`EGA`/`TGA` video hardware,
`ADL`/`ROL`/`BPR`/`TDY` sound hardware, `GODS.EXE`/`INSTALL.EXE`/`INTRO*.EXE`,
and DOS/BIOS/joystick I/O internals at `CS:0x2290–0x2C50`) are **out of scope**
and represented via symbolic driver-API equates in [`include/driver_api.inc`](include/driver_api.inc).

## Conventions

- **Toolchain target:** Borland Turbo Assembler (TASM) 2.0 (`16-bit 8086`, real mode, `JUMPS` + `/m`).
- **Address provenance:** Every instruction carries a `; CS:xxxx  <HEX>` or `; VGA:xxxx  <HEX>`
  comment giving the exact segment-relative offset and original machine bytes.
  (`analysis/disasm/cs_full.asm` uses linear origin `0x10000`, so `CS_offset = linear - 0x10000`.)
- **Evidence discipline:** Mirrors `../CLAUDE.md` — every symbol, constant, and comment traces
  to the disassembly or `[PROVEN]`/`[STATIC]` findings in `../docs/`. Unknowns remain `sub_XXXX` /
  `loc_XXXX` rather than invented names.
- **Self-modifying code (`SMC`):** `GAME.EXE` toggles `NOP` (`90h`) / `RET` (`0C3h`) bytes in `CS:`
  at runtime (e.g., `smc_gate_071D`, `smc_gate_767A`, `smc_gate_D211`). Every gate carries its exact
  `smc_gate_XXXX` label and explicit `SMC ->` annotation.
- **Driver calls:** `36 FF 1E <slot>` far calls into `SS:0x5252..0x5326` are written with
  `CALL_GFX <export>` / `CALL_SND <export>` macros.

## Verification

Run the mechanical verifier against `analysis/disasm/cs_full.asm` / `vga_full.asm`:

```sh
for f in asm/0*.asm; do
  python3 tools/asm_recon.py verify "$f" --source cs || exit 1
done
python3 tools/asm_recon.py verify asm/10_vga_hosted_logic.asm --source vga
python3 tools/asm_recon.py coverage
```

`verify` checks strictly contiguous range coverage (no gaps/duplicates), normalized mnemonic
and operand equivalence, exact branch/call target resolution, and zero undefined symbols.

## Module Map & Progress

| Phase | Module | Source | Range(s) | Status | Contents |
|---|---|---|---|---|---|
| 1 | `include/driver_api.inc` | — | — | Done | 41 GFX + 13 SND exports & `CALL_GFX`/`CALL_SND` macros |
| 1 | `include/constants.inc` | — | — | Done | Proven `DS:`/`SS:` globals, player states, constants |
| 1 | `include/structs.inc` | — | — | Done | Proven record field offsets |
| 1 | `symbols.json` | — | — | Done | Master symbol table + 7 verified alignment/inline-data overrides |
| 2 | `10_vga_hosted_logic.asm` | `vga` | `00B6-0391`, `06E6-0787` | Done | 6 pure-logic routines hosted in `VGA.EXE` (exports 37,38,39,40,36,32) |
| 2 | `00_main_loop.asm` | `cs` | `0000-1044` | Done | Entry, `main_tick`, pause/quit, death/respawn, HUD, teleport arrival |
| 2 | `04_player.asm` | `cs` | `434E-6068` | Done | Message-line mailbox, fall/air helpers, 29-state player SM, camera, event probe |
| 3 | `03_level_and_triggers.asm` | `cs` | `30D4-434D` | Done | Level/map load dispatch, GFX thunks, 17 cond predicates, 15 action verbs |
| 3 | `06_barriers_and_guardians.asm` | `cs` | `73EC-8FEE` | Done | Destructible blocks, line barriers (sel 7–10), level init (`8C34`), guardians |
| 4 | `01_objects_hazards.asm` | `cs` | `1045-224D` | Done | Object walkers, levers, scenery, spikes, inv panel, camera init, obj desc |
| 4 | `05_shop_passwords_events.asm` | `cs` | `6069-73EB` | Done | Crouch pickup/drop, tally/level exit, password gen, shop screen |
| 5 | `07_combat_projectiles.asm` | `cs` | `8FEF-A90A` | Done | Player weapons, movers (hunter/bomb/axe), starburst, occupancy grid |
| 5 | `08_entities_ai.asm` | `cs` | `A90B-F543` | Done | Damage/difficulty, sel 1/2/4/5/11 spawners, guardians, Sys A/B pipelines |
| 6 | `09_pathfinding.asm` | `cs` | `F544-FFCE` | Done | Cost-bounded graph-search enemy pathfinder & grid-scan entry |
| 6 | `02_menus_and_io_iface.asm` | `cs` | `224E-30D3` | Done | OS/BIOS/joystick I/O boundary, RNG mixer (`2375`), overlay loaders, menus |
| 6 | `data_tables.inc` | `DS`/`SS` | — | Done | Verbatim dispatch & lookup tables extracted from `game/GAME.EXE` |
