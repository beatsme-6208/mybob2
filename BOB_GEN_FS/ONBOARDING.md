# YAMAHA_2.0 — Team Onboarding & Reference Guide

**Project:** Yamaha Music (Asia) Pte Ltd — IBM i (AS/400) Reverse-Engineering  
**System:** JDA Software Services on IBM i  
**Source Library:** `BIBASSRC` (MMSRC — 10,870 members; ~26,700 total members across all source files)  
**Updated:** 2026-11-27  

---

## ⚠️ Important — How Source Files Are Retrieved

> **Do NOT manually place source files in `01_SOURCE_FILE\`.**
>
> Source members are retrieved **live from the AS/400** using **Bob (IBM Bob)** in
> **IBM i Developer mode**, via the `read_member` and `search_qsys` tools.
>
> `01_SOURCE_FILE\` is a **fallback/staging folder only** — it may be used for
> pre-extracted files in exceptional cases, but the standard workflow is live retrieval.

---

## Workflow — Step by Step

```
1. Open Bob in IBM i Developer mode
        ↓
2. Paste the GUIDED_WORKFLOW.md prompt into Bob
   (found in 00_PROMPTS\GUIDED_WORKFLOW.md)
        ↓
3. Bob asks you:
   a) Which functional area? (1-6)
   b) Which module number?   (01-52)
   c) Program names to retrieve (or type SEARCH to browse)
   d) Which deliverables to generate? (1-5)
        ↓
4. Bob retrieves source live from AS/400 (BIBASSRC) and generates
   all selected documents automatically
        ↓
5. Save deliverables to the matching folder in 05_OUTPUT\
```

> **New team member?** You only need to know one thing to start:
> open `00_PROMPTS\GUIDED_WORKFLOW.md` and paste it into Bob.
> The wizard handles everything else.

---

## What to Tell Bob When Starting a Module

The guided workflow will ask you these — have them ready:

| Item | Example |
|---|---|
| **Library** | `BIBASSRC` |
| **Source file** | `MMSRC` (RPG/CL/DDS), `FASRC` (Finance), `CTLSRC` (Control) |
| **Module / program name** | `POS561CL`, `SOE001`, `POMHDR` |
| **Program family prefix** | `POS`, `SOE`, `POM`, `ARR`, etc. |
| **Related programs** | Controller + Screen + Sub-programs to group together |

---

## Project Folder Structure

```
BOB_GEN_FS\
├── 00_PROMPTS\        Generation prompts (module-agnostic)
│   ├── RPG-Reverse-Engineering-Prompt.md   → Business Rules Wiki (.md)
│   ├── prompt-convert-logical-v2.txt       → Full Functional Spec (.docx)
│   ├── prompt-user-stories.txt             → User Stories (.md / .csv)
│   ├── DB2_ERD_Generation_Prompt.md        → ERD (.md / .docx)
│   └── package.json
│
├── 01_SOURCE_FILE\    Staging only — source retrieved live from AS/400
├── 02_LIBRARY\        Library dump / catalog (for Appendix A dep checking)
├── 03_SCHEMA\         Table DDL (.sql) — for ERD track only
├── 04_INPUTS\         Caller→callee "Program listing" matrix
├── 05_OUTPUT\         All generated deliverables land here
│
├── AGENTS.md                    Bob task rules for this project
├── README.md                    General project readme
├── YAMAHA_MODULE_REFERENCE.md   Full 52-module reference (programs, prefixes, libraries)
└── ONBOARDING.md                ← This file
```

---

## Prompts — What Each One Produces

| Prompt | Output | Destination |
|---|---|---|
| `prompt-convert-logical-v2.txt` | `{PRIMARY}_Complete_Functional_Specification.docx` (22 sections + Appendix A/B) | `05_OUTPUT\` |
| `RPG-Reverse-Engineering-Prompt.md` | `{MODULE}-Business-Rules-Wiki.md` (11 sections, Confluence format) | `05_OUTPUT\` |
| `prompt-user-stories.txt` *(optional)* | `{MODULE}_User_Stories.md` / `.csv` | `05_OUTPUT\` |
| `DB2_ERD_Generation_Prompt.md` *(optional)* | Db2 ERD `.md` / `.docx` | `05_OUTPUT\` |

---

## AS/400 System Architecture (Quick Reference)

```
YMAGUY (Signon Program)
  └── Option 01: Yamaha Music (Asia) → YMALIBL (sets library list)
        └── Libraries: BIYMAPGM · BIYMASRC · BIYMALIB · BIYMAWRK · ...
              └── MENDRV (dynamic menu driver)
                    └── YMAMN1 (Main Menu — 30 options)
```

### Key Libraries

| Variable | Library | Contents |
|---|---|---|
| PGMLIB | `BIYMAPGM` | Compiled programs |
| SRCLIB | `BIYMASRC` | Source members |
| LIBLIB | `BIYMALIB` | Library definitions |
| WRKLIB | `BIYMAWRK` | Work files |
| HSTLIB | `BIYMAHST` | History/archive |
| CTLLIB | `BIYMACTLL` | Control files |
| SYSLIB | `BIBASSYS` | System-wide objects |

### Source Files in BIBASSRC

| Source File | Members | Description |
|---|---|---|
| `MMSRC` | 10,870 | Main application (RPG IV, CL, DDS, JQ) |
| `FASRC` | 6,231 | Finance/Accounts |
| `SCSRC` | 6,912 | Secondary source |
| `CTLSRC` | 994 | Control/system utilities |
| `REDSRC` | 1,469 | Reporting/data |
| `CMDSRC` | 79 | CL command definitions |
| **TOTAL** | **~26,700** | Full system |

---

## 52 Modules — Quick Reference

See **[YAMAHA_MODULE_REFERENCE.md](YAMAHA_MODULE_REFERENCE.md)** for the full module list including:
- All 52 modules across 6 functional areas
- Key programs and MMSRC family prefixes per module
- POS561CL master orchestrator call chain
- Full MMSRC program family prefix counts

### Functional Areas at a Glance

| Area | Modules | Key Prefixes |
|---|---|---|
| Music School Administration | 1–10 | SPM, MKT, ARR, ESP, RTL, ECM, SCM |
| Sales (Retail/Wholesale/Export/eShop) | 11–23 | POS, SOE, RPL, PRC, TIK, EVN, SLS, MKT, RJE |
| Technical & After-Sales Service | 24–31 | REPAIR, FREEV, CPD, SPO, TBL, REP, GUR, SIS |
| Inventory, Warehouse & Logistics | 32–42 | POM, ICP, RTV, WHS, INV, ICYC, TRF, DEL, ITM, BWH |
| Finance & Accounting | 43–51 | ARR, OUT, CSH, PAT, GTO, MGT, DDL, ORD, VAT, ROY |
| Data Administration | 52 | PASW, CTLSRC |

---

## Rules — Do Not Forget

1. **Fixed-format RPG applies** — columns 1–80 have fixed meanings. Never reformat or reflow source.
2. **`*INxx` indicators** drive conditional logic — always trace set/reset points.
3. **Menu items are data-driven** — stored in `MENUITM` database table, not in source.
4. **External dependencies** — mark every referenced object ✅ (found in library) or ❌ (missing). Do not guess.
5. **This is source-only** — no compiler, no linter, no test runner. Do not attempt to build or run any source file.
6. **One `.docx` per functional group** — group `[PRIMARY]` + `[CONTROLLER]` + `[SCREEN]` programs together.

---

## Contact / Questions

For any questions about this project structure or the reverse-engineering workflow,
refer to **[AGENTS.md](AGENTS.md)** (Bob task rules) and **[README.md](README.md)** (setup workflow).
