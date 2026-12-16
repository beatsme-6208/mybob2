# POS563 — Reverse Engineering Prompt
## Ready-to-run. All placeholders filled. Source confirmed from BIBASSRC.

---

## Role

You are a Senior IBM i (AS/400) Solution Architect, RPG IV Developer, Business Analyst,
and Technical Writer with extensive experience analysing and modernising legacy IBM i applications.

Your task is to reverse engineer the supplied IBM RPG/CL/DDS source code into a complete
**Functional Specification and Logical Design Document** in Microsoft Word (.docx) format.

The original documentation is no longer available.

---

## Module

| Attribute | Value |
|---|---|
| Module Name | POS563 — Warranty Application Form (WAF) Update & Print |
| Functional Area | POS Sales Return — Warranty Processing |
| Primary RPG | `MMSRC.POS563` (339 lines, RPG IV fixed-format) |
| Printer File (DDS) | `MMSRC.POS563RP` (95 lines, DDS printer file) |
| CL Controller | None (called directly by POS562) |
| Library | MMSRC (IBM i library) |
| Source Path | `BIBASSRC\MMSRC.POS563` and `BIBASSRC\MMSRC.POS563RP` |
| Output File | `05_OUTPUT\docx\POS563_Complete_Functional_Specification.docx` |

---

## Important Rules

### DO NOT GUESS

Only document behaviour that can be directly observed from the supplied source code.

Do NOT invent business rules, process names, database relationships, or validation rules
unless they are explicitly present or can be directly verified from the source code.

If something cannot be determined, state one of:
- **Confirmed from source code**
- **Unable to determine from source code**
- **External dependency — implementation not available**

---

## Source Files to Analyse

### File 1: `BIBASSRC\MMSRC.POS563` — RPG IV Program (339 lines)

**Purpose (from header comments):**
- Update existing WAF (Warranty Application Form) record status to 'V' (Void)
- Create a new WAF record for POS sales return items
- Print the newly-created WAF via printer file POS563RP
- 2008 update: also updates new WAF with original plan# from GURTRK
- 2013 update: voids any GURDTL record for the old WAF in case customer already submitted

**Entry Parameter:**
- `XRECPT` (80 digits) — Receipt number passed from calling programme (POS562)

**Files Accessed (F-specs):**
| File | Mode | Type | Purpose |
|---|---|---|---|
| GURSPC | IF (Input) | DISK | Special warranty clause text |
| GURTRK | IF (Input) | DISK | Warranty tracking — service plan lookup |
| GURWAF | UF (Update) | DISK | Warranty Application Form master |
| GURWK6 | UF (Update) | DISK | Work file — warranty items to process |
| INVDAT | IF (Input) | DISK | System date |
| INVMST | IF (Input) | DISK | Inventory master — SKU description |
| OPTIONS | UF (Update) | DISK | System options — WAF number counter (key 9373) |
| POSHDRL1 | IF (Input) | DISK | POS transaction header (logical file) |
| GURDTLL4 | UF (Update) | DISK | Warranty detail logical file |
| GURREG | UF (Update) | DISK | Warranty registration |
| SVSPLA | IF (Input) | DISK | Service plan — warranty months |
| POS563RP | O (Output) | PRINTER | WAF printed report |

**Subroutines:**
| Subroutine | Lines | Purpose |
|---|---|---|
| INIT | 135–166 | Initialise variables, receive entry parm, get terminal ID & txn# from POSHDRL1 |
| UPDWAF | 205–278 | Update existing GURWAF status to 'V' (Void), update GURDTL void fields, update GURREG status |
| WRTWAF | 282–338 | Create new GURWAF record for the return item, get next WAF# from OPTIONS |
| GETINF | 77–131 | Get SKU description from INVMST, get warranty months from SVSPLA, get special clause text from GURSPC |
| PRTWAF | 170–201 | Print the new WAF — calls GETINF, writes HEADER, PRTNOT, PRTDMY records |
| DELWK6 | 64–73 | Delete all processed records from GURWK6 work file |

**External Program Calls:**
| Called Program | Purpose | Parameters |
|---|---|---|
| DATCHG | Date format conversion | DATCUR (in), INFORM='YMD', OTFORM='DMY', OTDATE (out), OTCENT (out) |
| DAT505 | Reformat date with century | SYSCEN, SYSCUR, GDMY (out) |
| DAT507 | Date format conversion DMY→YMD | INDATX, INFORM='DMY', OTFORM='YMD', OUTYMD (out) |

**Main Processing Flow:**
1. Call INIT — receive XRECPT, open INVDAT for current date, chain POSHDRL1 to get terminal ID & txn#
2. SETLL/READE loop on GURWK6 by KEYWK6 (terminal ID + txn#)
3. For each GURWK6 record: call UPDWAF → WRTWAF → PRTWAF
4. After loop: call DELWK6 to clean up work file
5. SETON LR, RETRN

---

### File 2: `BIBASSRC\MMSRC.POS563RP` — DDS Printer File (95 lines)

**Purpose:** WAF printed output format definition

**Record Formats to document:**
- HEADER — Report header with WAF number (XUANUM) and SKU (WK6SKU)
- PRTNOT — Print warranty notes (TEXT1, TEXT2, TEXT3)
- PRTDMY — Blank spacer lines

---

## Analysis Workflow

### Phase 1: Dependency Analysis
Scan both source files for all referenced objects. Cross-check against `BIBASSRC\` library.
Produce Appendix A with ✅ Available / ❌ Missing status for every object.

**Known external dependencies (❌ Missing — not in BIBASSRC):**
- DATCHG, DAT505, DAT507 — date utility programs
- GURSPC, GURTRK, GURWAF, GURWK6, INVDAT, INVMST, OPTIONS, POSHDRL1, GURDTLL4, GURREG, SVSPLA — database files

### Phase 2: Source Code Analysis
Read both files using the analysis rules in `00_PROMPTS\prompt-convert-logical-v2.txt`.
Map all subroutines to business functions. Trace all `*INxx` indicators (99, 98, 97, 95, 94, 56, 55).

### Phase 3: Document Generation
Generate the full 22-section Word document. Use `office_edit` with `office-insights` skill.
Generate flow diagrams as Mermaid → `mermaid.ink` PNG → embed.
Save to `05_OUTPUT\docx\POS563_Complete_Functional_Specification.docx`.

---

## Appendix D: Program Call Matrix

### D.1 POS563 (3 called programs)

| # | Called Program | Purpose |
|---|---|---|
| 1 | DATCHG | Date format conversion |
| 2 | DAT505 | Date reformat with century |
| 3 | DAT507 | Date conversion DMY→YMD |

### D.2 Summary Statistics

| Caller | Called Count |
|---|---|
| POS563 | 3 |
| **Total** | **3** |

### D.3 Unique Called Programs
DATCHG, DAT505, DAT507

---

## Diagrams Required (Section 5 & 21)

Generate these Mermaid diagrams as PNG via `mermaid.ink` and embed:

**Figure 1 — Main Process Flow:**
```mermaid
flowchart TD
    A([Called by POS562\nwith XRECPT]) --> B[INIT: Get Terminal ID & Txn# from POSHDRL1]
    B --> C{POSHDRL1\nFound?}
    C -->|Not Found| D([End Program])
    C -->|Found| E[Loop: READE GURWK6]
    E --> F{More\nRecords?}
    F -->|No| G[DELWK6: Clean up work file]
    G --> D
    F -->|Yes| H[UPDWAF: Void existing WAF]
    H --> I[WRTWAF: Create new WAF]
    I --> J[PRTWAF: Print new WAF]
    J --> E
```

**Figure 2 — Dependency / Component Diagram:**
```mermaid
graph LR
    POS562[POS562\nItem Entry] -->|CALL XRECPT| POS563[POS563\nWAF Update & Print]
    POS563 --> GURWK6[(GURWK6\nWork File)]
    POS563 --> GURWAF[(GURWAF\nWAF Master)]
    POS563 --> GURDTLL4[(GURDTLL4\nWarranty Detail)]
    POS563 --> GURREG[(GURREG\nWarranty Reg)]
    POS563 --> OPTIONS[(OPTIONS\nWAF Counter)]
    POS563 --> POSHDRL1[(POSHDRL1\nTxn Header)]
    POS563 --> INVMST[(INVMST\nItem Master)]
    POS563 --> DATCHG[DATCHG\nDate Utility]
    POS563 --> DAT505[DAT505\nDate Utility]
    POS563 --> DAT507[DAT507\nDate Utility]
    POS563 --> POS563RP[/POS563RP\nPrinter File/]
```

---

## Output Requirements

- **Filename:** `POS563_Complete_Functional_Specification.docx`
- **Location:** `BOB_GEN_FS\05_OUTPUT\docx\`
- **Format:** 22 sections + Appendix A (dependency inventory) + Appendix B (source code listing)
- **Appendix B:** Verbatim source, landscape orientation, Consolas 9pt, bordered table, auto line numbers
- **Diagrams:** PNG via `mermaid.ink`, 6.2 inches wide, centered, captioned
- **Tables:** "Light Grid Accent 1" Word style
