# SESSION_CONTEXT.md — Resume Point for Bob

> **Last updated:** 2026-11-30 (Module 02 complete)
> **Purpose:** Show this file to Bob at the start of a new session so it can resume
> exactly where we left off — without needing to re-read all source code.

---

## HOW TO USE THIS FILE

When you start a new session, paste this into Bob:

> "Read SESSION_CONTEXT.md in BOB_GEN_FS and resume from where we left off."

Bob will read this file, understand the current state, and continue without asking
you to repeat anything.

---

## PROJECT OVERVIEW

- **Project:** Yamaha Music (Asia) AS/400 Reverse Engineering
- **Goal:** Generate functional specification `.docx` and business rules wiki `.md`
  for all 52 modules across 6 functional areas
- **Prompts location:** `BOB_GEN_FS\00_PROMPTS\`
- **Output location:** `BOB_GEN_FS\05_OUTPUT\`
- **Source files location:** `BIBASSRC\` (outside BOB_GEN_FS — read-only, never modified)
- **Module reference:** `YAMAHA_MODULE_REFERENCE.md` (outside BOB_GEN_FS — read-only)
- **Workflow guide:** `BOB_GEN_FS\00_PROMPTS\GUIDED_WORKFLOW.md`

---

## COMPLETED MODULES

### Area 1 — Music School Administration

| Module | Status | Deliverables |
|---|---|---|
| 01 — Student Administration | COMPLETE | SPM514_Complete_Functional_Specification.docx + Student_Administration-Business-Rules-Wiki.md |
| 02 — Course/Class Administration | COMPLETE | SPM572_Complete_Functional_Specification.docx + SPM572-Business-Rules-Wiki.md |

**Output path (Module 01):**
`BOB_GEN_FS\05_OUTPUT\01_Music_School\01_Student_Administration\`

**Files generated (Module 01):**
- `SPM514_Complete_Functional_Specification.docx` — 22 sections + Appendix A/B, 26 tables, 3 embedded diagrams, all blue headers applied
- `Student_Administration-Business-Rules-Wiki.md` — 11-section wiki, 12 business rules (BR-001 to BR-012), 6 validation rules
- `diagrams\spm514_swimlane.jpg` (72KB)
- `diagrams\spm514_routing.jpg` (58KB)
- `diagrams\spm514_component.jpg` (48KB)

**Output path (Module 02):**
`BOB_GEN_FS\05_OUTPUT\01_Music_School\02_Course_Administration\`

**Files generated (Module 02):**
- `SPM572_Complete_Functional_Specification.docx` — 22 sections + Appendix A/B/C/D, 39 tables, 3 embedded diagrams, validated clean
- `SPM572-Business-Rules-Wiki.md` — 7-section wiki, 24 business rules (BR-001 to BR-024), 34 validation rules (VR-001 to VR-034)
- `diagrams\spm572_swimlane.jpg` (125KB)
- `diagrams\spm572_routing.jpg` (53KB)
- `diagrams\spm572_component.jpg` (64KB)

**Module 02 source files analysed (27 files, ~7,200 lines total):**
SPM572(721), SPM572FM(213), SPM518(305), SPM518FM(67), SPM035(295), SPM035FM(67),
SPM036(483), SPM042(443), SPM522(30), SPM522JQ(34), SPM573(82), SPM574(56),
SPM577CL(26), SPM615(1052), SPM615FM(130), SPM622(953), SPM641(260), SPM641FM(60),
SPM653(590), SPM653FM(54), SPM991(~1280), SST501(462), SST508(22),
DAT507(158), DAT508(37), DEV500(69), GETGST(37)

**Source files analysed (from BIBASSRC):**

| File | Lines | Analysis Status |
|---|---|---|
| SCSRC.SPM514 | 1,543 | Fully read |
| SCSRC.SPM518 | 304 | Fully read |
| SCSRC.SPM518FM | 66 | Fully read |
| SCSRC.SPM989 | 1,280 | Partially read (lines 1-350 only) |
| MMSRC.MKTCIR | 63 | Fully read |
| MMSRC.MKTMBR | 14 | Fully read |
| MMSRC.GETGST | 37 | Retrieved, not read |
| CTLSRC.DAT508 | 37 | Retrieved, not read |
| CTLSRC.DAT507 | 158 | Retrieved, not read |
| SCSRC.SPM991 | 3,711 | Retrieved, not read |
| SCSRC.SPM570CL | 11 | Retrieved, not read |
| CTLSRC.DEV500 | 69 | Retrieved, not read |
| SCSRC.SST501 | 462 | Retrieved, not read |
| SCSRC.SST508 | 22 | Retrieved, not read |

---

## PENDING MODULES

All remaining modules across all 6 areas are pending.
Use `GUIDED_WORKFLOW.md` to process them one at a time.

### Area 1 — Music School Administration
```
02 — Course/Class Administration          [x] COMPLETE
03 — School Inquiry, Reporting & Analysis [ ] Pending
04 — Teacher Administration               [ ] Pending
05 — Resource Administration              [ ] Pending
06 — Exam Administration                  [ ] Pending
07 — Franchisee Administration            [ ] Pending
08 — Kiosk and Lite Kiosk                 [ ] Pending
09 — Payment And Refund Administration    [ ] Pending
10 — Learning Management System (LMS)    [ ] Pending
```

### Area 2 — Sales
```
11 — POS and Cashiering                   [ ] Pending  (reference .docx already exists in 02_Sales\11_POS_Cashiering\)
12 — Sales Order Entry                    [ ] Pending
13 — Export / Document Switch             [ ] Pending
14 — Price / Cost Change                  [ ] Pending
15 — Price Tag                            [ ] Pending
16 — Ad Event                             [ ] Pending
17 — Discount Control                     [ ] Pending
18 — Sales Commission                     [ ] Pending
19 — Membership                           [ ] Pending
20 — Trade-In                             [ ] Pending
21 — Sales Inquiry, Performance Reporting [ ] Pending
22 — Yamaha e-Shop Magento/JDA            [ ] Pending
23 — Magento - E-Service                  [ ] Pending
```

### Area 3 — Technical & After-Sales Service
```
24 to 31                                  [ ] All Pending
```

### Area 4 — Inventory, Warehouse & Logistics
```
32 to 42                                  [ ] All Pending
```

### Area 5 — Finance & Accounting
```
43 to 51                                  [ ] All Pending
```

### Area 6 — Data Administration
```
52 — Menu & Access Control Management    [ ] Pending
```

---

## KNOWN ISSUES / NOTES

1. **SPM989 partially read** — Only lines 1-350 of 1,280 were analysed in Module 01.
   The full course payment back-end (22 subroutines, WIDTYP routing) is not fully documented.
   If a deeper analysis of Module 01 is needed, re-read SPM989 lines 350-1280.

2. **Source files not in BOB_GEN_FS\01_SOURCE_FILE\** — Source files are in `BIBASSRC\`
   (outside BOB_GEN_FS). The `01_SOURCE_FILE\` subfolder was not populated.
   This is fine — Bob reads from BIBASSRC directly. No action needed unless you want
   the project fully self-contained.

3. **Module 11 (POS Cashiering) has existing reference docs** — There are already
   generated `.docx` files in `BOB_GEN_FS\05_OUTPUT\02_Sales\11_POS_Cashiering\`.
   These were created in an earlier session using the same pipeline.
   They can be used as formatting reference or regenerated if needed.

4. **table header blue styling** — Applied by setting props on individual cells
   (`/body/tbl[N]/tr[1]/tc[M]`), NOT on the row (`/body/tbl[N]/tr[1]`).
   Row-level `fill/bold/color` props are unsupported and will error.

5. **Mermaid diagram rendering** — Use PowerShell `Invoke-WebRequest` with
   `mermaid.ink/img/<base64>`. Save as `.jpg` (API returns JPEG regardless of extension).
   Verify file size > 1000 bytes. If diagram source is too long, simplify it.

---

## HOW TO START THE NEXT MODULE

Tell Bob:
> "Read SESSION_CONTEXT.md, then start Module 03 — School Inquiry, Reporting & Analysis
>  using GUIDED_WORKFLOW.md. Generate Option 1 (Functional Spec) and Option 2 (Business Rules Wiki)."

Bob will:
1. Read `YAMAHA_MODULE_REFERENCE.md` to find the program names for Module 03
2. Use `glob` to find source files in `BIBASSRC\`
3. Read and analyse the source
4. Generate the `.docx` and `.md` output into `BOB_GEN_FS\05_OUTPUT\01_Music_School\03_School_Inquiry\`

---

## GENERATION RULES (SUMMARY)

- Always load `office-insights` skill before any `office_edit` call
- Mermaid diagrams: PowerShell `Invoke-WebRequest` -> `mermaid.ink/img/<base64>` -> `.jpg`
- Image sizing: swimlane=16x20cm, flowchart=14x20cm, component=16x12cm, all centred
- Blue table headers: set on each `tc[N]` individually with `fill:4472C4, bold:true, color:FFFFFF, size:9pt`
- DO NOT GUESS: every statement must trace to source code
- Output naming: `{PRIMARY}_Complete_Functional_Specification.docx`
- Validate document after all edits: `office_read mode:validate`
