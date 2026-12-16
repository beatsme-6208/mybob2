# GENERATION_HANDOVER.md
## Yamaha AS/400 Reverse Engineering Project -- Handover Document
### Last Updated: December 2026 (Session 22)

---

## 1. How to Resume This Project

Open this workspace in IBM Bob (IBM i Developer mode), then say:

> **"Read GENERATION_HANDOVER.md and continue."**

Also load skills before working:
- `rpg-primer-basics` then `rpg-opm-understanding` (all source is OPM RPG)
- `office-insights` (required before any office_edit call)

---

## 2. Project Overview

Reverse-engineering the Yamaha Music (Asia) JDA AS/400 system source code into complete
functional specification documents for the Music School Administration area. All source lives
on a live IBM i connection (BIBASSRC library).

**Goal:** Generate the following deliverables for each CSV module:
1. Complete Functional Specification (`.md` Markdown, with diagram placeholders)
2. Business Rules Wiki (`.md` Markdown -- Business View v2)
3. User Stories (`.md` Markdown -- Business View v2)
4. ERD (`.md` Markdown)
5. 4 diagram `.jpg` files in `diagrams\` subfolder

**Document standard:** v2 Business View (defined in `00_PROMPTS\BUSINESS_VIEW_PROMPT.md`)
- Use menu name as title (not program ID)
- No RPG field names, indicator references (`*INxx`), opcodes, or source line numbers
  in business-view documents (Wiki and User Stories)
- DDS screen references ARE permitted: `(green-screen title: '...', DDS record format: SCRN1)`
- ASCII characters only (no Unicode arrows, em dashes, box-drawing)

---

## 3. Source Configuration

| Setting | Value |
|---|---|
| IBM i Source Library | BIBASSRC |
| SGM/KSC/SEN/SST/SPM programs | BIBASSRC/SCSRC |
| Shared utilities (DATE10, SBMPGM etc.) | BIBASSRC/CTLSRC |
| JDA/MMS programs (ECM, TBL, DEL etc.) | BIBASSRC/MMSRC |
| GL/Finance programs (ARR etc.) | BIBASSRC/FASRC |
| Local staging folder | `01_SOURCE_FILE\` |
| Shared sub-programs | `01_SOURCE_FILE\_SUBPROGRAMS\` |
| Output folder pattern | `05_OUTPUT\01_Music_School_Administration\{NN}_{Module}\{PRIMARY}\` |

---

## 4. Critical Tool Bugs (DO NOT FORGET)

### Bug A -- OfficeCLI table in batch is always 1x1

`add table` inside a `batch` ops array IGNORES `rows` and `cols`. Always creates 1x1.

**CORRECT pattern (two separate calls):**
```
# Step 1 -- standalone add:
office_edit operation:add query:"/body" props:'{"type":"table","rows":4,"cols":3,"width":"100%"}'

# Step 2 -- batch set to fill rows:
office_edit operation:batch ops:'[
  {"command":"set","path":"/body/tbl[N]/tr[1]","props":{"header":true,"c1":"H1","c2":"H2"}},
  {"command":"set","path":"/body/tbl[N]/tr[2]","props":{"c1":"...","c2":"..."}}
]'
```

**WRONG (always 1x1 regardless of values):**
```
{"command":"add","parent":"/body","type":"table","props":{"rows":4,"cols":3}}
```

### Bug B -- `type` must be top-level in batch add

```
CORRECT: {"command":"add","parent":"/body","type":"paragraph","props":{"text":"..."}}
WRONG:   {"command":"add","parent":"/body","props":{"type":"paragraph","text":"..."}}
```

### Bug C -- Mermaid diagram labels

- NEVER use `?` in node labels (causes HTTP 404 from mermaid.ink)
- NEVER wrap labels with `( )` (causes 404) -- use `[text]` for rectangles, `{text}` for diamonds
- Keep base64-encoded URL under ~950 chars
- Render via PowerShell with TLS 1.2 fix:
  ```powershell
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  Invoke-WebRequest -Uri "https://mermaid.ink/img/$encoded" -OutFile "diagrams\fig1.jpg" -UseBasicParsing
  ```
- Save as `.jpg` (mermaid.ink returns JPEG regardless of URL extension)
- mermaid.ink occasionally returns HTTP 503 -- retry after 5-15 seconds

### Bug D -- Images must be saved as `.jpg`

`mermaid.ink` returns JPEG. Saving as `.png` causes `office_edit` to reject with
"magic bytes indicate JPEG" error. Always use `.jpg` extension.

---

## 5. Completed Modules

| # | Module Name | Primary CLP | Output Folder | Deliverable Status |
|---|---|---|---|---|
| 02 | Course/Class Administration | SPM577CL | `02_Course_Class_Administration\` | Spec + 3 diagrams only (no Wiki/Stories/ERD) |
| 03 | Course Base Administration | SGM537CL | `03_Course_Base_Administration\` | ALL -- v1 + v2 Business View .md + .docx |
| 04 | School Fee Term Table | SGM560CL | `04_School_Fee_Term_Table\` | ALL .docx + .md |
| 05 | Opening Hours Administration (header) | SGM534CL | `05_Opening_Hours_Administration\SGM534\` | ALL .md + 4 diagrams (no .docx yet) |
| 05b | Opening Hours Administration (detail) | SGM535CL | `05_Opening_Hours_Administration\SGM535\` | ALL .docx + ALL .md (Spec + Wiki + Stories + ERD) -- FULLY COMPLETE (Session 23) |
| 06 | Closing Hours Information | SGM544CL | `06_Closing_Hours_Administration\SGM544\` | ALL .docx + .md wiki |
| 07 | Student Discount Master | SGM570CL | `07_Discount_Master_Maintenance\SGM570\` | ALL .docx + .md wiki |
| 07b | Student Discount Details | SGM571CL | `07_Discount_Master_Maintenance\SGM571\` | ALL .docx + .md wiki |
| 08 | Kiosk Course Schedule Upload | KSC502CL | `08_Kiosk_Course_Schedule\` | ALL .docx + .md wiki |
| 08b | School Operation Hour Maintenance | SGM607CL | `08_School_Operation_Hours\SGM607\` | ALL .docx + .md wiki |
| 09 | Age Group Table | SGM581CL | `09_Age_Group_Table\SGM581\` | ALL .docx + .md wiki |
| 10 | Reason Table Maintenance | SGM503CL | `10_Reason_Table\SGM503\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 25) |
| 11 | Special Refund Authorisation | SPM008CL | `11_Special_Refund_Authorisation\SPM008\` | ALL .md + 4 diagrams -- FULLY COMPLETE (Session 24) |
| 12 | On Demand Course Unit Enquiry | SGM578CL | `12_On_Demand_Course_Unit_Enquiry\SGM578\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 25) |
| 11 (CSV) | Student Movement Table | SST611CL | `11_Student_Movement_Table\SST611\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 12 (CSV) | School OPTIONS Maintenance | SGM618CL | `12_School_Options_Maintenance\SGM618\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 13 (CSV) | Teacher Payroll/Royalty Dates | SGM599CL | `13_Teacher_Payroll_Dates\SGM599\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 15 (CSV) | Cash Refund Enquiry | SPM172 | `15_Cash_Refund_Enquiry\SPM172\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 18 (CSV) | Course Master Maintenance | SGM506CL | `18_Course_Master_Maintenance\SGM506\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 19 (CSV) | Course Unit Conversion Master | SGM586CL | `19_Course_Unit_Conversion\SGM586\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |
| 20 (CSV) | Course Unit Subject Details | SGM589CL | `20_Course_Unit_Subject\SGM589\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 26) |

**Total: 21 modules documented. 20 fully complete with all .md deliverables + diagrams.**
**Note: S No 14 (SPM008CL), 16 (SGM537CL), 17 (SGM560CL) were already COMPLETE before this session.**

---

## 6. Session 22 Work Completed (December 2026)

### SGM534 -- Opening Hours Header Maintenance

All 4 diagrams rendered that were previously missing:

| File | Size | Content |
|---|---|---|
| `diagrams\fig1_process_flow.jpg` | 156 KB | Full SCRN1/SCRN2 process flow with all command key routes |
| `diagrams\fig2_component_graph.jpg` | 77 KB | Component dependency grouped by type (CLP/RPG/DSPF/DB/Util) |
| `diagrams\fig3_call_hierarchy.jpg` | 28 KB | SGM534CL -> SGM580/SGM534 -> all callee programs |
| `diagrams\fig4_erd.jpg` | 66 KB | ERD: SGMOPH/SGMOPD/SGMOPN/SCHUSR/MENUCTL relationships |

### BUSINESS_VIEW_PROMPT.md Compliance Fixes

Both SGM534 and SGM537 business-view documents were audited and corrected.

**SGM534-Business-Rules-Wiki.md** -- changes made:
- H1 title: removed "SGM534 --" prefix; now "Opening Hours Header Maintenance" (menu name)
- All 18 BR `**Source:**` lines replaced with `**Business Impact:** Pass/Fail` format
- All RPG field names removed: `WOPCOD`, `WOPDSC`, `SOPCOD`, `SOHCDT`, `SOHUDT`, `SOHUID` etc.
- All indicator references removed: `*IN51`, `*IN55`, `*IN88`, `*IN89`, `*IN96`, `*IN99`
- All opcodes removed: `CHAIN`, `READE`, `SETLL`, `READP`, `DELET`, `UPDATR`, `WRITER`, `MOVEL`
- Section 5 Process Flow: replaced opcode pseudo-code with 5-step plain-English numbered list
- Section 6 Validation: rewritten with Screen column; removed field variable names from triggers
- Section 7 Data Entities: removed "Physical Field" column; replaced with Description/Rule columns
- Sections 9, 10, 11, 12: removed remaining RPG names from security/error/gaps/modernisation text
- DDS screen references RETAINED throughout (SCRN1, SCRN2, green-screen titles)

**SGM534-User-Stories.md** -- changes made:
- US-007 body: "SGMOPH records" replaced with "opening hour schedule codes and their descriptions"
- Document was otherwise already compliant

**SGM537-Business-Rules-Wiki-v2.md** -- changes made:
- H1 title: removed "SGM537 --" prefix; now "Course Base Maintenance" (menu name)
- BR-009: "table name: SGBSTS" replaced with "shared status code reference table"
- V-007 Validation table: "SGBSTS reference table" replaced with business language
- Section 7 Data Entities: "SGBSTS reference table" replaced

**SGM537-User-Stories-v2.md** -- changes made:
- H1 title: removed "SGM537 --" prefix; now "Course Base Maintenance"
- US-001 User Interface: added missing green-screen title remark

---

## 6b. Session 23 Work Completed (December 2026)

### SGM535 -- Opening Hours Detail Maintenance

All 4 MD documents generated from staged source files. This closes the last known gap from Session 22.

| File | Lines | Content |
|---|---|---|
| `SGM535_Complete_Functional_Specification.md` | ~650 | 22-section functional spec + 4 appendices; all source facts traced to live source |
| `SGM535-Business-Rules-Wiki.md` | ~355 | 12-section Business View v2 wiki; 16 BRs; no RPG field names, no indicators, no opcodes |
| `SGM535-User-Stories.md` | ~380 | Business View v2; 11 user stories across 4 epics; Given/When/Then format |
| `SGM535-ERD.md` | ~295 | ERD with Mermaid source; 2 confirmed + 2 inferred relationships; 7 database design findings |

Diagram placeholders in all 4 MD files reference the existing rendered JPGs in `diagrams\`.

---

## 6c. Session 24 Work Completed (December 2026)

### SPM008 -- Special Refund Authorisation

All 4 MD documents and 3 diagrams generated from pre-staged source files. Source facts were carried forward from GENERATION_HANDOVER.md Section 8 (no live re-reads required).

| File | Size | Content |
|---|---|---|
| `SPM008_Complete_Functional_Specification.md` | 30.8 KB | 22-section functional spec + appendices; CLP + RPG + DDS + SPM033 all covered |
| `SPM008-Business-Rules-Wiki.md` | 19.2 KB | 12-section Business View v2 wiki; 10 BRs; no RPG field names, no indicators, no opcodes |
| `SPM008-User-Stories.md` | 15.8 KB | Business View v2; 8 user stories across 4 epics; Given/When/Then format |
| `SPM008-ERD.md` | 11.4 KB | ERD with Mermaid source; 2 confirmed + 5 inferred relationships; 7 database design findings |
| `diagrams\fig2_component_graph.jpg` | 116.5 KB | CLP/RPG/DSPF/DB/Util component graph |
| `diagrams\fig3_call_hierarchy.jpg` | 36.3 KB | SPM008CL -> SGM580/SPM008 -> SPM033 -> SPM034 call tree |
| `diagrams\fig4_erd.jpg` | 96.8 KB | ERD: SSTMSX/SPMRPH/SPMRPHL1/TBLSTR/SGMCLS/SPMRFA/OPTIONS |

fig1_process_flow.jpg already existed from a prior session (114.6 KB).

**Key gaps documented:** SPM034 source not found (AP authorisation processing unknown); SPMRFA source not in BIBASSRC/SCSRC.

---

## 7. Known Gaps in Completed Modules

| Module | Gap | Action Needed | Priority |
|---|---|---|---|
| SGM534 (05) | No `.docx` versions of the 4 MD files | Generate using office-insights skill | Low |
| SGM535 (05b) | Previously missing .md wiki -- NOW RESOLVED (Session 23) | All 4 MD docs generated | CLOSED |
| SPM577 (02) | No User Stories, Business Rules Wiki, or ERD | Optional -- low priority | Low |
| SGM537 (03) | `SGM537-Business-Rules-Wiki.md` (v1 original) not updated -- only v2 fixed | Leave as-is; v2 is the canonical version | None |
| All older modules (04-10) | Business Rules Wiki .md not audited for BUSINESS_VIEW_PROMPT.md compliance | Audit if time permits | Low |

---

## 8. Next Module: SGM638 Course Unit Extension Search (HIGHEST PRIORITY)

**Status:** SGM578 FULLY COMPLETE (Session 25). SGM503 FULLY COMPLETE (Session 25 -- ERD.md added).
Next: SGM638 Course Unit Extension Search (Priority 1 from Section 9).

**Output folder:** `05_OUTPUT\01_Music_School_Administration\{NN}_Course_Unit_Extension_Search\SGM638\`

**What is needed (all 4 MD documents + 4 diagrams):**
1. `SGM638_Complete_Functional_Specification.md`
2. `SGM638-Business-Rules-Wiki.md`
3. `SGM638-User-Stories.md`
4. `SGM638-ERD.md`
5. `diagrams\fig1_process_flow.jpg`
6. `diagrams\fig2_component_graph.jpg`
7. `diagrams\fig3_call_hierarchy.jpg`
8. `diagrams\fig4_erd.jpg`

**Staged source files:** Source is pre-staged. Read from `01_SOURCE_FILE\` or live BIBASSRC/SCSRC if needed.

**Note:** SGM638 is a search subfile module (~218 lines).

---

## 9. Priority Order for Next Sessions

| Priority | Module | Primary | Source Lines | Staged | Notes |
|---|---|---|---|---|---|
| **1** | **SGM638 Course Unit Extension Search** | SGM638CL | ~218L | YES | Search subfile -- START HERE |
| 2 | SPM854 Course Income Extract | SPM854CL | ~279L | YES | Staged in SPM854_Course_Income_Extract\ |
| 3 | SST943 Course Unit No Active Student | SST943CL | ~331L | YES | MBRGET/ADDMBR/ZAPMBR pattern |
| 4 | SST946 Active/Inactive Student By Course Unit | SST946CL | ~449L | YES | MBRGET/ADDMBR/ZAPMBR pattern |
| 5 | SGM681 Suspended Course Unit Enquiry | SGM681CL | -- | YES | Search + detail 2-screen module |
| 6 | SGM682 Course Fee By School | SGM682CL | ~646L | YES | Subfile search |
| 7 | SGM690 School Course Unit Selection | SGM690CL | ~507L | YES | Parameter selection screen |

**Known gap (fill any time):**
- `SGM535-Business-Rules-Wiki.md` -- Module 05b .md wiki is missing; DOCX exists

---

## 10. Source Library -- Dependency Availability Rule

Programs in `BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` are **available** even though not in SCSRC.

| Mark | Meaning |
|---|---|
| Available | Source confirmed in BIBASSRC/SCSRC |
| Available (CTLSRC) | Confirmed in BIBASSRC/CTLSRC |
| Available (MMSRC) | Confirmed in BIBASSRC/MMSRC |
| Not found | Searched all BIBASSRC source files -- absent |

**Always-available in CTLSRC:** DATE10, DAT507, DAT506, DAT508, DAT505, DATCHG,
DAT512, DATE02, DATE05, DATE06, DATGET, SBMPGM, DEV500, MENU16, MSGJOBQ, GETQJ, GETALP,
IDATE, CHG001, GETDAT

**Always-available in MMSRC:** TBLF03, TBLF04, TBLFLD, GETGST

**Auth pattern variation:** Most CLPs use `SGM580` for auth. SGM672CL (and IU family) use
`GETUSR` with `USRGRP=EDU, MINLVL=C` -- a different pattern. Do not assume SGM580 is universal.

**Programs confirmed NOT in BIBASSRC (mark "Not found"):**
`MBRGET`, `ADDMBR`, `ZAPMBR` -- used by batch-print CLPs; mark as "Not found in BIBASSRC" unless confirmed.
`SPM034`, `SPMRFA` -- used by SPM008 family; not found in BIBASSRC/SCSRC.

---

## 11. Document Standard Rules (Business View v2)

Applies to Business Rules Wiki (`.md`) and User Stories (`.md`) documents only.
Functional Spec and ERD are technical documents -- RPG names ARE permitted there.

**PERMITTED in business-view docs:**
- DDS screen names: `(green-screen title: '...', DDS record format: SCRN1)`
- File/database names in a table labelled "Database Files Used" or "External Interfaces"
- Program names in "Programs Called" tables
- Error messages quoted verbatim from source (with note if grammar error)
- Screen row numbers as location references in UI sections

**FORBIDDEN in business-view docs (anywhere outside the above permitted contexts):**
- RPG field names: `WOPCOD`, `SOPCOD`, `SOHCDT`, `SSNAME` etc.
- Indicator references: `*IN51`, `*IN88`, `*IN99` etc.
- Opcodes: `CHAIN`, `READE`, `SETLL`, `READP`, `DELET`, `UPDATR`, `WRITER`, `MOVEL`, `EXCPT`
- Source line numbers: "lines 218-220", "03125 modification block"
- Internal variable names: `CANCOD`, `WOPCOD`, `AUTSTD`, `INNBR`
- Table/file names as RPG internal references in prose: "chains SSTMSX", "reads SPMRPHL1"

**Business Rules format (use this for every BR):**
```
### BR-NNN: Title in plain English

**Rule:** One sentence plain-English description.

**Detail:** (optional) Explanation of how/why, in business terms.

**Business Impact:**
- Pass: What happens when the rule is satisfied.
- Fail: What error is shown and what the user must do.

**Related Stories:** US-NNN
```

---

## 12. Output Folder Structure (Complete)

```
05_OUTPUT\
  01_Music_School_Administration\
    03_Course_Base_Administration\        <- SGM537 (ALL; v2 MD files audited + fixed)
      diagrams\
        fig1_process_flow.jpg
        fig2_component_graph.jpg
        fig3_call_hierarchy.jpg
        (+ ERD variants)
      SGM537_Complete_Functional_Specification.md
      SGM537_Complete_Functional_Specification.docx
      SGM537-Business-Rules-Wiki-v2.md    <- AUDITED & FIXED (Session 22)
      SGM537-User-Stories-v2.md           <- AUDITED & FIXED (Session 22)
      SGM537_Business_Rules_Wiki_v2.docx
      SGM537_User_Stories_v2.docx
      SGM537_ERD_v2.docx
      (+ v1 legacy files)
    04_School_Fee_Term_Table\             <- SGM560 (ALL .docx + .md)
    05_Opening_Hours_Administration\
      SGM534\                             <- ALL .md + 4 diagrams (AUDITED Session 22)
        diagrams\
          fig1_process_flow.jpg  (156KB)  <- RENDERED Session 22
          fig2_component_graph.jpg (77KB) <- RENDERED Session 22
          fig3_call_hierarchy.jpg (28KB)  <- RENDERED Session 22
          fig4_erd.jpg (66KB)             <- RENDERED Session 22
        SGM534_Complete_Functional_Specification.md
        SGM534-Business-Rules-Wiki.md     <- AUDITED & FIXED (Session 22)
        SGM534-User-Stories.md            <- AUDITED & FIXED (Session 22)
        SGM534-ERD.md
      SGM535\                             <- ALL .docx (no .md wiki -- known gap)
    06_Closing_Hours_Administration\
      SGM544\                             <- ALL .docx + .md wiki
    07_Discount_Master_Maintenance\
      SGM570\                             <- ALL .docx + .md wiki
      SGM571\                             <- ALL .docx + .md wiki
    08_Kiosk_Course_Schedule\             <- KSC502 (ALL .docx + .md wiki)
    08_School_Operation_Hours\
      SGM607\                             <- ALL .docx + .md wiki
    09_Age_Group_Table\
      SGM581\                             <- ALL .docx + .md wiki
    10_Reason_Table\
      SGM503\                             <- FULLY COMPLETE (Session 25) -- 4 MD + 4 diagrams
    11_Special_Refund_Authorisation\
      SPM008\                             <- FULLY COMPLETE (Session 24) -- 4 MD + 4 diagrams
    12_On_Demand_Course_Unit_Enquiry\
      SGM578\                             <- FULLY COMPLETE (Session 25) -- 4 MD + 4 diagrams
```

---

## 13. Fixed-Format RPG Parsing Rules (OPM RPG)

All source in BIBASSRC is **OPM RPG (RPG III / RPG/400)** -- not ILE RPG.

- Column 7 `*` = comment line. `**` or `BO***` in columns 1-5 is the sequence number area -- NOT a comment marker.
- Sequence numbers like `03052`, `12012`, `18023`, `25046`, `19080` in columns 1-5 are **modification stamps** (YYMMDD).
- Lines prefixed with `-C` or `| C` show block structure visually -- the `|` and `-` are NOT part of RPG syntax.
- `*INxx` indicators drive all conditional logic -- trace every set/reset point before documenting behaviour.
- Do NOT guess business logic. If untraceable from source, write: "Unable to determine from source code."
- Commented-out code (column 7 = `*` or `-`) must be noted in Modification History, not ignored.

---

## 14. Reference Files

| File | Purpose |
|---|---|
| `prompts_to_remember.txt` | Full session history, source file lists, modification history (older sessions) |
| `AGENTS.md` | Project rules, source library locations, output folder structure (authoritative) |
| `YAMAHA_MODULE_REFERENCE.md` | Full list of all CSV modules |
| `00_PROMPTS\GUIDED_WORKFLOW.md` | Master 3-phase workflow |
| `00_PROMPTS\BUSINESS_VIEW_PROMPT.md` | v2 Business View standard (Wiki + User Stories) |
| `00_PROMPTS\prompt-convert-logical-v2.txt` | Functional Spec 22-section template |
| `00_PROMPTS\prompt-user-stories.txt` | User Stories detailed format |
| `00_PROMPTS\DB2_ERD_Generation_Prompt.md` | ERD generation standard |
| `00_PROMPTS\RPG-Reverse-Engineering-Prompt.md` | Business Rules wiki-notes format |
| `01_SOURCE_FILE\_SUBPROGRAMS\README.md` | Full sub-program inventory with status (340+ lines) |
| `Menu and Programs - 14122026 SCH - Fritz.csv` | Master CSV -- source of module list |

---

## 15. Exact Next Steps (Start of Next Session)

**Step 1 -- Read handover:**
Say: "Read GENERATION_HANDOVER.md and continue."

**Step 2 -- Load skills:**
```
use_skill: rpg-primer-basics
use_skill: rpg-opm-understanding
```

**Step 3 -- Start SGM578 documentation:**

SGM578 is a read-only On Demand Course Unit Enquiry module (~195 lines). Source is pre-staged.

1. Read source from `01_SOURCE_FILE\` or live BIBASSRC/SCSRC (SGM578CL.clp + SGM578.rpg + display file).
2. Analyse and generate 4 MD documents:
   - `SGM578_Complete_Functional_Specification.md` -- 22 sections per `00_PROMPTS\prompt-convert-logical-v2.txt`
   - `SGM578-Business-Rules-Wiki.md` -- 12 sections per `00_PROMPTS\BUSINESS_VIEW_PROMPT.md`
   - `SGM578-User-Stories.md` -- per `00_PROMPTS\prompt-user-stories.txt`
   - `SGM578-ERD.md` -- per `00_PROMPTS\DB2_ERD_Generation_Prompt.md`
3. Render 4 diagrams (fig1-fig4) via mermaid.ink -> save as .jpg.

Output folder: `05_OUTPUT\01_Music_School_Administration\12_On_Demand_Course_Unit_Enquiry\SGM578\`

**Step 4 -- After SGM578 is complete, proceed to SGM638 (Priority 2 from Section 9).**

---

## 6d. Session 25 Work Completed (December 2026)

### SGM503 -- Reason Table Maintenance (ERD gap closed)

`SGM503-ERD.md` was missing despite the module being listed as "FULLY COMPLETE". Document written
this session. All 4 diagrams were already rendered from a prior session (confirmed by file sizes).

| File | Size | Content |
|---|---|---|
| `SGM503-ERD.md` | 8.6 KB | ERD: ReasonTable (SGMRSN) partitions, SchoolUserAccessLevel (SCHUAL/SCHUALL1), SystemControl (MENUCTL); 6 database design findings |
| `diagrams\fig1_process_flow.jpg` | 193 KB | EXISTS (prior session) |
| `diagrams\fig2_component_graph.jpg` | 68 KB | EXISTS (prior session) |
| `diagrams\fig3_call_hierarchy.jpg` | 45 KB | EXISTS (prior session) |
| `diagrams\fig4_erd.jpg` | 62 KB | EXISTS (prior session) |

**Key ERD facts documented:**
- Business entity name: `ReasonTable` (physical: SGMRSN); partitioned by FieldName (SRSNAM)
- SIDVRS partition mirrors 5 source partitions via application-level sync (no DB trigger)
- Delete sync gap: SIDVRS record is NOT auto-deleted when source partition record is deleted
- Access control entity: `SchoolUserAccessLevel` (physical: SCHUAL / logical: SCHUALL1)
- 6 database design findings including hidden Cmd24 key, orphan risk, and missing constraints

### SGM578 -- On Demand Course Unit Enquiry (diagrams completed)

fig3 and fig4 diagrams were missing. Both rendered this session.

| File | Size | Content |
|---|---|---|
| `SGM578-ERD.md` | EXISTS (prior session) | -- |
| `SGM578-Business-Rules-Wiki.md` | EXISTS (prior session) | -- |
| `SGM578-User-Stories.md` | EXISTS (prior session) | -- |
| `SGM578_Complete_Functional_Specification.md` | EXISTS (prior session) | -- |
| `diagrams\fig1_process_flow.jpg` | 97 KB | EXISTS (prior session) |
| `diagrams\fig2_component_graph.jpg` | 51 KB | EXISTS (prior session) |
| `diagrams\fig3_call_hierarchy.jpg` | 24 KB | RENDERED Session 25: SGM578CL->SGM580/SGM578->DAT508/DAT507/SGM551 |
| `diagrams\fig4_erd.jpg` | 54 KB | RENDERED Session 25: ERD CourseUnitMaster/OnDemandCourseUnit/CourseUnitAlphaView |

---

*This file was last updated at the end of Session 25 (December 2026).*
*SGM503 Reason Table Maintenance: FULLY COMPLETE (ERD.md gap closed; 4 MD + 4 diagrams).*
*SGM578 On Demand Course Unit Enquiry: FULLY COMPLETE (fig3 + fig4 diagrams added).*
*Next action: Generate SGM638 Course Unit Extension Search documentation.*


---

## 6e. Session 26 Work Completed (December 2026)

### S No 11-20 Batch Documentation (CSV Modules)

All 7 new modules from S No 11-20 of the CSV manifest were fully documented this session.
S No 14 (SPM008CL), 16 (SGM537CL), and 17 (SGM560CL) were already complete and skipped.

**AS400 Downloads This Session:** None. All source was already staged locally in `01_SOURCE_FILE\`.

| S No | Module | Primary | Output Folder | Duration (est) |
|---|---|---|---|---|
| 11 | Student Movement Table | SST611CL | `11_Student_Movement_Table\SST611\` | ~25 min |
| 12 | School OPTIONS Maintenance | SGM618CL | `12_School_Options_Maintenance\SGM618\` | ~20 min |
| 13 | Teacher Payroll/Royalty Dates | SGM599CL | `13_Teacher_Payroll_Dates\SGM599\` | ~25 min |
| 15 | Cash Refund Enquiry | SPM172 | `15_Cash_Refund_Enquiry\SPM172\` | ~25 min |
| 18 | Course Master Maintenance | SGM506CL | `18_Course_Master_Maintenance\SGM506\` | ~30 min |
| 19 | Course Unit Conversion Master | SGM586CL | `19_Course_Unit_Conversion\SGM586\` | ~20 min |
| 20 | Course Unit Subject Details | SGM589CL | `20_Course_Unit_Subject\SGM589\` | ~20 min |

**Total session time (estimated): ~165 minutes**

Each module received:
- `{MODULE}_Complete_Functional_Specification.md` (22-section technical spec)
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, no RPG field names)
- `{MODULE}-User-Stories.md` (Business View v2, Given/When/Then)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names)
- `diagrams\fig1_process_flow.jpg` (rendered via mermaid.ink)
- `diagrams\fig2_component_graph.jpg` (rendered via mermaid.ink)
- `diagrams\fig3_call_hierarchy.jpg` (rendered via mermaid.ink)
- `diagrams\fig4_erd.jpg` (rendered via mermaid.ink)

### Key Notes from Session 26

- SPM172 has no CLP controller; it is called directly. School access is enforced per-row (SGM527).
- SGM506 delete was permanently removed in April 2014 (source comment by TEECH).
- SGM586 and SGM589 share the same copy-mode pattern (&NGUNUM non-zero) for replicating records to a new course unit.
- SGM618 uses SCHPAL access level check with default 9 (maximum restriction) if program not in SCHPAL.
- SGM599 key date insight: teacher payroll days stored as 2-digit day-of-month only; full date computed at runtime.
- mermaid.ink experienced intermittent 503 errors -- all were resolved with retry after 10-20 second delays.

*This file was last updated at the end of Session 26 (December 2026).*
*7 new modules from CSV S No 11-20 are now FULLY COMPLETE.*
*Next action: Continue with remaining CSV modules or proceed with SGM638 (Priority 1 from Section 9).*
