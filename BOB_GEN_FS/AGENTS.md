# AGENTS.md

This file provides guidance to agents when working with code in this repository.

**What this is:** A Bob-native project for reverse-engineering IBM i (AS/400) RPG/CL/DDS source code into functional specification `.docx` documents and wiki `.md` files. No compiler, no linter, no package manager. Do not attempt to compile or execute any source file.

**Session state lives in:** `prompts_to_remember.txt` - read it first every session. It is MORE authoritative than this file for current module status and completed work.

---

## Critical OfficeCLI Bugs (will silently break output)

**Bug 1 - Table in batch is always 1x1:** `add table` inside a `batch` ops array ignores `rows`/`cols`. Always creates 1 row x 1 column. Fix: add the table as a standalone `operation:add` call, then fill rows with a separate batch `set`.

```
# CORRECT
office_edit operation:add  query:"/body"  props:'{"type":"table","rows":4,"cols":3,"width":"100%"}'
# then fill with batch set: {"command":"set","path":"/body/tbl[N]/tr[1]","props":{"header":true,"c1":"...","c2":"..."}}

# WRONG - rows/cols ignored, always 1x1
{"command":"add","parent":"/body","type":"table","props":{"rows":4,"cols":3}}
```

**Bug 2 - `type` must be top-level in batch add:** Putting `"type"` inside `props` in a batch `add` causes a `missing_property` error. Always use `"type"` as a sibling of `"command"` and `"parent"`.

**Bug 3 - Images must be saved as `.jpg`:** `mermaid.ink` returns JPEG regardless of URL extension. Saving as `.png` causes `office_edit` to reject with "magic bytes indicate JPEG" error.

**Bug 4 - Table header cells styled per-cell, not per-row:** Setting `fill`/`bold`/`color` on `/body/tbl[N]/tr[1]` (the row) is unsupported and will error. Style each cell individually: `/body/tbl[N]/tr[1]/tc[M]` with `props:{"fill":"4472C4","bold":true,"color":"FFFFFF","size":"9pt"}`.

---

## Mermaid Diagram Rules (causes HTTP 404 if violated)

- **NEVER use `?` in node labels** - causes 404 from mermaid.ink. Write `"not zero"`, `"found"`, `"valid"` etc.
- **Never wrap labels with `( )`** - causes 404. Use `[text]` for rectangles and `{text}` for diamonds.
- **Keep base64-encoded URL under ~950 chars** - split large diagrams if needed.
- Render via PowerShell: `[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12` then `Invoke-WebRequest -Uri "https://mermaid.ink/img/$encoded" -OutFile "diagrams\fig1.jpg" -UseBasicParsing`

---

## Source Retrieval (live IBM i connection required)

- Source library: `BIBASSRC` on live AS/400 (IBM i Developer mode)
- SGM/KSC/SEN/SST/SPM programs: `BIBASSRC/SCSRC`
- Shared utilities (DATE10, DAT507, DEV500, SBMPGM, MENUCTL): `BIBASSRC/CTLSRC` - these appear as "Missing" if only SCSRC is searched, but ARE available in CTLSRC
- Use `read_member` (not `read_file`) for IBM i source members
- `01_SOURCE_FILE\` is a staging folder for pre-downloaded files; it is NOT the source of truth - always use live `read_member` unless a file is confirmed staged there
- `01_SOURCE_FILE\_SUBPROGRAMS\` holds 442 sub-program files (spanning the ~78 sub-programs inventoried in its README.md): 351 have real staged content, 91 are placeholder stubs (first line `* SOURCE PLACEHOLDER -- Read live from IBM i`). Use the staged file when it is real; use live `read_member` only for the 91 stubs. The JDA batch-print utilities `MBRGET` / `ADDMBR` / `ADDLFMBR` / `ZAPMBR` are FULL source (real), not stubs. (Note: a given module's own folder under `01_SOURCE_FILE\<MODULE>CL_...` is authoritative for that module -- e.g. SGM593's RPG/DSPF are real there but are placeholder stubs in `_SUBPROGRAMS`.)

---

## Dependency Availability Rule

Programs in `BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` are **available** even though they are not in SCSRC. Use this classification in Appendix A:

| Mark | Meaning |
|---|---|
| Available | Source confirmed in BIBASSRC/SCSRC |
| Available (CTLSRC) | Confirmed in BIBASSRC/CTLSRC |
| Available (MMSRC) | Confirmed in BIBASSRC/MMSRC |
| Not found | Searched all BIBASSRC source files - absent |

Programs confirmed always-available in CTLSRC: DATE10, DAT507, DEV500, SBMPGM, MENUCTL, GETQJ, MSGJOBQ  
Programs confirmed always-available in MMSRC: TBLF03, TBLF04, TBLFLD, GETGST  
Library UNKNOWN (mark "Not found" until confirmed): `MBRGET`, `ADDMBR`, `ZAPMBR` - used by all batch-print CLPs (SGM679CL, SGM653CL, SPM854CL, SST943CL, SST946CL, SGM599CL)

**Auth pattern variation:** Most CLPs use `SGM580` for auth. SGM672CL (and IU family: SGM674, SGM676, SGM677, SGM679) use `GETUSR` with `USRGRP=EDU, MINLVL=C`. Always read the CLP to confirm.  
**SGM664CL auth quirk:** passes `PRGNM='SWS556'` (not `'SGM664'`) to SGM580 - intentional, not a source error.

---

## Output Folder and File Naming

Every module's deliverables go into their own subfolder - not the flat `05_OUTPUT\docx\` path shown in BOB_WORKFLOW.md (that is outdated):

```
05_OUTPUT\01_Music_School_Administration\{NN}_{Module_Name}\{PRIMARY}\
  diagrams\fig1_process_flow.jpg
  diagrams\fig2_component_graph.jpg
  diagrams\fig3_call_hierarchy.jpg
  diagrams\fig4_erd.jpg
  {PRIMARY}_Complete_Functional_Specification.docx
  {PRIMARY}_Business_Rules_Wiki.docx
  {PRIMARY}-Business-Rules-Wiki.md        <- note hyphen separator in .md filename
  {PRIMARY}_User_Stories.docx
  {PRIMARY}_ERD.docx
```

Business Rules Wiki MUST be generated in BOTH `.md` AND `.docx` formats before a module is marked COMPLETE.

---

## Document Building Rules

- Load `office-insights` skill before any `office_edit` call
- Load `rpg-opm-understanding` skill (not just `rpg-primer-basics`) - all source is OPM RPG, not ILE
- ASCII characters only in document text - no Unicode arrows, em dashes, or box-drawing characters
- Always run `office_read mode:validate` after completing each document
- After embedding an image, resize and centre-align in a **separate** batch call (need the paraId from the add result first)
- Document standard is v2 Business View (`00_PROMPTS\BUSINESS_VIEW_PROMPT.md`): use menu name as title (not program ID), no RPG field names or indicator numbers in prose

---

## Fixed-Format RPG Parsing Rules

- Column 7 `*` = comment line. `**` or `BO***` in columns 1-5 is the sequence number area - NOT a comment marker.
- `*INxx` indicators drive all conditional logic - trace every set/reset point before documenting behaviour.
- Do NOT guess business logic. If untraceable from source, write: "Unable to determine from source code."
- Commented-out code (column 7 = `-`) must be noted in Modification History, not ignored.

---

## Workflow Reference

| File | Purpose |
|---|---|
| `prompts_to_remember.txt` | Session state - completed modules, next actions, bugs found (most authoritative) |
| `GENERATION_HANDOVER.md` | Batch source download status (Batches 1-5 COMPLETE, 39 staged), known gaps, next steps |
| `00_PROMPTS\GUIDED_WORKFLOW.md` | Master 3-phase workflow |
| `00_PROMPTS\YAMAHA_MODULE_REFERENCE.md` | Full module list - pick next module from here (note: in 00_PROMPTS\, not workspace root) |
| `00_PROMPTS\BUSINESS_VIEW_PROMPT.md` | v2 document standard (Business View) |
| `BOB_WORKFLOW.md` | Tool replacement map and diagram rendering commands (output paths are outdated - see above) |
| `01_SOURCE_FILE\_SUBPROGRAMS\README.md` | Master inventory of all 78 sub-programs with SAVED/placeholder status |
