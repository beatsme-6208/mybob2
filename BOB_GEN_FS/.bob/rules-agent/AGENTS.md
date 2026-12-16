# AGENTS.md

This file provides guidance to agents when working with code in this repository.

## Hard Rules for Code Generation in This Project

**No compilation.** This project has no build system. Never run CRTBNDRPG, CRTRPGPGM, or any compile command.

**Tables must NOT be in batch ops.** The OfficeCLI `add table` inside a `batch` array always creates a 1x1 table regardless of `rows`/`cols` values. Pattern that WORKS:
1. `operation:add` standalone with `rows` and `cols`
2. Separate `operation:batch` with `set` per row using `c1`, `c2`, `c3` props

**Table header cells must be styled per-cell, not per-row.** Setting `fill`/`bold`/`color` on `/body/tbl[N]/tr[1]` (the row element) is unsupported and will error. Style each header cell individually:
```
{"command":"set","path":"/body/tbl[N]/tr[1]/tc[1]","props":{"fill":"4472C4","bold":true,"color":"FFFFFF","size":"9pt"}}
```

**Mermaid node labels must never contain `?`.** Use `[found]`, `[not zero]`, `[valid]` etc. Question marks cause HTTP 404 from mermaid.ink. Round-paren nodes `(text)` also cause 404 — use `[text]` only.

**Diagrams save as `.jpg` not `.png`.** mermaid.ink returns JPEG bytes. Using `.png` extension breaks `office_edit image embed`.

**Images need two separate batch calls.** `add image` returns a `paraId`. Resize (`width`/`height` on the run) and centre-align (on the paragraph) must be in a subsequent batch using that `paraId`.

**`type` is top-level in batch add, never in `props`.** `{"command":"add","parent":"/body","type":"paragraph","props":{...}}` — putting `"type"` inside `props` causes `missing_property` error.

**Use `read_member` for IBM i source** — not `read_file`. Members are in BIBASSRC library on the live AS/400. `01_SOURCE_FILE\` is staging-only — use live retrieval unless a file is confirmed already staged there.

**`01_SOURCE_FILE\_SUBPROGRAMS\` placeholder rule.** This shared folder contains 78 sub-program files. Only 4 have real source content (SGM504, SGM505, SGM549, SGM612). All other files are 3-line stubs — call `read_member` live before documenting any sub-program not in that confirmed-saved list.

**Skills to load per session:**
- `office-insights` — required before ANY `office_edit` call
- `rpg-opm-understanding` — all source is OPM RPG (not ILE); fixed-format column layout rules apply

**Dependency classification for Appendix A:**
- Programs in BIBASSRC/CTLSRC (DATE10, DAT507, DEV500, SBMPGM, MENUCTL, GETQJ, MSGJOBQ) are AVAILABLE, not Missing
- Programs in BIBASSRC/MMSRC (TBLF03, TBLF04, TBLFLD, GETGST) are AVAILABLE, not Missing
- Only mark "Not found" after searching all three source files (SCSRC, CTLSRC, MMSRC)
- `MBRGET`, `ADDMBR`, `ZAPMBR` — library UNKNOWN (not confirmed in SCSRC/CTLSRC/MMSRC); used by all batch-print CLPs (SGM679CL, SGM653CL, SPM854CL, SST943CL, SST946CL, SGM599CL); mark "Not found" until confirmed

**Auth pattern is NOT always SGM580.** SGM672CL and the entire IU family (SGM674, SGM676, SGM677, SGM679) use `GETUSR` with `USRGRP=EDU, MINLVL=C`. Always read the CLP to confirm which auth program is called.

**SGM664CL auth quirk:** SGM664CL passes `PRGNM='SWS556'` (not `'SGM664'`) to SGM580 — this is intentional, not a source error.

**Document standard is v2 Business View** (`00_PROMPTS\BUSINESS_VIEW_PROMPT.md`):
- Use the menu option name as the document title (not the green-screen program ID)
- No RPG field names, indicator numbers, opcode names, or line numbers in prose
- Note green-screen title in UI sections as: `(green-screen title: '...')`
