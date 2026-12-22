#!/usr/bin/env python3
"""
tools/asm_recon.py — TASM 2.0 assembly reconstruction & verification tool for GODS (DOS).

Subcommands:
  extract-range <start_hex> <end_hex> [--source cs|vga] [--out <file>]
      Extract a range from analysis/disasm/cs_full.asm (or vga_full.asm) into
      clean TASM 2.0-style assembly annotated with symbols from asm/symbols.json
      and `; CS:xxxx  <HEX>` / `; VGA:xxxx  <HEX>` provenance comments.

  verify <asm_file> [--source cs|vga]
      Mechanically verify a reconstructed .asm file against the original ndisasm
      listing (and raw byte_overrides in asm/symbols.json):
        - Strictly contiguous coverage of every declared `; RANGE:` span
        - Exact mnemonic & operand equivalence (after TASM syntax & symbol normalization)
        - Exact resolution of branch/call target addresses
        - Zero undefined symbols (checked against local labels, asm/include/*.inc, symbols.json)

  coverage
      Print per-module reconstruction status across GAME.EXE CS:0x0000-0xFFCF
      and the 6 pure-logic routines hosted in VGA.EXE.
"""

from __future__ import annotations

import argparse
import glob
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DISASM_CS = ROOT / "analysis" / "disasm" / "cs_full.asm"
DISASM_VGA = ROOT / "analysis" / "disasm" / "vga_full.asm"
SYMBOLS_PATH = ROOT / "asm" / "symbols.json"
INCLUDE_DIR = ROOT / "asm" / "include"
ASM_DIR = ROOT / "asm"

BRANCH_MNEMS = {
    "call", "jmp",
    "ja", "jae", "jb", "jbe", "jc", "jcxz", "je", "jg", "jge", "jl", "jle",
    "jna", "jnae", "jnb", "jnbe", "jnc", "jne", "jng", "jnge", "jnl", "jnle",
    "jno", "jnp", "jns", "jnz", "jo", "jp", "jpe", "jpo", "js", "jz",
    "loop", "loope", "loopne", "loopnz", "loopz",
}

TASM_KEYWORDS = {
    "byte", "word", "dword", "ptr", "short", "near", "far", "offset", "seg",
    "al", "ah", "bl", "bh", "cl", "ch", "dl", "dh",
    "ax", "bx", "cx", "dx", "si", "di", "bp", "sp", "ip",
    "cs", "ds", "es", "ss",
    "db", "dw", "dd", "nop", "ret", "retf", "iret",
    "mov", "movsb", "movsw", "lodsb", "lodsw", "stosb", "stosw", "cmpsb", "cmpsw", "scasb", "scasw",
    "rep", "repe", "repne", "repz", "repnz", "cld", "std", "cli", "sti", "clc", "stc", "cmc",
    "push", "pop", "pushf", "popf", "xchg", "lea", "lds", "les", "cbw", "cwd", "lahf", "sahf",
    "add", "adc", "sub", "sbb", "inc", "dec", "neg", "not", "cmp", "test",
    "and", "or", "xor", "mul", "imul", "div", "idiv",
    "shl", "shr", "sar", "sal", "rol", "ror", "rcl", "rcr",
    "in", "out", "int", "into", "hlt", "wait", "xlat", "daa", "das", "aaa", "aas", "aam", "aad",
    "call_gfx", "call_snd",
} | BRANCH_MNEMS

# Planned module layout (mirrors asm/README.md)
MODULES = [
    ("00_main_loop.asm", "cs", [(0x0000, 0x1044)], "Entry, main_tick, pause/quit, death/respawn, HUD overlay, teleport arrival"),
    ("01_objects_hazards.asm", "cs", [(0x1045, 0x224D)], "Object walkers, levers, scenery, spikes, inv panel, camera init, obj desc"),
    ("02_menus_and_io_iface.asm", "cs", [(0x224E, 0x30D3)], "OS/BIOS/joystick I/O stubs, RNG mixer, overlay loaders, title/password menus"),
    ("03_level_and_triggers.asm", "cs", [(0x30D4, 0x434D)], "Level/map load dispatch, GFX thunks, 17 cond predicates, 15 action verbs"),
    ("04_player.asm", "cs", [(0x434E, 0x6068)], "Message-line mailbox, fall/air helpers, 29-state player SM, camera, event probe"),
    ("05_shop_passwords_events.asm", "cs", [(0x6069, 0x73EB)], "Crouch pickup/drop, tally/level exit, password gen, shop screen"),
    ("06_barriers_and_guardians.asm", "cs", [(0x73EC, 0x8FEE)], "Destructible blocks, line barriers (sel 7-10), level init (8C34), guardians"),
    ("07_combat_projectiles.asm", "cs", [(0x8FEF, 0xA90A)], "Player weapons, movers (hunter/bomb/axe), starburst, occupancy grid"),
    ("08_entities_ai.asm", "cs", [(0xA90B, 0xF543)], "Damage/difficulty, sel 1/2/4/5/11 spawners, guardians, Sys A/B pipelines"),
    ("09_pathfinding.asm", "cs", [(0xF544, 0xFFCE)], "Cost-bounded graph-search enemy pathfinder"),
    ("10_vga_hosted_logic.asm", "vga", [(0x00B6, 0x0391), (0x06E6, 0x0787)], "6 pure-logic routines hosted in VGA.EXE (exports 37, 38, 39, 40, 36, 32)"),
]


def load_symbols() -> dict:
    if not SYMBOLS_PATH.exists():
        return {}
    return json.loads(SYMBOLS_PATH.read_text(encoding="utf-8"))


def parse_hex(s: str) -> int:
    s = s.strip().lower()
    if s.endswith("h"):
        return int(s[:-1], 16)
    if s.startswith("0x"):
        return int(s[2:], 16)
    return int(s, 16)


def parse_int_literal(tok: str) -> int | None:
    t = tok.strip().lower()
    if not t:
        return None
    neg = False
    if t.startswith("-"):
        neg = True
        t = t[1:].strip()
    elif t.startswith("+"):
        t = t[1:].strip()
    try:
        if t.startswith("0x"):
            v = int(t[2:], 16)
        elif t.endswith("h") and re.fullmatch(r"[0-9][0-9a-f]*h", t):
            v = int(t[:-1], 16)
        elif t.endswith("b") and re.fullmatch(r"[01]+b", t):
            v = int(t[:-1], 2)
        elif re.fullmatch(r"[0-9]+", t):
            v = int(t, 10)
        else:
            return None
        return -v if neg else v
    except ValueError:
        return None


def fmt_hex_tasm(val: int) -> str:
    val = val & 0xFFFF
    if val < 10:
        return str(val)
    s = f"{val:X}h"
    if s[0] in "ABCDEF":
        s = "0" + s
    return s


def fmt_hex_byte_tasm(val: int) -> str:
    val = val & 0xFF
    if val < 10:
        return str(val)
    s = f"{val:02X}h"
    if s[0] in "ABCDEF":
        s = "0" + s
    return s


def load_disasm(source: str, symbols: dict) -> list[tuple[int, str, str]]:
    """Return sorted list of (offset, hex_bytes_upper, mnemonic_str) for source 'cs' or 'vga'."""
    if source == "cs":
        path, base, max_off = DISASM_CS, 0x10000, 0xFFCF
    elif source == "vga":
        path, base, max_off = DISASM_VGA, 0x0, 0xFFFF
    else:
        raise ValueError(f"Unknown source: {source}")

    entries: dict[int, tuple[int, str, str]] = {}
    with path.open("r", encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^([0-9A-Fa-f]{8})\s+([0-9A-Fa-f]+)\s+(.*)$", line.rstrip("\n"))
            if not m:
                continue
            addr = int(m.group(1), 16) - base
            if addr < 0 or addr > max_off:
                continue
            entries[addr] = (addr, m.group(2).upper(), m.group(3).strip())

    # Apply verified byte_overrides (e.g. CS:0x48AF alignment padding byte)
    ov_key = "cs" if source == "cs" else "vga"
    overrides = symbols.get("byte_overrides", {}).get(ov_key, {})
    for spec in overrides:
        # Each spec: { "replace_range": ["0x48AF", "0x48B4"], "instructions": [["0x48AF", "00", "db 0"], ...] }
        lo = parse_hex(spec["replace_range"][0])
        hi = parse_hex(spec["replace_range"][1])
        for a in [k for k in entries if lo <= k <= hi]:
            del entries[a]
        for a_s, hx, mn in spec["instructions"]:
            a = parse_hex(a_s)
            entries[a] = (a, hx.upper(), mn.strip())

    return [entries[k] for k in sorted(entries)]


def build_symbol_maps(symbols: dict, source: str) -> tuple[dict[int, str], dict[int, str], dict[int, str], dict[int, str], dict[int, str]]:
    """Return (code_map, ds_map, ss_map, gfx_map, snd_map) mapping int addr -> name."""
    code_key = "cs_procs" if source == "cs" else "vga_procs"
    code_map: dict[int, str] = {}
    for k, v in symbols.get(code_key, {}).items():
        code_map[parse_hex(k)] = v["name"] if isinstance(v, dict) else v
    if source == "cs":
        for k, v in symbols.get("smc_gates", {}).items():
            code_map.setdefault(parse_hex(k), v["name"] if isinstance(v, dict) else v)
        for k, v in symbols.get("cs_labels", {}).items():
            code_map.setdefault(parse_hex(k), v["name"] if isinstance(v, dict) else v)
    else:
        for k, v in symbols.get("vga_labels", {}).items():
            code_map.setdefault(parse_hex(k), v["name"] if isinstance(v, dict) else v)

    ds_map = {parse_hex(k): (v["name"] if isinstance(v, dict) else v) for k, v in symbols.get("ds_vars", {}).items()}
    ss_map = {parse_hex(k): (v["name"] if isinstance(v, dict) else v) for k, v in symbols.get("ss_vars", {}).items()}
    gfx_map = {parse_hex(k): (v["name"] if isinstance(v, dict) else v) for k, v in symbols.get("gfx_exports", {}).items()}
    snd_map = {parse_hex(k): (v["name"] if isinstance(v, dict) else v) for k, v in symbols.get("snd_exports", {}).items()}
    return code_map, ds_map, ss_map, gfx_map, snd_map


def parse_include_equates() -> dict[str, int]:
    """Parse NAME EQU <expr> from all asm/include/*.inc files."""
    equates: dict[str, int] = {}
    if not INCLUDE_DIR.exists():
        return equates
    for inc in sorted(INCLUDE_DIR.glob("*.inc")):
        for raw in inc.read_text(encoding="utf-8").splitlines():
            line = raw.split(";", 1)[0].strip()
            if not line:
                continue
            m = re.match(r"^([A-Za-z_@][A-Za-z0-9_@]*)\s+[Ee][Qq][Uu]\s+(.+)$", line)
            if m:
                name = m.group(1)
                rhs = m.group(2).strip()
                val = parse_int_literal(rhs)
                if val is not None:
                    equates[name] = val
                elif rhs in equates:
                    equates[name] = equates[rhs]
                else:
                    # Simple base + offset or slot formula like (GFX_SLOT_BASE + 4*N)
                    m2 = re.fullmatch(r"\(?([A-Za-z_@][A-Za-z0-9_@]*)\s*\+\s*([0-9]+)\s*\*\s*([0-9]+)\)?", rhs)
                    if m2 and m2.group(1) in equates:
                        equates[name] = equates[m2.group(1)] + int(m2.group(2)) * int(m2.group(3))
                    else:
                        # Also support literal name -> symbolic constant (mark present)
                        equates[name] = equates.get(rhs, 0)
    return equates


def ndisasm_to_tasm_operands(
    mnem: str,
    hx: str,
    addr: int,
    source: str,
    code_map: dict[int, str],
    ds_map: dict[int, str],
    ss_map: dict[int, str],
    gfx_map: dict[int, str],
    snd_map: dict[int, str],
    local_labels: set[int],
) -> tuple[str, str]:
    """Convert an ndisasm instruction line to (tasm_instruction, extra_comment)."""
    comments: list[str] = []

    # Exact driver call: 36 FF 1E xxxx -> CALL_GFX / CALL_SND macro
    if source == "cs" and hx.startswith("36FF1E") and len(hx) == 10:
        slot = int(hx[8:10] + hx[6:8], 16)
        if slot in gfx_map:
            return f"CALL_GFX {gfx_map[slot]}", f"SS:{slot:04X}h"
        if slot in snd_map:
            return f"CALL_SND {snd_map[slot]}", f"SS:{slot:04X}h"

    # Special db/dw directive from byte_overrides
    if mnem.startswith(("db ", "dw ")):
        return mnem, "data/alignment"

    parts = mnem.split(None, 1)
    op = parts[0].lower()
    args_str = parts[1].strip() if len(parts) > 1 else ""

    # Clean ndisasm far call quirks like "call word 0x30ec:word 0x0"
    if op == "call" and "word far [" in args_str:
        args_str = args_str.replace("word far [", "dword ptr [")
    if op == "call" and re.match(r"^word 0x[0-9a-f]+:word 0x[0-9a-f]+$", args_str, re.I):
        m = re.match(r"^word (0x[0-9a-f]+):word (0x[0-9a-f]+)$", args_str, re.I)
        seg = int(m.group(1), 16)
        off = int(m.group(2), 16)
        return f"call far ptr {fmt_hex_tasm(seg)}:{fmt_hex_tasm(off)}", "relocated far call"

    # Branch/call immediate target substitution
    if op in BRANCH_MNEMS and args_str.startswith("0x") and "," not in args_str:
        tgt = int(args_str, 16)
        if tgt in code_map:
            sym = code_map[tgt]
            if op == "jmp" and hx.startswith("EB"):
                return f"jmp short {sym}", ""
            return f"{op} {sym}", ""
        if tgt in local_labels:
            prefix = "short " if (op == "jmp" and hx.startswith("EB")) else ""
            return f"{op} {prefix}loc_{tgt:04X}", ""
        prefix = "short " if (op == "jmp" and hx.startswith("EB")) else ""
        return f"{op} {prefix}{fmt_hex_tasm(tgt)}", ""

    # Fix `int byte 0x21` -> `int 21h`
    if op == "int" and args_str.lower().startswith("byte "):
        v = parse_int_literal(args_str[5:])
        if v is not None:
            return f"int {fmt_hex_byte_tasm(v)}", ""

    # Fix `retf word 0x8` / `ret word 0x8`
    if op in ("ret", "retf") and args_str.lower().startswith("word "):
        v = parse_int_literal(args_str[5:])
        if v is not None:
            return f"{op} {fmt_hex_tasm(v)}", ""

    # Self-modifying CS: override notice
    if source == "cs" and "cs:" in args_str.lower():
        m_cs = re.search(r"\[cs:(0x[0-9a-f]+)\]", args_str, re.I)
        if m_cs:
            caddr = int(m_cs.group(1), 16)
            if caddr in code_map:
                comments.append(f"SMC -> {code_map[caddr]}")
            else:
                comments.append(f"SMC CS:{caddr:04X}h")

    # Normalize operands
    if args_str:
        ops = [o.strip() for o in args_str.split(",")]
        new_ops = []
        for idx, o in enumerate(ops):
            # Replace "byte [" / "word [" -> "byte ptr [" / "word ptr ["
            o = re.sub(r"\bbyte\s+\[", "byte ptr [", o, flags=re.I)
            o = re.sub(r"\bword\s+\[", "word ptr [", o, flags=re.I)
            o = re.sub(r"\bword\s+far\s+\[", "dword ptr [", o, flags=re.I)
            # Clean "word [ds:..." etc.
            o = re.sub(r"\b(byte|word|dword)\s+([cdes]s:)", r"\1 ptr \2", o, flags=re.I)

            # Substitute memory symbols for direct addresses [0xNNNN] / [ss:0xNNNN] / [ds:0xNNNN] / [cs:0xNNNN]
            m_mem = re.search(r"\[(ss:|ds:|cs:|es:)?(0x[0-9a-f]+)\]", o, re.I)
            if m_mem:
                seg_pfx = (m_mem.group(1) or "").lower()
                off = int(m_mem.group(2), 16)
                sym = None
                if seg_pfx == "ss:" and off in ss_map:
                    sym = ss_map[off]
                elif seg_pfx == "cs:" and off in code_map:
                    sym = code_map[off]
                elif seg_pfx in ("", "ds:") and off in ds_map:
                    sym = ds_map[off]
                if sym:
                    # Keep segment prefix if explicit ss:/cs:/es:
                    rep = f"{seg_pfx}{sym}" if seg_pfx in ("ss:", "cs:", "es:") else sym
                    o = o[:m_mem.start()] + f"[{rep}]" + o[m_mem.end():]
                else:
                    o = o[:m_mem.start()] + f"[{seg_pfx}{fmt_hex_tasm(off)}]" + o[m_mem.end():]
            else:
                # Normalize hex displacements inside [...] like [si+0x80] -> [si+80h], [si-0x1] -> [si-1]
                def repl_disp(md):
                    sign = md.group(1)
                    val = int(md.group(2), 16)
                    if val >= 0xFFFF0000:
                        val = (val & 0xFFFF)
                        if val >= 0x8000:
                            return f"-{fmt_hex_tasm(0x10000 - val)}"
                    return f"{sign}{fmt_hex_tasm(val)}"
                o = re.sub(r"([+-])(0x[0-9a-f]+)", repl_disp, o, flags=re.I)

            # Substitute SS: driver slots loaded into BP for `mov bp, 0x52xx / call far [bp+0]`
            if op == "mov" and idx == 1 and ops[0].lower() == "bp":
                val = parse_int_literal(o)
                if val is not None and source == "cs":
                    if val in gfx_map:
                        comments.append(f"slot {gfx_map[val]}")
                    elif val in snd_map:
                        comments.append(f"slot {snd_map[val]}")

            # Normalize trailing immediate literal (0xfffffffffffffff0 -> 0FFF0h)
            if o.lower().startswith("0x") and "[" not in o:
                val = int(o, 16)
                if val > 0xFFFF:
                    # 64-bit sign-extended negative from ndisasm (e.g. 0xfffffffffffffff0)
                    val &= 0xFFFF
                o = fmt_hex_tasm(val)
            elif re.fullmatch(r"byte\s+0x[0-9a-f]+", o, re.I):
                val = int(o.split()[1], 16)
                o = fmt_hex_byte_tasm(val)
            new_ops.append(o)
        args_str = ", ".join(new_ops)

    # Check if mov bp, slot has a matching call far [bp+0] later (already annotated)
    insn = f"{op} {args_str}".strip()
    return insn, "; ".join(comments)


def collect_local_targets(insns: list[tuple[int, str, str]], lo: int, hi: int) -> set[int]:
    targets: set[int] = set()
    for addr, hx, mnem in insns:
        if not (lo <= addr <= hi):
            continue
        parts = mnem.split(None, 1)
        if not parts:
            continue
        op = parts[0].lower()
        if op in BRANCH_MNEMS and len(parts) == 2 and parts[1].startswith("0x"):
            tgt = int(parts[1], 16)
            if lo <= tgt <= hi:
                targets.add(tgt)
    return targets


def cmd_extract(args: argparse.Namespace) -> int:
    symbols = load_symbols()
    lo = parse_hex(args.start)
    hi = parse_hex(args.end)
    source = args.source
    insns = load_disasm(source, symbols)
    code_map, ds_map, ss_map, gfx_map, snd_map = build_symbol_maps(symbols, source)
    tag = "CS" if source == "cs" else "VGA"
    local_labels = collect_local_targets(insns, lo, hi)

    out_lines: list[str] = []
    out_lines.append(f"; RANGE: 0x{lo:04X}-0x{hi:04X}")
    out_lines.append(f"; SOURCE: {source}")
    out_lines.append("")

    for addr, hx, mnem in insns:
        if not (lo <= addr <= hi):
            continue
        if addr in code_map:
            out_lines.append("")
            out_lines.append(f"{code_map[addr]}:")
        elif addr in local_labels:
            out_lines.append(f"loc_{addr:04X}:")
        tasm_insn, extra = ndisasm_to_tasm_operands(
            mnem, hx, addr, source, code_map, ds_map, ss_map, gfx_map, snd_map, local_labels
        )
        pad = " " * max(1, 40 - len(tasm_insn))
        comment = f"; {tag}:{addr:04X}  {hx}"
        if extra:
            comment += f"  | {extra}"
        out_lines.append(f"        {tasm_insn}{pad}{comment}")

    text = "\n".join(out_lines) + "\n"
    if args.out:
        Path(args.out).write_text(text, encoding="utf-8")
        print(f"Wrote {args.out} ({len(out_lines)} lines)")
    else:
        sys.stdout.write(text)
    return 0


def parse_asm_file(path: Path) -> tuple[list[tuple[int, int]], dict[str, int], list[tuple[int, int, str, str]]]:
    """
    Parse reconstructed .asm file.
    Returns:
      ranges: list of (lo, hi) from `; RANGE: 0xAAAA-0xBBBB`
      labels: dict mapping label_name -> address of next instruction
      insns:  list of (line_no, addr, tag, asm_text_without_comment)
    """
    ranges: list[tuple[int, int]] = []
    labels: dict[str, int] = {}
    pending_labels: list[str] = []
    insns: list[tuple[int, int, str, str]] = []

    raw_lines = path.read_text(encoding="utf-8").splitlines()
    for line_no, raw in enumerate(raw_lines, 1):
        # Extract RANGE directive
        mr = re.match(r"^\s*;\s*RANGE:\s*(0x[0-9A-Fa-f]+)\s*-\s*(0x[0-9A-Fa-f]+)", raw)
        if mr:
            ranges.append((parse_hex(mr.group(1)), parse_hex(mr.group(2))))
            continue

        # Split code and comment
        if ";" in raw:
            code, comment = raw.split(";", 1)
        else:
            code, comment = raw, ""
        code = code.strip()
        if not code:
            continue

        # Skip directives / proc / endp / include / segment / assume / ends / end
        low = code.lower()
        if any(low.startswith(d) for d in ("include ", "segment ", "assume ", "ends", "end ", ".8086", ".model", "ideal", "masm", "jumps", "locals", "endp")):
            continue
        if low in ("end", "code segment", "code ends"):
            continue
        # Handle `name PROC [near|far]`
        mp = re.match(r"^([A-Za-z_@][A-Za-z0-9_@]*)\s+[Pp][Rr][Oo][Cc]\b", code)
        if mp:
            pending_labels.append(mp.group(1))
            continue
        # Handle `name EQU val`
        me = re.match(r"^([A-Za-z_@][A-Za-z0-9_@]*)\s+[Ee][Qq][Uu]\b", code)
        if me:
            continue
        # Handle `label:` (possibly followed by instruction on the same line)
        ml = re.match(r"^([A-Za-z_@][A-Za-z0-9_@]*):\s*(.*)$", code)
        if ml:
            pending_labels.append(ml.group(1))
            code = ml.group(2).strip()
            if not code:
                continue

        # Match provenance tag `; CS:xxxx` or `; VGA:xxxx`
        mt = re.match(r"^\s*(CS|VGA):([0-9A-Fa-f]{4})\b", comment)
        if not mt:
            continue
        tag = mt.group(1)
        addr = int(mt.group(2), 16)
        for lbl in pending_labels:
            labels[lbl] = addr
        pending_labels.clear()
        insns.append((line_no, addr, tag, code))

    return ranges, labels, insns


def normalize_reg_expr(expr: str) -> str:
    """Normalize additive terms inside [...] so order/spacing matches."""
    e = expr.lower().replace(" ", "")
    # Canonicalize signed hex/dec constants inside brackets
    # Tokenize by + and - keeping sign
    tokens = re.findall(r"[+-]?[^+-]+", e)
    regs = []
    disp = 0
    for tok in tokens:
        if not tok:
            continue
        sign = -1 if tok.startswith("-") else 1
        body = tok.lstrip("+-")
        val = parse_int_literal(body)
        if val is not None:
            disp += sign * val
        else:
            regs.append(("-" if sign < 0 else "") + body)
    regs.sort()
    res = "+".join(regs)
    if disp != 0 or not res:
        # Wrap disp to signed 16-bit for comparison
        d16 = disp & 0xFFFF
        if d16 >= 0x8000:
            d16 -= 0x10000
        if res:
            res += f"+{d16}" if d16 > 0 else f"{d16}"
        else:
            res = str(disp & 0xFFFF)
    return res


def normalize_operand(op: str, sym_lookup: dict[str, int], is_branch: bool = False) -> tuple[str, list[str]]:
    """Return (canonical_operand_string, list_of_undefined_symbols)."""
    undef: list[str] = []
    o = op.strip().lower()

    # Handle size keywords
    size_pfx = ""
    for kw in ("byte ptr ", "word ptr ", "dword ptr ", "byte ", "word ", "dword ", "short ", "near ptr ", "far ptr ", "offset "):
        if o.startswith(kw):
            if "byte" in kw:
                size_pfx = "byte:"
            elif "word" in kw and "dword" not in kw:
                size_pfx = "word:"
            elif "dword" in kw:
                size_pfx = "dword:"
            elif "far" in kw:
                size_pfx = "far:"
            o = o[len(kw):].strip()

    # Strip trailing/nested redundant "ptr"
    o = re.sub(r"\bptr\b", "", o).strip()
    o = re.sub(r"\s+", " ", o)

    # Far immediate seg:off
    if ":" in o and "[" not in o:
        p1, p2 = o.split(":", 1)
        p1 = p1.replace("word", "").strip()
        p2 = p2.replace("word", "").strip()
        v1 = parse_int_literal(p1)
        v2 = parse_int_literal(p2)
        if v1 is not None and v2 is not None:
            return f"{size_pfx}{v1 & 0xFFFF}:{v2 & 0xFFFF}", undef

    # Memory operand [...]
    if "[" in o and "]" in o:
        pre, rest = o.split("[", 1)
        inside, post = rest.split("]", 1)
        # Support optional seg override outside or inside brackets
        seg_pfx = ""
        pre = pre.strip()
        if pre in ("cs:", "ds:", "es:", "ss:"):
            seg_pfx = pre
        if re.match(r"^(cs|ds|es|ss):", inside.strip()):
            seg_pfx = inside.strip()[:3]
            inside = inside.strip()[3:]

        # Replace symbolic identifiers inside brackets (skip hex/bin numeric literals like 0Eh, 24h, 101b)
        def repl_id(m):
            name = m.group(0)
            if name in TASM_KEYWORDS:
                return name
            if re.fullmatch(r"[0-9][0-9a-f]*h|[01]+b|0x[0-9a-f]+", name):
                return name
            if name in sym_lookup:
                return str(sym_lookup[name])
            undef.append(name)
            return name

        inside_sub = re.sub(r"\b[a-z_@][a-z0-9_@]*\b", repl_id, inside)
        norm_in = normalize_reg_expr(inside_sub)
        # Default segment rules: don't force ds: when implicit (unless compared separately)
        if seg_pfx == "ds:":
            # Keep ds: when base is bp (since bp defaults to ss:)
            if "bp" not in norm_in:
                seg_pfx = ""
        elif seg_pfx == "ss:" and "bp" in norm_in:
            seg_pfx = ""
        return f"{size_pfx}{seg_pfx}[{norm_in}]", undef

    # Numeric literal
    val = parse_int_literal(o)
    if val is not None:
        return f"{val & 0xFFFF}", undef

    # Register / keyword
    if o in TASM_KEYWORDS:
        return o, undef

    # Identifier (label or equate)
    if re.fullmatch(r"[a-z_@][a-z0-9_@]*", o):
        if o in sym_lookup:
            return f"{sym_lookup[o] & 0xFFFF}", undef
        undef.append(o)
        return o, undef

    return o, undef


def normalize_insn(text: str, sym_lookup: dict[str, int], gfx_by_name: dict[str, int], snd_by_name: dict[str, int]) -> tuple[str, list[str], list[str]]:
    """Return (canonical_insn, undef_syms, extra_warnings)."""
    t = text.strip()
    parts = t.split(None, 1)
    if not parts:
        return "", [], []
    op = parts[0].lower()
    args_str = parts[1].strip() if len(parts) > 1 else ""
    undef: list[str] = []
    warns: list[str] = []

    # Macro expansion for CALL_GFX / CALL_SND
    if op == "call_gfx":
        name = args_str.lower()
        if name in gfx_by_name:
            return f"call dword:ss:[{gfx_by_name[name]}]", [], []
        if name in sym_lookup:
            return f"call dword:ss:[{sym_lookup[name]}]", [], []
        return f"call dword:ss:[{name}]", [args_str], []
    if op == "call_snd":
        name = args_str.lower()
        if name in snd_by_name:
            return f"call dword:ss:[{snd_by_name[name]}]", [], []
        if name in sym_lookup:
            return f"call dword:ss:[{sym_lookup[name]}]", [], []
        return f"call dword:ss:[{name}]", [args_str], []

    if op == "db":
        val = parse_int_literal(args_str)
        if val is not None:
            return f"db {val & 0xFF}", [], []
        return f"db {args_str.lower()}", [], []
    if op == "dw":
        val = parse_int_literal(args_str)
        if val is not None:
            return f"dw {val & 0xFFFF}", [], []
        return f"dw {args_str.lower()}", [], []

    # ndisasm writes "rep movsb" etc. (already matches TASM)
    # ndisasm writes "call word far [ss:0x52aa]" -> call dword:ss:[21162]
    if op == "call" and args_str.lower().startswith("word far "):
        args_str = "dword ptr " + args_str[9:]
    # ndisasm writes "call word 0x30ec:word 0x0"
    if op == "call":
        mf = re.match(r"^word\s+(0x[0-9a-f]+):word\s+(0x[0-9a-f]+)$", args_str, re.I)
        if mf:
            return f"call far:{int(mf.group(1),16)}:{int(mf.group(2),16)}", [], []

    # ndisasm writes `jnz short` / `jng` vs `jle` / `jnl` vs `jge`
    mnem_alias = {
        "je": "jz", "jne": "jnz", "jc": "jb", "jnc": "jnb", "jnae": "jb", "jae": "jnb",
        "jnbe": "ja", "jna": "jbe", "jnge": "jl", "jge": "jnl", "jng": "jle", "jnle": "jg",
        "jpe": "jp", "jpo": "jnp", "sal": "shl", "loopz": "loope", "loopnz": "loopne",
        "repz": "repe", "repnz": "repne", "rep": "rep",
    }
    op = mnem_alias.get(op, op)

    if op in ("ret", "retf") and not args_str:
        return op, [], []
    if op in ("ret", "retf") and args_str:
        a_norm, u = normalize_operand(args_str, sym_lookup)
        undef.extend(u)
        return f"{op} {a_norm}", undef, []
    if op == "int":
        a_norm, u = normalize_operand(args_str, sym_lookup)
        undef.extend(u)
        return f"int {a_norm}", undef, []

    if not args_str:
        return op, [], []

    # Handle shift/rotate with implicit 1 vs explicit 1
    raw_ops = [o.strip() for o in args_str.split(",")]
    is_branch = op in BRANCH_MNEMS
    norm_ops = []
    for ro in raw_ops:
        no, u = normalize_operand(ro, sym_lookup, is_branch=is_branch)
        undef.extend(u)
        norm_ops.append(no)

    # Strip redundant size prefix on operands when comparing reg vs [mem] or [mem] vs reg
    # (keep size prefix when operand is an immediate, or for call/jmp/inc/dec/push/pop/not/neg/mul/div)
    has_imm = any(re.fullmatch(r"\d+", x) for x in norm_ops)
    if len(norm_ops) == 2 and not has_imm and op not in ("lds", "les", "lea"):
        norm_ops = [re.sub(r"^(byte|word|dword):", "", x) for x in norm_ops]
    if op == "lea":
        norm_ops = [re.sub(r"^(byte|word|dword):", "", x) for x in norm_ops]

    # Strip redundant size prefix on immediate in shifts (ndisasm writes "shl ax,byte 0x4")
    if op in ("shl", "shr", "sar", "rol", "ror", "rcl", "rcr") and len(norm_ops) == 2:
        norm_ops[1] = re.sub(r"^(byte|word):", "", norm_ops[1])

    # Strip redundant word: on call far [slot]
    if op == "call" and len(norm_ops) == 1 and norm_ops[0].startswith(("word:[", "dword:[")):
        # Treat word far and dword ptr equivalently for indirect far calls
        norm_ops[0] = norm_ops[0].replace("word:", "dword:")

    # Handle `mov word ptr [x], 0` vs `mov [x], word ptr 0`
    return f"{op} {', '.join(norm_ops)}", undef, warns


def verify_file(asm_path: Path, source: str, quiet: bool = False) -> tuple[bool, int, int, list[str]]:
    symbols = load_symbols()
    orig_insns = load_disasm(source, symbols)
    orig_by_addr = {a: (hx, mn) for a, hx, mn in orig_insns}
    code_map, ds_map, ss_map, gfx_map, snd_map = build_symbol_maps(symbols, source)
    inc_equs = parse_include_equates()

    ranges, labels, asm_insns = parse_asm_file(asm_path)
    errors: list[str] = []

    if not ranges:
        errors.append(f"{asm_path.name}: no `; RANGE: 0xAAAA-0xBBBB` header directive found")
        return False, 0, 0, errors

    # Build lowercase symbol lookup table
    sym_lookup: dict[str, int] = {}
    for k, v in inc_equs.items():
        sym_lookup[k.lower()] = v
    for m in (code_map, ds_map, ss_map, gfx_map, snd_map):
        for addr, name in m.items():
            sym_lookup[name.lower()] = addr
    for lbl, addr in labels.items():
        sym_lookup[lbl.lower()] = addr

    gfx_by_name = {v.lower(): k for k, v in gfx_map.items()}
    snd_by_name = {v.lower(): k for k, v in snd_map.items()}

    # Build expected ordered address list across declared ranges
    expected: list[int] = []
    for lo, hi in ranges:
        for a, _, _ in orig_insns:
            if lo <= a <= hi:
                expected.append(a)

    expected_set = set(expected)
    seen_addrs: dict[int, int] = {}
    mismatches = 0
    undef_count = 0

    for line_no, addr, tag, code in asm_insns:
        expected_tag = "CS" if source == "cs" else "VGA"
        if tag != expected_tag:
            errors.append(f"L{line_no}: expected tag {expected_tag}:{addr:04X}, got {tag}:{addr:04X}")
            continue
        if addr in seen_addrs:
            errors.append(f"L{line_no}: duplicate address {tag}:{addr:04X} (first at L{seen_addrs[addr]})")
            continue
        seen_addrs[addr] = line_no
        if addr not in orig_by_addr:
            errors.append(f"L{line_no}: {tag}:{addr:04X} does not exist in original disassembly")
            continue
        if addr not in expected_set:
            errors.append(f"L{line_no}: {tag}:{addr:04X} is outside declared RANGE")
            continue

        orig_hx, orig_mn = orig_by_addr[addr]
        # Note: for original disassembly, branch/mem literals are raw hex — no symbol map needed!
        orig_norm, _, _ = normalize_insn(orig_mn, {}, {}, {})
        asm_norm, undef, _ = normalize_insn(code, sym_lookup, gfx_by_name, snd_by_name)

        if undef:
            undef_count += len(undef)
            errors.append(f"L{line_no} ({tag}:{addr:04X}): undefined symbol(s) {undef} in `{code}`")
        if asm_norm != orig_norm:
            mismatches += 1
            errors.append(f"L{line_no} ({tag}:{addr:04X}): MISMATCH\n    asm : `{code}` -> `{asm_norm}`\n    orig: `{orig_mn}` -> `{orig_norm}`")

    missing = [a for a in expected if a not in seen_addrs]
    if missing:
        sample = ", ".join(f"0x{a:04X}" for a in missing[:10])
        more = f" (+{len(missing)-10} more)" if len(missing) > 10 else ""
        errors.append(f"Missing {len(missing)} instruction(s): {sample}{more}")

    ok = len(errors) == 0
    matched = len(expected) - len(missing) - mismatches
    if not quiet:
        status = "PASS" if ok else "FAIL"
        print(f"[{status}] {asm_path.name} ({source}): {matched}/{len(expected)} instructions matched, {mismatches} mismatches, {len(missing)} missing, {undef_count} undefined symbols")
        for e in errors[:25]:
            print("  " + e)
        if len(errors) > 25:
            print(f"  ... ({len(errors)-25} more errors)")
    return ok, matched, len(expected), errors


def cmd_verify(args: argparse.Namespace) -> int:
    path = Path(args.asm_file)
    ok, _, _, _ = verify_file(path, args.source, quiet=False)
    return 0 if ok else 1


def cmd_coverage(args: argparse.Namespace) -> int:
    symbols = load_symbols()
    cs_insns = load_disasm("cs", symbols)
    vga_insns = load_disasm("vga", symbols)

    total_cs = len(cs_insns)
    total_vga = sum(1 for a, _, _ in vga_insns if (0x00B6 <= a <= 0x0391) or (0x06E6 <= a <= 0x0787))
    done_cs = 0
    done_vga = 0

    print(f"{'Module':30s} {'Src':4s} {'Range(s)':22s} {'Status':10s} {'Matched/Total':15s} Description")
    print("-" * 120)
    for fname, src, ranges, desc in MODULES:
        pool = cs_insns if src == "cs" else vga_insns
        exp = sum(1 for a, _, _ in pool if any(lo <= a <= hi for lo, hi in ranges))
        rng_str = ",".join(f"{lo:04X}-{hi:04X}" for lo, hi in ranges)
        fpath = ASM_DIR / fname
        if fpath.exists():
            ok, matched, total, _ = verify_file(fpath, src, quiet=True)
            status = "VERIFIED" if ok else "ERROR"
            if src == "cs":
                done_cs += matched
            else:
                done_vga += matched
            cnt_str = f"{matched}/{total}"
        else:
            status = "pending"
            cnt_str = f"0/{exp}"
        print(f"{fname:30s} {src:4s} {rng_str:22s} {status:10s} {cnt_str:15s} {desc}")

    print("-" * 120)
    print(f"GAME.EXE CS coverage     : {done_cs}/{total_cs} instructions ({100.0*done_cs/total_cs:.1f}%)")
    print(f"VGA.EXE logic coverage   : {done_vga}/{total_vga} instructions ({100.0*done_vga/total_vga:.1f}%)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="GODS DOS assembly reconstruction & verification tool")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_ext = sub.add_parser("extract-range", help="Extract TASM scaffold for a hex address range")
    p_ext.add_argument("start")
    p_ext.add_argument("end")
    p_ext.add_argument("--source", choices=["cs", "vga"], default="cs")
    p_ext.add_argument("--out")
    p_ext.set_defaults(func=cmd_extract)

    p_ver = sub.add_parser("verify", help="Verify a reconstructed .asm file against original disassembly")
    p_ver.add_argument("asm_file")
    p_ver.add_argument("--source", choices=["cs", "vga"], default="cs")
    p_ver.set_defaults(func=cmd_verify)

    p_cov = sub.add_parser("coverage", help="Show per-module reconstruction coverage")
    p_cov.set_defaults(func=cmd_coverage)

    args = ap.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
