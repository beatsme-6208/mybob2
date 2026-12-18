# CHECKPOINT -- S No 1-6 Combined Document Set

**Project:** Yamaha Music (Asia) AS/400 Reverse Engineering -- Music School Administration
**Created:** 2026-12-17 (user pausing to travel; resume-safe checkpoint)
**Status:** PAUSED at analysis phase -- ANALYSIS COMPLETE AND SECURED. All 4 source analyses are
done and VERIFIED on disk under `_analysis\` (3,609 lines total; see Section 4). No deliverable
documents written yet; nothing half-created on disk. On resume, read the 4 `_analysis\` files and
go straight to assembly (Section 6) -- no re-analysis needed.

> This file is a work-in-progress checkpoint, NOT a permanent project doc. Delete it when the
> combined set is finished. To resume, read this file top-to-bottom and follow Section 7.

---

## 1. Task

Produce ONE COMBINED set of 4 Markdown documents covering S No 1-6 of the manifest
(`Menu and Programs - 14122026 SCH - Fritz.csv`), reverse-engineered from **staged source only**.

Deliverables (all `.md`, all ASCII):
1. `…-Business-Rules-Wiki.md`  (Business View v2 -- plain English, no RPG field names)
2. `…-User-Stories.md`         (Business View v2)
3. `…-ERD.md`                  (business-term entity names; mermaid block)
4. `…-Complete_Functional_Specification.md`  (technical; 22-section + Appendices; User Stories and
   Business Rules EMBEDDED in the most appropriate sections) -- written LAST.

"Combine all Called Programs into one set of document only" = these 4 files together cover all 6
programs as a single cohesive set (not one file per program).

---

## 2. Locked Decisions (already confirmed with user -- do not re-ask)

- **Manifest:** `BOB_GEN_FS\Menu and Programs - 14122026 SCH - Fritz.csv`.
  (The original prompt named `16122026 … .csv`, which does NOT exist -- the 16122026 file is an
  XLSX menu hierarchy with no `S No` column. User confirmed the 14122026 `Fritz.csv`.)
- **S No 1-6 programs (Called Program column):**
  - SGM534CL -- Opening Hour Code Maintenance
  - SGM535CL -- Opening Hour Information
  - KSC502CL -- Upload KIOSK Schedule
  - SGM570CL -- Discount Master Maintenance
  - SGM571CL -- Discount Details Maintenance
  - SGM607CL -- School Operation Hours Maintenance
- **Content source:** staged SOURCE ONLY (`BOB_GEN_FS\01_SOURCE_FILE_LOCAL\`). Do NOT copy from the
  existing per-module docs for content.
- **Format/structure reference:** the existing SGM534 set (see Section 9). BR Wiki + User Stories
  follow Business View v2 (`BOB_GEN_FS\00_PROMPTS\BUSINESS_VIEW_PROMPT.md`).
- **ERD:** entity names must be BUSINESS terms (e.g., "Opening Hours Header"), not physical table
  names (e.g., not "SGMOPH").
- **Diagrams:** inline mermaid blocks as placeholders. Do NOT render .jpg and re-embed (prompt:
  "No need for generation of diagram images … if there is a mermaid block version of it").
- **Order:** BR Wiki -> User Stories -> ERD -> Functional Spec (last, with US + BR embedded).
- **Output location (proposed, user OK'd continuing):**
  `BOB_GEN_FS\05_OUTPUT\01_Music_School_Administration\01-06_Combined_S1_to_S6\`
- **Environment note:** OpenCode, NOT IBM Bob. No live AS/400 (`read_member`) and no OfficeCLI
  (`.docx` not producible). Deliver the 4 `.md` files + mermaid diagrams only. Report that
  **no AS400 files were downloaded** (no live connection; all from staged local source).

---

## 3. Staged Source Inventory (all under `BOB_GEN_FS\01_SOURCE_FILE_LOCAL\`)

| Program | Folder | Files present |
|---|---|---|
| SGM534 | `05_Opening_Hours_Administration\` | SGM534.rpg, SGM534CL.clp, SGM534FM.dspf |
| SGM535 | `05_Opening_Hours_Administration\` | SGM535.rpg, SGM535CL.clp, SGM535FM.dspf |
| KSC502 | `KSC_Kiosk_Course_Schedule\` | KSC502.rpg, KSC502CL.clp, KSCKLD.pf, KSCKLDL2.lf, KSCKSD.pf, KSCKSH.pf, SPM576.rpg, SPM744.rpg |
| SGM570 | `07_Student_Discount_Master\` | SGM570.rpg, SGM570CL.clp, SGM570FM.dspf |
| SGM571 | `07_Student_Discount_Master\` | SGM571.rpg, SGM571CL.clp, SGM571FM.dspf |
| SGM607 | `08_School_Operation_Hours\` | SGM607.rpg, SGM607CL.clp, SGM607FM.dspf |

Shared references / utilities:
- `05_Opening_Hours_Administration\`: SGMOPH.pf, SGMOPD.pf, SGMOPN.pf, SCHUSR.pf, SGM536.rpg, SGM536RP.prtf, SGM547.rpg, SGM547FM.dspf, SGM548.rpg, SGM548FM.dspf
- `_SUBPROGRAMS\`: DATE10.rpg, DAT505-DAT508.rpg, DEV500.rpg, SGM580.rpg, SGM572.rpg, SGM573.rpg, SGM601/604/605.rpg, etc. (some 155-byte stubs -- treat stubs as placeholders)

**Known staging gaps (report in final output; derive entities/fields from RPG F-spec + DDS where a PF is absent):**
- KSC502: no DSPF (it is a non-interactive batch/upload program -- confirmed by analysis).
- SGM570 / SGM571: discount physical files (SGMDSH, SGMDSD, SGMDSHL1/RSGMDSH, EDUUSR, HRDUSR) not staged as .pf.
- SGM607: own PFs not staged (SGMOPH/SGMOPN taken from the 05_ folder); SGMCLH, TBLSTR, MENUCTL, MENUPRF referenced but not all staged.
- SBMPGM, SGM613CL (print), GETGST, DATE06, DATCHG, DAT512, DATGET: not staged or placeholder -- mark "Not staged / unable to verify".

---

## 4. Source-Analysis Sub-agent Status (at checkpoint)

ALL FOUR SECURED AND VERIFIED ON DISK (each confirmed to start with its "## PROGRAM:" header and
to contain all 18 sections through "### 18. ERD Entities and Relationships"):

| # | Programs | File (under `_analysis\`) | Lines | Verified |
|---|---|---|---|---|
| A | SGM534 + SGM535 | `SGM534_535.md` | 971 | SGM534 lines 1-471, SGM535 472-971, both through section 18 |
| B | KSC502 | `KSC502.md` | 652 | header + all 18 sections, no placeholders |
| C | SGM570 + SGM571 | `SGM570_571.md` | 1474 | SGM570 lines 1-760, SGM571 761-1474, both through section 18 |
| D | SGM607 | `SGM607.md` | 512 | header + all 18 sections |

Total: 3,609 lines of source-grounded analysis on disk. The C temp file
`C:\Users\d1202931\AppData\Local\Temp\opencode\SGM570_571_remaining.md` (1180 lines) is SUPERSEDED
by `SGM570_571.md` -- ignore/delete it on resume.

All four sub-agents read **local staged source only**, no-guess, verbatim error messages, ASCII.

---

## 5. Key Findings Already Surfaced (do NOT lose on resume)

**SGM607 (D):**
- No SGM580/GETUSR auth in SGM607CL (unlike most modules) -- flag as security gap, do not assume auth.
- Create-then-rollback: new SGMOPN record WRITTEN immediately; DELETED if user backs out before Accept.
- End date optional (0 = open-ended); must be >= start date.
- SGMOPN key = STRNUM + STREDT. Opening/closing codes FK to SGMOPH / SGMCLH.
- Gaps: SGM613CL (print) is a placeholder stub; SBMPGM not staged. WOPUIT (updated-by name) always blank (no SCHUSR lookup).

**KSC502 (B):**
- NON-interactive batch upload: wipes + rebuilds KSCKSH (header) and KSCKSD (detail) each run; caller/consumer not staged.
- NO error handling at all; NO auth in CL.
- Source-quality issues (report as Technical Observations): staged KSC502.rpg has NO D-spec section; IF/ENDIF imbalance (280324 change); SPM576 billing-month logic commented out -> potential infinite loop in the deactivation (UPDCLD) branch when SCLLST = 0 or < class start YM.
- Run date = NEXTDATE file (CL overrides INVDAT with NEXTDATE) via DAT508.
- Fee = tuition + 3 add-ons from SGMCUF effective on schedule date (store row then all-store row) x fee-term months; GST via OPTIONS 7503/9396; deposit via SPM744 charge table.

**SGM570 (C, partial before truncation):**
- SGM570CL: SGM580 auth MINLVL=1, PRGNM='SGM570'; gates SGM570.
- User-group model via EDUUSR / HRDUSR (indicators 66/67/68 = EDU / HRD / both); discount records carry SDSUSR group ('E'/'H'); Cmd04/Cmd07 block access if user's group != record's group (ERR,13).
- Subroutines GETNO (next code) and INITS2. Files: SGMDSH (header), SGMDSD (detail), SGMDSHL1/RSGMDSH (search), SCHUSR, EDUUSR, HRDUSR, MENUCTL. Calls SGM572 (search), SGM571 (detail), SGM574CL (print), TBLF03/TBLF04 (code tables), DEV500 (lock).
- (Sections 4-18 and all of SGM571 were in the truncated output -- regenerate.)

---

## 6. Assembly Plan (on resume, after all extracts available)

Work folder: `BOB_GEN_FS\05_OUTPUT\01_Music_School_Administration\01-06_Combined_S1_to_S6\`
Analysis extracts: subfolder `_analysis\` (one .md per program/pair).

Write in this order (Functional Spec LAST):
1. **Business Rules Wiki** (`S1-S6_Combined-Business-Rules-Wiki.md`) -- one 12-section Business View
   doc covering all 6 programs. Business names only; verbatim error messages; per-program Business
   Rules (re-number BR-### per program, keep program labelled); combined "How to Access",
   Known Gaps, Modernisation.
2. **User Stories** (`S1-S6_Combined-User-Stories.md`) -- epics + stories in Business View v2;
   plain English; "How to Access This Module" with menu/option table; Known Gaps; Modernisation.
3. **ERD** (`S1-S6_Combined-ERD.md`) -- ONE unified entity-relationship picture across all 6
   programs using BUSINESS entity names; mermaid `erDiagram` block (labels in double quotes, no `?`,
   no `( )`); entity field tables; note shared entities (e.g., School User / Menu User Profile,
   Opening Hours Header, Fee Term) reused across programs.
4. **Complete Functional Specification** (`S1-S6_Combined_Complete_Functional_Specification.md`) --
   22-section technical doc + Appendices A-D covering all 6 programs (per-program subsections in
   Sections 2, 3, 5, 11, 13, 15-19). **Embed** the User Stories and Business Rules into the most
   appropriate sections (e.g., Business Rules in Section 8; User Stories in a dedicated section or
   within the relevant functional areas). Diagrams as inline mermaid blocks (process flow,
   component graph, call hierarchy, ERD) as placeholders.

Final report to user (must include):
- **AS400 files downloaded: NONE** (no live connection; all from staged local source).
- **Staging gaps** (Section 3 list) -- which referenced files were not staged.
- **Durations:** per document + total (note wall-clock if available; otherwise relative effort).
- **Files created** with full paths.
- Diagram note: mermaid blocks included; .jpg not rendered (per prompt).

---

## 7. Resume Instructions

1. Confirm the 6 programs + manifest (Section 2). Confirm output folder still acceptable (or ask).
2. Ensure all 4 analysis extracts are available in `_analysis\`:
   - If this session's history is intact: B (KSC502) and D (SGM607) are already here.
   - Check `C:\Users\d1202931\AppData\Local\Temp\opencode\SGM570_571_remaining.md` for C's recovered content.
   - For any missing/incomplete one, re-run the matching sub-agent from Section 8 and save its
     output to `_analysis\{name}.md` (instruct it to WRITE TO FILE, not paste to chat -- avoids
     truncation).
3. Read all extracts. Cross-check any "Unable to determine from source code." items if source allows.
4. Write the 4 documents in Section 6 order (Functional Spec last, with US + BR embedded).
5. Produce the final report (Section 6, last bullet group).
6. Update `GENERATION_HANDOVER.md` with a short "Session: S No 1-6 combined set COMPLETE" entry
   (only if user wants the permanent handover updated).

---

## 8. Sub-agent Prompts (reproducible)

All four are "general" sub-agents. Common rules block (include verbatim in each):

```
You are reverse-engineering IBM i (AS/400) OPM RPG source for the Yamaha Music (Asia) JDA system.
Work STRICTLY from the raw source files below; do NOT use any existing docs.
RULES:
- OPM RPG fixed-format (RPG/400), NOT ILE. Column 7 '*' = comment; columns 1-5 '**'/'BO***' =
  sequence area (NOT comment). Trace every *INxx indicator (set/reset + what it gates).
- Do NOT guess. If not determinable, write exactly: "Unable to determine from source code."
- Quote error messages VERBATIM (incl. typos/grammar).
- ASCII only (no Unicode arrows/em-dashes/box chars). Use "--" as separator.
- For each file list fields: Business Field Name | Physical Field | Type | Key | Notes
  (derive business names, e.g. SOPCOD = Opening Hour Code).
- Catalog every called program; mark "staged" or "not staged - unable to verify".
- Report line count of each file read.
- WRITE the full result to the file path given; reply only with a one-line confirmation + line count.
```

Output template (each program): sections 1-18 =
1 Source Files Analyzed | 2 Program Overview (CL/RPG/DDS Attribute-Value tables) | 3 Functional
Specification (per function) | 4 Process Flow | 5 Decision Logic | 6 State Transitions | 7
Business Rules (BR-###) | 8 Validation Rules (V-###) | 9 Business Objects | 10 Database Analysis
(per file) | 11 User Interface Analysis (or "No interactive display file.") | 12 Reports | 13
External Interfaces | 14 Error Handling (verbatim) | 15 Security | 16 Program Call Hierarchy |
17 Technical Observations | 18 ERD Entities and Relationships.

- **A (SGM534 + SGM535)** -- read in `05_Opening_Hours_Administration\`: SGM534.rpg/.clp/.dspf,
  SGM535.rpg/.clp/.dspf, SGMOPH.pf, SGMOPD.pf, SGMOPN.pf, SCHUSR.pf; secondary SGM536, SGM547,
  SGM548; _SUBPROGRAMS: SGM580, DATE10, DAT507, DEV500. Output -> `_analysis\SGM534_535.md`.
- **B (KSC502)** -- read in `KSC_Kiosk_Course_Schedule\`: KSC502.rpg/.clp, KSCKLD.pf, KSCKLDL2.lf,
  KSCKSD.pf, KSCKSH.pf, SPM576.rpg, SPM744.rpg; _SUBPROGRAMS: SGM580, DATE10, DAT505-508.
  Note: no DSPF; determine trigger (batch/CL) and state entry/output medium.
  Output -> `_analysis\KSC502.md`.
- **C (SGM570 + SGM571)** -- read in `07_Student_Discount_Master\`: SGM570.rpg/.clp/.dspf,
  SGM571.rpg/.clp/.dspf; _SUBPROGRAMS: SGM572, SGM573, SGM580, DATE10, DAT507, DEV500.
  Note: no PF staged -- derive files/fields from RPG F-spec + DDS; note inferred types.
  Output -> `_analysis\SGM570_571.md`.
- **D (SGM607)** -- read in `08_School_Operation_Hours\`: SGM607.rpg/.clp/.dspf; plus
  `05_Opening_Hours_Administration\SGMOPN.pf` and `SGMOPH.pf`; _SUBPROGRAMS: SGM580, DATE10,
  DAT507, DEV500; 05_ folder SGM534/535/547 as needed. Output -> `_analysis\SGM607.md`.

(Base folder for all paths:
`C:\Users\d1202931\OneDrive - NCS PTE LTD\Work\004-Projects\0042-Yamaha\Fritz_repo\mybob2\BOB_GEN_FS\01_SOURCE_FILE_LOCAL`)

---

## 9. Format Reference -- SGM534 set (match this layout)

Source of the format (do not copy content from these; use for STRUCTURE only):
`BOB_GEN_FS\05_OUTPUT\01_Music_School_Administration\05_Opening_Hours_Administration\SGM534\`

**Functional Specification -- 22 sections + appendices:**
1 Executive Summary (incl. 1.1 Source Files Analyzed, 1.2 Scope) | 2 Program Overview (per
component) | 3 Functional Specification (per function) | 4 Logical Application Structure | 5
Process Flow (narrative + diagram) | 6 Decision Logic | 7 State Transitions | 8 Business Rules |
9 Validation Rules | 10 Business Objects | 11 Database Analysis (per file + ERD diagram) | 12
Data Flow | 13 User Interface Analysis (per screen) | 14 Reports | 15 External Interfaces | 16
Error Handling | 17 Security | 18 Program Call Hierarchy | 19 Component Dependency Diagram | 20
Logical Architecture | 21 Diagram Index | 22 Technical Observations | Appendix A Dependency
Inventory | Appendix B Source Code Listing | Appendix C Prompt Version History | Appendix D
Program Call Matrix.

**Business Rules Wiki -- 12 sections:**
1 System Overview | 2 How to Access | 3 User Stories (summary) | 4 Business Rules (H2 per rule,
plain English + Pass/Fail impact) | 5 Process Flow (numbered, no mermaid in business view) | 6
Validation Rules (table) | 7 Data Entities (business names) | 8 External Interfaces | 9 Security
and Authorization | 10 Error Messages (verbatim + when shown) | 11 Known Gaps and Business Risks |
12 Considerations for Modernisation.

**User Stories (Business View v2):** cover page/metadata, Story Map, "How to Access This Module"
(menu/option/called program table), 4-6 Epics, each story = As a/I want/so that + Priority +
Acceptance Criteria (Given/Then) + Business Rules Covered + Notes + User Interface (menu name +
green-screen title remark); Known Gaps table; Modernisation list.

**Business View v2 language rules** (apply to BR Wiki + User Stories): no RPG field names, no
`*INxx`, no opcodes, no line numbers, no program internals; business names; error messages quoted
verbatim but trigger in business terms; screen names use menu name + `(green-screen title: '...')`.
