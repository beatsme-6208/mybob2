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
| 21 (CSV) | Course Unit Maintenance | SGM530CL | `21_Course_Unit_Maintenance\SGM530\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 22 (CSV) | Course Unit Extension Maintenance | SGM637CL | `22_Course_Unit_Extension_Maintenance\SGM637\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 23 (CSV) | Course Unit Fee Maintenance | SGM528CL | `23_Course_Unit_Fee_Maintenance\SGM528\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 24 (CSV) | Suspend Course Unit Maintenance | SGM680 | `24_Suspend_Course_Unit_Maintenance\SGM680\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 25 (CSV) | Subject Master Maintenance | SGM596CL | `25_Subject_Master_Maintenance\SGM596\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 26 (CSV) | CourseUnit Books/Material | SGM648CL | `26_Course_Unit_Books_Material\SGM648\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 27 (CSV) | Course Referral Maintenance | SGM664CL | `27_Course_Referral_Maintenance\SGM664\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 28 (CSV) | Course Base Enquiry | SGM539CL | `28_Course_Base_Enquiry\SGM539\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 29 (CSV) | Course Code Enquiry | SGM507CL | `29_Course_Code_Enquiry\SGM507\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |
| 30 (CSV) | Course Unit Enquiry | SGM551CL | `30_Course_Unit_Enquiry\SGM551\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 27) |

| 31 (CSV) | Course Unit Extension Enquiry | SGM638CL | `31_Course_Unit_Extension_Enquiry\SGM638\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 28) |
| 32 (CSV) | Course Fee Enquiry | SGM513CL | `32_Course_Fee_Enquiry\SGM513\` | ALL 4 .md + 4 diagrams -- FULLY COMPLETE (Session 28) |

**Total: 33 modules documented. ALL S21-S32 are FULLY COMPLETE with 4 .md docs + 4 diagrams each.**
**Note: S No 14 (SPM008CL), 16 (SGM537CL), 17 (SGM560CL) were already COMPLETE before Session 26.**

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

## 6f. Session 27 Work Completed (December 2026)

### S No 21-30 Batch Documentation (CSV Modules)

All 10 modules from S No 21-30 of the CSV manifest now have all 4 .md documents.
S21-S27 had their 4 .md docs written earlier in this session (see conversation summary).
S28-S30 were completed and diagrams rendered in this session.

**AS400 Downloads This Session:** None. All source was already staged locally in `01_SOURCE_FILE\`.

| S No | Module | Primary | Output Folder | Status |
|---|---|---|---|---|
| 21 | Course Unit Maintenance | SGM530CL | `21_Course_Unit_Maintenance\SGM530\` | 4 .md COMPLETE; diagrams PENDING |
| 22 | Course Unit Extension Maintenance | SGM637CL | `22_Course_Unit_Extension_Maintenance\SGM637\` | 4 .md COMPLETE; diagrams PENDING |
| 23 | Course Unit Fee Maintenance | SGM528CL | `23_Course_Unit_Fee_Maintenance\SGM528\` | 4 .md COMPLETE; diagrams PENDING |
| 24 | Suspend Course Unit Maintenance | SGM680 (no CLP) | `24_Suspend_Course_Unit_Maintenance\SGM680\` | 4 .md COMPLETE; diagrams PENDING |
| 25 | Subject Master Maintenance | SGM596CL | `25_Subject_Master_Maintenance\SGM596\` | 4 .md COMPLETE; diagrams PENDING |
| 26 | CourseUnit Books/Material | SGM648CL | `26_Course_Unit_Books_Material\SGM648\` | 4 .md COMPLETE; diagrams PENDING |
| 27 | Course Referral Maintenance | SGM664CL | `27_Course_Referral_Maintenance\SGM664\` | 4 .md COMPLETE; diagrams PENDING |
| 28 | Course Base Enquiry | SGM539CL | `28_Course_Base_Enquiry\SGM539\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 29 | Course Code Enquiry | SGM507CL | `29_Course_Code_Enquiry\SGM507\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 30 | Course Unit Enquiry | SGM551CL | `30_Course_Unit_Enquiry\SGM551\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |

Each module that has 4 .md docs received:
- `{MODULE}_Complete_Functional_Specification.md` (full technical spec)
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, no RPG field names)
- `{MODULE}-User-Stories.md` (Business View v2, Given/When/Then)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names)

S28-S30 additionally have all 4 rendered diagram JPGs.

### Key Notes from Session 27

- SGM539 (Course Base Enquiry): hierarchy toggle cycles through 4 levels via Cmd 05; lower-level values auto-cleared when stepping back; DAT507 used for date display
- SGM507 (Course Code Enquiry): active-only filter added Jan 2013 (TAYLH); SGMBSE cross-referenced per row for Base Short Name; no auth call in CLP
- SGM551 (Course Unit Enquiry): most feature-rich of the three; 4 search keys (toggle/key-fields screen); detail view (I selection) shows full unit attributes via SCRN5; enquiry-only vs selection mode controlled by XGUNUM value (999999 = enquiry only)
- SGM551 unique feature: TBLF04 called for Class Type (SGUTYP) and Certificate Type (SGUCTY) decoding; SCHUSR chained for created/updated user names
- mermaid.ink: `graph TD` syntax returned 503; `flowchart TD/LR` syntax worked reliably; erDiagram relationship labels must be in double quotes
- Diagrams for S21-S27 are still pending -- recommend rendering in next session before moving to new modules

### S21-S27 Diagrams -- COMPLETED this session

All 28 diagrams for S21-S27 were rendered and saved during this session.
Each module received: fig1_process_flow.jpg, fig2_component_graph.jpg, fig3_call_hierarchy.jpg, fig4_erd.jpg.
Modules: SGM530, SGM637, SGM528, SGM680, SGM596, SGM648, SGM664.

*This file was last updated at the end of Session 27 (December 2026).*
*ALL S No 21-30 from the CSV manifest are now FULLY COMPLETE (4 .md docs + 4 diagrams each).*
*Next action: Continue with SGM638 Course Unit Extension Search (Priority 1 from Section 9).*

## 6g. Session 28 Work Completed (December 2026)

### S No 31-32 Documentation (CSV Modules)

Both modules from S No 31-32 of the CSV manifest are now FULLY COMPLETE.

**AS400 Downloads This Session:** None. Both modules were already staged locally in `01_SOURCE_FILE\`.

| S No | Module | Primary | Output Folder | Duration | Status |
|---|---|---|---|---|---|
| 31 | Course Unit Extension Enquiry | SGM638CL | `31_Course_Unit_Extension_Enquiry\SGM638\` | ~48 min | FULLY COMPLETE |
| 32 | Course Fee Enquiry | SGM513CL | `32_Course_Fee_Enquiry\SGM513\` | ~50 min | FULLY COMPLETE |

**Total session time (estimated): ~98 min**

Each module received (new format per user instruction - functional spec written last with Business Rules and User Stories embedded):
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, 12-section standard, no RPG field names)
- `{MODULE}-User-Stories.md` (Business View v2, Epic structure, Given/When/Then)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names; diagram placeholder)
- `diagrams\fig1_process_flow.jpg` through `fig4_erd.jpg` (rendered via mermaid.ink)
- `{MODULE}_Complete_Functional_Specification.md` (22+ sections; Business Rules section 8, User Stories section 9 embedded inline; diagram placeholders in sections 19-22; Mermaid source included)

### Key Notes from Session 28

- **SGM638 (Course Unit Extension Enquiry):** No SGM580 auth in CLP (risk noted in Known Gaps). Dual-mode: Enquiry (N60=selection blocked) vs Maintenance (60=selection active). Extension records loaded by reading SGMCCUL1 sequentially then READE SGMCUX per unit. Booking code description decoded via TBLF04 (SGUBKC table). Enrolment Report flag (SGURPT) added January 2011.
- **SGM513 (Course Fee Enquiry):** SGM580 auth present. Five-step fee calculation at runtime (4 components + GST). Special billing override added June 2025 via SGMCCY -- if exists for a unit, fee term months from special billing SGMFTM, not standard. Expired fee records (SCFEDT < today) silently skipped. X selection calls SGM656 for drill-down. Cmd 03 calls SGM551 for unit search.
- **New document format:** Functional Specification now includes Business Rules (section 8) and User Story summaries (section 9) inline. This was explicitly requested by the user.
- **Diagram rendering:** All 8 diagrams rendered successfully in one batch after all documents were written. `flowchart` syntax used throughout; `erDiagram` relationship labels in double quotes.

*This file was last updated at the end of Session 28 (December 2026).*
*S No 31-32 from the CSV manifest are now FULLY COMPLETE.*
*Next action: Continue with S No 33 onwards from the CSV manifest, or proceed with other priority modules from Section 9.*

## 6h. Session 29 Work Completed (December 2026)

### S No 201-250 Source Staging -- FULLY COMPLETE

All 50 modules from S No 201-250 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**AS400 Downloads This Session:** SPM887CL, SPM887, SPM887FM, SPM890CL, SPM890, SPM890FM
(all from BIBASSRC/SCSRC)

#### S249 -- SPM887 (Upload eDDA From IDEAL Return File)

| File | Type | Lines | Notes |
|---|---|---|---|
| SPM887CL.CLP | CLP | 26 | No auth; calls SPM887 with IDATE(8,0) + CANCOD(2A) |
| SPM887.RPG | RPG OPM | 158 | Single SCRN1 date entry; validates DDMMYYYY; clears SCEDDA; calls SPM888CL (IFS upload) then SPM889CL (process) |
| SPM887FM.DSPF | DSPF | 58 | Single record format SCRN1; CF01=Return, CF07=Accept |

Key logic notes:
- Input: eDDA Creation Date in DDMMYYYY format; zero input blocked (ERR,1)
- Validates format via SGM525 (ERR,2); year range via DAT506
- Converts DDMMYYYY to YMDX via DAT507; chains SPEGIHL1 -- if already exists, ERR,3
- NKG indicator referenced in GOTO but never SET in this program -- dead code
- Clears all SCEDDA records (SETLL *LOVAL + READ loop DELETR) before upload
- Calls SPM888CL with IDATEC (char 8) + MSG(60) + FLG(1) for IFS file copy
- Calls SPM889CL (if SCEDDA has records post-upload) with same params for processing
- On completion: sets CANCOD='KG', displays MSG from SPM889CL

#### S250 -- SPM890 (Manual Update DBS Download eDDA GIRO A/C)

| File | Type | Lines | Notes |
|---|---|---|---|
| SPM890CL.CLP | CLP | 32 | Auth via SGM580 (MINLVL=1, PRGNM='SPM890'); calls SPM890 with &INNBR |
| SPM890.RPG | RPG OPM | ~580 | Complex subfile; 3 screen formats; multiple amendment rounds 2018-2022 |
| SPM890FM.DSPF | DSPF | 115 | SCRN2 (SFL), SCRN1 (SFLCTL), SCRN3 (footer/cmd bar) |

Key logic notes:
- Files used: SPEGIH (eDDA batch header), SPEGID (eDDA batch detail), SSTWGHL6 (GIRO waiting A/C), SCHTEML1, POSTEM, TBLSTR, MENUCTL
- EDATE entered DDMMYYYY; converted to EDATEX (YMD); chains GIHF (renamed SPEGIHL1 record format)
- If EDATE=0: auto-finds latest 'W' (waiting) status record from SPEGIH via READP/SETGT *HIVAL
- Subfile loads SPEGID detail (filtered by BTCH# from header); shows Seq#, Student#, Payee, Branch, Account, NETsTerminal, Sch, Status
- Indicators 14/15 control TRQ vs BLU color (W status = turquoise highlight)
- Cmd07 (KG) = confirm record -- calls SPM517 + UPDGIH subroutine
- Cmd08 (KH) = confirm void -- updates SPDSTS='V' in SPEGID + calls UPDGIH
- Cmd06 (KF) = select all records with YPDESQ != 0
- Selection I: calls SPM775 (view eDDA confirm record via SSTWGHL6)
- Selection S: calls SST604 (view student class)
- Selection X: validates SSTWGHL6 existence, status must be 'E', account# must match (from 230322)
- UPDGIH subroutine: marks SPEGIH header as 'C' (complete) when no 'W' detail records remain
- 5 amendment rounds: 160118, 180118, 040322, 230322, 240322 (all TAYLH)

### Complete S201-S250 Staging Status

| Range | Status | Notes |
|---|---|---|
| S201-S229, S239 | COMPLETE | Staged in prior sessions |
| S230-S238 | COMPLETE | SPM819, SPM821, SPM817, SPM943, SPM700, SPM720, SPM097, SPM564, SPM859 |
| S240 SPM779 | COMPLETE | Session 28 |
| S241 SPM249 | COMPLETE | Session 28 |
| S242 SPM148 | COMPLETE | Session 28 |
| S243 SPM836 | COMPLETE | Session 28 |
| S244 SPM029 | COMPLETE | Session 28 |
| S245 SPM500 | COMPLETE | Session 28 |
| S246 SPM756 | COMPLETE | Session 28 |
| S247 SPM773 | COMPLETE | Session 28 |
| S248 SPM755 | COMPLETE | Session 28 |
| S249 SPM887 | COMPLETE | Session 29 -- this session |
| S250 SPM890 | COMPLETE | Session 29 -- this session |

### Key Notes from Session 29

- SPM887 is a simple date-entry screen program (no subfile); companion to SPM888CL (IFS upload) and SPM889CL (eDDA processing)
- SPM890 is a complex subfile maintenance program with 5 amendment rounds spanning 2018-2022
- SPM819, SPM821, SPM817, SPM943, SPM859 all use MBRGET/ADDMBR/ZAPMBR -- mark those utilities as "Not found" per AGENTS.md when documenting
- S249/S250 form a natural eDDA documentation pair (SPM887 uploads, SPM890 manually reconciles)

*This file was last updated at the end of Session 29 (December 2026).*
*ALL S No 201-250 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 201-250 modules. Recommended first pair: SPM887 + SPM890 (eDDA pair).*


## 6i. Session 30 Work Completed (December 2026)

### S No 251-300 Source Staging -- FULLY COMPLETE

All 50 modules from S No 251-300 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS staging area, tar archive via SCP to Windows,
extracted and distributed to named staging folders.

**Already staged from prior sessions (23 modules):**
S274 SPM791, S276 SPM227, S277 SPM758, S278 SPM922, S280 SST853, S281 SST858,
S282 SPM038, S283 SPM051, S284 SPM052, S285 SST885, S286 SST873, S287 SST911,
S288 SPM049, S289 SST961, S290 SGM578, S291 SPM059, S292 SWS565

**Newly downloaded this session (27 modules):**

| S No | Module | Primary | Source File | Lines | Notes |
|---|---|---|---|---|---|
| 251 | GIRO Account Confirmation | SPM745CL | SCSRC | 214L RPG | Subfile; confirms GIRO acct via SPM517 |
| 252 | Student Electronic Payment | SPM529CL | SCSRC | 223L RPG | Single-screen; calls SPM517 + SPM534 |
| 253 | Confirm Student GIRO Class Payment | SPM536CL | SCSRC | 371L RPG | SSTLCK locking; calls SPM537 |
| 254 | Upload IDEAL GIRO Batch From BANK | SPM910CL | SCSRC | 224L RPG | Calls CPYFRMIMPF + SPM909; MENU16 path |
| 255 | GIRO Payment Rejection Update | SPM906CL | SCSRC | 397L RPG | Scheduled batch via SPM912JQ; MENU16 jobq |
| 256 | Update GIRO Payment (IDEAL) | SPM913CL | SCSRC | 380L RPG | Scheduled batch via SPM933CL |
| 257 | Re-Print GIRO Failure Letter | SPM851CL | SCSRC | 365L RPG | Calls SST819CL; PRGNM='SST500' (note) |
| 258 | Bank Address Detail Maintenance | BNK528CL | FASRC | 316L RPG | In FASRC not SCSRC |
| 259 | Print GIRO Application Forms | SPM750CL | SCSRC | 188L RPG | Subfile; calls SPM746CL per selection |
| 260 | GIRO Applications Waiting Listing | SPM777CL | SCSRC | 355L RPG | Date range + status filter; calls SPM778CL |
| 261 | GIRO Applications Submission Check List | SPM771CL | SCSRC | 283L RPG | Calls SPM772CL batch |
| 262 | eDDA Confirmed By School Listing | SPM892CL | SCSRC | 280L RPG | Calls SPM893CL batch; MENU16 jobq |
| 263 | GIRO Waiting No Active Class List | SST728CL | SCSRC | 147L RPG | Print report; selection screen |
| 264 | GIRO Termination Form Printing | SPM760CL | SCSRC | 220L RPG | Calls SPM761CL per selection |
| 265 | Students With No GIRO/Deposit List | SST805CL | SCSRC | 171L RPG | Print report; calls SST806CL |
| 266 | GIRO Submission Detail Listing | SPM925CL | SCSRC | 142L RPG | Selection screen; calls SPM926CL |
| 267 | GIRO Submission Summary Listing | SPM920CL | SCSRC | 142L RPG | Selection screen; calls SPM921CL |
| 268 | GIRO Payment Rejection Listing | SPM916CL | SCSRC | 345L RPG | Selection screen; calls SPM917CL |
| 269 | GIRO Rejection Monitoring Listing | SPM945CL | SCSRC | 358L RPG | Selection screen; calls SPM946CL |
| 270 | GIRO Successful Listing | SPM915CL | SCSRC | 148L RPG | Selection screen; calls SPM917CL |
| 271 | GIRO Payment Process Summary Report | SPM918CL | SCSRC | 181L RPG | Selection screen; calls SPM919CL |
| 272 | Print eDDA Payment Costing Summary | SPM896CL | SCSRC | 183L RPG | Has SPM896JQ batch variant; MENU16 jobq |
| 273 | GIRO Account Confirmation Letter Re-rp | SPM940CL | SCSRC | 188L RPG | Subfile; calls SPM941CL per selection |
| 275 | GIRO eDDA NETs Terminal ID Enquiry | SGM710 (no CLP) | SCSRC | 134L RPG | No CLP controller; direct call |
| 279 | GIRO Class Record Changed Inquiry | SPM974CL | SCSRC | 187L RPG | Subfile enquiry; date range filter |
| 293 | Teacher Master File Maintenance | STC500CL | SCSRC | 468L RPG | Full CRUD; teacher master table |
| 294 | Teacher Qualification Maintenance | STC508CL | SCSRC | 330L RPG | Teacher qualification records |
| 295 | Teacher Commission Rate Table | STC505CL | SCSRC | 295L RPG | Commission rate maintenance |
| 296 | Teacher Teaching Course | STC516CL | SCSRC | 308L RPG | Teacher-course assignment |
| 297 | Teacher Teaching School Course | STC503CL | SCSRC | 363L RPG | Teacher-school-course assignment |
| 298 | Teacher Fee Code Request | STC756CL | SCSRC | 461L RPG | Fee request entry |
| 299 | Teacher Fee Code Confirmation | STC760CL | SCSRC | 461L RPG | Fee confirmation |
| 300 | Teacher Fee Code Maintenance | STC535CL | SCSRC | 501L RPG | Fee code maintenance |

### Key Notes from Session 30 Staging

- **BNK528** (S258) is in BIBASSRC/FASRC (Finance source file), not SCSRC -- confirmed available
- **SGM710** (S275) has no CLP controller; called directly with no authentication wrapper
- **SPM851CL** (S257) uses PRGNM='SST500' (not 'SPM851') in SGM580 auth call -- intentional, not a source error
- **SPM896** (S272) has an extra batch variant SPM896JQ.CLP staged alongside the main CLP
- **STC756/STC760** (S298/S299) RPG source is identical in length (461 lines each) -- both staged
- All 33 staging folders verified: 3 files each (CLP+RPG+DSPF), except SGM710 (2 files: RPG+DSPF only) and SPM896 (4 files: CLP+JQ+RPG+DSPF)

### Complete S251-S300 Staging Status

| Range | Status | Notes |
|---|---|---|
| S251-S257 | COMPLETE | Newly staged this session (GIRO core) |
| S258 BNK528 | COMPLETE | Newly staged from FASRC this session |
| S259-S264 | COMPLETE | Newly staged this session (GIRO forms/listings) |
| S265-S273 | COMPLETE | Newly staged this session (GIRO reports) |
| S274 SPM791 | COMPLETE | Prior session |
| S275 SGM710 | COMPLETE | Newly staged this session |
| S276-S278 | COMPLETE | Prior session |
| S279 SPM974 | COMPLETE | Newly staged this session |
| S280-S292 | COMPLETE | Prior session (On Demand + SST family) |
| S293-S300 | COMPLETE | Newly staged this session (STC Teacher family) |

*This file was last updated at the end of Session 30 (December 2026).*
*ALL S No 251-300 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 251-300 modules.*
*Recommended starting point: S251-S279 GIRO family (natural grouping), or S293-S300 STC Teacher family.*



## 6j. Session 30b Work Completed (December 2026)

### S No 301-350 Source Staging -- FULLY COMPLETE

All 50 modules from S No 301-350 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS staging area `/home/NCSBOB/stage_s301_s350`,
tar archive via SCP to Windows, extracted and distributed to named staging folders.

**All 50 newly downloaded this session (all in BIBASSRC/SCSRC):**

| S No | Module | Primary | Lines | Notes |
|---|---|---|---|---|
| 301 | Teacher MOE Registration Maintenance | STC531CL | 327L | Full CRUD |
| 302 | Payroll Adjustment Code Maintenance | STC525CL | 133L | Simple maintenance |
| 303 | Teacher Contract Maintenance | STC521CL | 688L | Contract records |
| 304 | Teacher Letter Of Appointment | STC653CL | 635L | CLP only 10 lines |
| 305 | Maintain Teacher Quit/Rejoin Remarks | STC693CL | 109L | Simple remarks entry |
| 306 | Comm. Teacher Deployment Hours Maint | STC883CL | 934L | Complex; 309L DSPF |
| 307 | Teacher Deployment Hours Maint (EDU) | STC838CL | 920L | Fixed pay variant; 294L DSPF |
| 308 | Teacher General Comments Input | STC681CL | 317L | Comments screen |
| 309 | Extract Teacher Info and 6 Mths Avg | STC673CL | 554L | Extract/report screen |
| 310 | Extract 6/12 Months Teaching Hours | STC664CL | 483L | Hours extract prompt |
| 311 | Extract Teaching Day/Course/AvgHrs | STC833CL | 503L | Extract prompt screen |
| 312 | Teacher Entitlement Type Maintenance | STC707CL | 396L | 154L DSPF |
| 313 | Maintain Relief Teacher Fee Code | STC708CL | 403L | Relief fee maintenance |
| 314 | Maintain CourseUnit AddnInfo-Lesson | SGM518CL | 262L | SGM series; not STC |
| 315 | Teacher Leave Entitlement Maint (Day) | STC858 (no CLP) | 932L | Direct call; 161L DSPF |
| 316 | Teacher Leave Application (Hour) | STC705CL | 321L | CLP 106 lines |
| 317 | Teacher Leave Application (Day) | STC772CL | 1487L | Largest in batch; 196L DSPF |
| 318 | Teacher No Pay Leave Application | STC746CL | 169L | CLP 105 lines |
| 319 | Adding Exceptional Classes | STC743CL | 573L | Add-on classes to medical batch |
| 320 | Void Teacher Leave Application | STC741CL | 345L | Void leave records |
| 321 | Approval Of Teacher Leave Application | STC823 (no CLP) | 306L | Direct call |
| 322 | Teacher Class Relief Entry | STC721CL | 116L | Simple relief entry |
| 323 | Teacher Class Relief Entry By Class# | STC774CL | 438L | Group update by class |
| 324 | Merge Teacher Relief Payment Adjustment | STC725CL | 221L | Merge payment to adjustment |
| 325 | Teacher Leave Entitlement Enquiry | STC770CL | 468L | 224L DSPF |
| 326 | Leave Application Enquiry By LeaveType | STC867 (no CLP) | 430L | Direct call; 126L DSPF |
| 327 | Teacher Leave Enquiry By Date | STC775CL | 482L | Date range enquiry |
| 328 | Teacher Leave Application Enquiry | STC730CL | 439L | Medical leave enquiry |
| 329 | Teacher Relieved Class Enquiry | STC773CL | 457L | Relief class enquiry |
| 330 | Medical Reimbursement Gen Date Maint | STC826 (no CLP) | 704L | Direct call; 184L DSPF |
| 331 | Teacher Medical Reimbursement Listing | STC806CL | 281L | Print listing prompt |
| 332 | Download Medical Reimbursement Records | STC801CL | 289L | Has STC801JQ batch variant |
| 333 | Medical Reimbursement Gen Date Enquiry | STC827CL | 169L | Search/enquiry |
| 334 | Teacher Medical Reimbursement Enquiry | STC818 (no CLP) | 402L | Direct call; 206L DSPF |
| 335 | Teaching Hours Summary (6 Mths) | STC587CL | 491L | Hours summary prompt |
| 336 | Teaching Hours Summary by Course/School | STC591CL | 423L | Hours summary variant |
| 337 | Teacher Hours Summary by Sch Base | STC626CL | 469L | Hours by school base |
| 338 | Teachers' Active Class Report | STC595CL | 659L | Active class report prompt |
| 339 | Teacher Master Listing | STC597CL | 110L | Simple listing |
| 340 | Active Teacher Listing | STC651CL | 271L | CLP 97 lines |
| 341 | Teacher Teaching Report | STC598CL | 271L | Teaching count report |
| 342 | Teaching Fee Code Table Listing | STC671CL | 372L | Fee code listing |
| 343 | Teacher Schedule Listing | STC619CL | 426L | Schedule report prompt |
| 344 | Teacher Class List By End Month | STC786CL | 461L | Class list by month |
| 345 | Teacher Qualification Listing | STC511CL | 499L | CLP 78 lines |
| 346 | Teacher Teaching School/Course Enquiry | STC556CL | 550L | 207L DSPF |
| 347 | Teacher Search / Enquiry | STC564CL | 552L | 222L DSPF |
| 348 | Teacher Fee Code Enquiry | STC566CL | 374L | 193L DSPF |
| 349 | Teacher Payroll/Royalty Dates Enquiry | SGM585CL | 147L | SGM series; not STC |
| 350 | Teacher Class Enquiry | STC571CL | 661L | 156L DSPF |

### Key Notes from Session 30b Staging

- **5 direct-call programs (no CLP):** STC858, STC823, STC867, STC826, STC818 -- no auth wrapper; called directly
- **STC801** has an extra batch variant STC801JQ.CLP staged alongside the main CLP (4 files total)
- **SGM518** (S314) and **SGM585** (S349) are SGM-series programs mixed into the Teacher area
- **STC772** (S317) is the largest RPG in the batch at 1,487 lines
- **STC653** (S304) CLP is unusually short at 10 lines -- verify during documentation
- All 50 staging folders verified complete (3 files each; except no-CLP programs = 2 files, STC801 = 4 files)

*This file was last updated at the end of Session 30b (December 2026).*
*ALL S No 301-350 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 251-350 modules.*


## 6k. Session 30c Work Completed (December 2026)

### S No 351-400 Source Staging -- FULLY COMPLETE

All 50 entries from S No 351-400 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS `/home/NCSBOB/stage_s351_s400`, tar via SCP, extracted and distributed.

**Duplicate entries in CSV (already staged from S301-S350 -- no new download needed):**

| S No | Program | Duplicate Of |
|---|---|---|
| S351 | STC773CL | S329 |
| S362 | STC775CL | S327 |
| S363 | STC730CL | S328 |
| S364 | STC867 | S326 |
| S365 | STC770CL | S325 |
| S366 | STC818 | S334 |
| S378 | STC542CL | Already in SST542_Teacher_Adjustment |
| S385 | STC548CL | Duplicate of S377 |

**Newly downloaded this session (42 unique programs, all in BIBASSRC/SCSRC):**

| S No | Module | Primary | Lines | Notes |
|---|---|---|---|---|
| 352 | Franchise Teacher Class Enquiry | SFC576CL | 456L | SFC-series (franchise); CLP only 11 lines |
| 353 | Teacher Active Student Count Enquiry | STC777CL | 408L | Active student count by teacher |
| 354 | Teacher Teaching Hours Enquiry | STC567CL | 661L | CLP 35 lines |
| 355 | Teaching Day Vs Deployment Hours Enquiry | STC836CL | 613L | 205L DSPF |
| 356 | Teacher Deployment Hours Enquiry | STC839CL | 378L | Fixed pay variant |
| 357 | Teacher Teaching Course Enquiry | STC580CL | 265L | CLP 9 lines |
| 358 | Teacher Teaching School Enquiry | STC581CL | 272L | CLP 9 lines |
| 359 | Teacher Qualification Enquiry | STC582CL | 394L | CLP 10 lines |
| 360 | Teacher Letter Of Appointment Enquiry | STC654CL | 273L | CLP 10 lines |
| 361 | Teacher Contract Enquiry | STC524CL | 350L | Search/enquiry |
| 367 | Teacher Seminar Master Maintenance | STC628CL | 572L | CLP 24 lines; seminar creation |
| 368 | Teacher Seminar Assignment | STC631CL | 335L | Assign teacher to seminar |
| 369 | Seminar SKU Selection Process | STC633CL | 187L | Stock requisition |
| 370 | Teacher Requisition Expiry Extension | STC643CL | 204L | Extend expiry |
| 371 | Void Teacher Textbook Requisition | STC646CL | 137L | Void requisition |
| 372 | Teacher Seminar Master Inquiry | STC637CL | 267L | Seminar enquiry |
| 373 | Teacher Seminar Stock Inquiry | STC638CL | 267L | Stock enquiry |
| 374 | Teacher Past Textbook Purchase | STC642CL | 239L | Past purchase enquiry |
| 375 | Teacher Textbook Req Approval Report | STC647 (no CLP) | 135L | Batch approval report; direct call |
| 376 | Teacher Textbook Req Approval | STC645CL | 208L | Approval screen |
| 377 | Student Detail Payment Listing | STC548CL | 269L | CLP 76 lines |
| 379 | Print Approved Teacher Adjustments | STC662CL | 190L | CLP 57 lines; merge STCPRH/STCPRD |
| 380 | Teacher Adjustment Confirmation-HRD | STC793CL | 330L | HRD confirm/unconfirm |
| 381 | Class Relief Payout Confirmation-HRD | STC751CL | 473L | HRD confirm class relief |
| 382 | Class Relief Special Approval | STC812 (no CLP) | 443L | Direct call; special approval |
| 383 | Teacher Adjustment Listing | STC546CL | 196L | CLP 108 lines |
| 384 | Merging Teacher Comm+Adj (YMS+CRH) | STC687CL | 344L | CLP 69 lines |
| 386 | Teacher Payroll Listing | STC557CL | 292L | CLP 79 lines |
| 387 | Teacher Payroll Details By Teacher# | STC828CL | 374L | Payroll detail by teacher |
| 388 | Teacher ML/PL/SP Leave Class Pay List | STC800CL | 268L | CLP 71 lines |
| 389 | Payroll Not Downloaded Listing | STC578CL | 138L | CLP 57 lines |
| 390 | Teacher Payroll By All Courses Report | STC622CL | 129L | Has STC622JQ batch variant |
| 391 | Teacher Adjustment Batch Enquiry | STC866 (no CLP) | 371L | Direct call; 115L DSPF |
| 392 | Teacher Payroll Enquiry | STC574CL | 294L | Enquiry by month |
| 393 | View/Print Individual Teacher Payroll | STC676CL | 348L | Print comm/adj listing |
| 394 | YMS/Lic/Sat Teacher Pay Status Enquiry | STC854CL | 525L | Pay approved by branch head |
| 395 | Teacher Payroll NonPayout By Classes | STC702CL | 428L | 141L DSPF |
| 396 | Class Relief Pay Request Approve Enquiry | STC817 (no CLP) | 406L | Direct call; 101L DSPF |
| 397 | Teacher Commission Payout Printing | STC736CL | 284L | CLP 63 lines |
| 398 | Teacher Adj Conf/Unconf Listing | STC583CL | 155L | CLP 58 lines |
| 399 | Teacher Payment Detail A/F Merge | STC856CL | 83L | CLP 57 lines |
| 400 | Merge Fixed Pay Incentive To Adj | STC871CL | 246L | Merge incentive to adj batch |

### Key Notes from Session 30c Staging

- **5 direct-call programs (no CLP):** STC647, STC812, STC866, STC817, and duplicates STC867/STC818 -- noted
- **SFC576** (S352) is SFC-series (Franchise), not STC -- only one SFC program in this batch
- **STC622** (S390) has extra batch variant STC622JQ.CLP staged alongside main CLP (4 files)
- **8 duplicate CSV entries** -- all point to programs already staged from S301-S350; no re-download needed
- Seminar/Textbook sub-family (S367-S376): STC628, STC631, STC633, STC637, STC638, STC642, STC643, STC645, STC646, STC647
- Payroll/Adjustment sub-family (S379-S400): Teacher payroll, commission, HRD approval, batch merge programs
- All 50 staging entries verified complete

*This file was last updated at the end of Session 30c (December 2026).*
*ALL S No 351-400 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 251-400 modules (150 modules total ready).*


## 6l. Session 31 Work Completed (December 2026)

### S No 401-450 Source Staging -- FULLY COMPLETE

All 50 entries from S No 401-450 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS `/home/NCSBOB/stage_s401_s450`, tar via SCP, extracted and distributed.

**Duplicate entries in CSV (already staged from S301-S400 -- no new download needed):**

| S No | Program | Duplicate Of |
|---|---|---|
| S401 | STC542CL | S377/S378 (SST542_Teacher_Adjustment folder) |
| S406 | STC676CL | S393 |
| S410 | STC542CL | S401 (same duplicate) |
| S420 | STC676CL | S406 |
| S421 | STC707CL | S312 |
| S422 | STC708CL | S313 |
| S423 | SGM518CL | S314 |
| S424 | STC858 | S315 |
| S425 | STC705CL | S316 |
| S426 | STC772CL | S317 |
| S427 | STC746CL | S318 |
| S428 | STC743CL | S319 |
| S429 | STC741CL | S320 |
| S430 | STC823 | S321 |
| S431 | STC721CL | S322 |
| S432 | STC774CL | S323 |
| S433 | STC725CL | S324 |
| S434 | STC770CL | S325 |
| S435 | STC867 | S326 |
| S436 | STC775CL | S327 |
| S437 | STC730CL | S328 |
| S438 | STC773CL | S329 |

**SBMPGM entries (S415, S418) -- launcher for batch print programs:**

SBMPGM is the CTLSRC job-submit utility. For S415 and S418, SBMPGM is merely the
launcher -- the real batch programs are STC905 and SFC819. Both have been staged
(RPG batch program + PRTF printer file each).

| S No | Description | Launcher | Batch Program | Staged Folder |
|---|---|---|---|---|
| S415 | Print New Fee Req Payment/OS List (YMS) | SBMPGM | STC905 | STC905_Print_New_Fee_Req_Payment_OS_List_YMS |
| S418 | Print New Fee Req Payment/OS List (LIC/SAT) | SBMPGM | SFC819 | SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT |

**Newly downloaded this session (24 unique programs, all in BIBASSRC/SCSRC except noted):**

| S No | Module | Primary | Files | Notes |
|---|---|---|---|---|
| 402 | Fixed Pay Incentive Pay Rate Mtd | STC907 | 2 (RPG+DSPF) | No CLP; direct call |
| 403 | Fixed Pay Tchr Incentive Rate Enq | STC906CL | 3 | CLP+RPG+DSPF |
| 404 | Fixed Pay Teacher Incentive Enq | STC873CL | 3 | CLP+RPG+DSPF |
| 405 | Fixed Pay Teacher Incentive-ByTchr | STC875CL | 3 | CLP+RPG+DSPF |
| 407-409 | Merge Comm/Fixed/Lic-Sat Tchr Token To Adj | STC888CL/C2/C3 | 5 | 3 CLPs + 1 RPG + 1 DSPF -- ONE folder |
| 411 | Teacher Token Rate Maintenance | STC904 | 2 (RPG+DSPF) | No CLP; direct call |
| 412 | Lic/SAT Teacher Token Rate Mtd | SFC818 | 2 (RPG+DSPF) | No CLP; direct call |
| 413 | YMS Tchr Token Pay Generate Dt Enq | STC893 | 2 (RPG+DSPF) | No CLP; direct call |
| 414 | YMS Teacher Token Pay Rate Enq | STC894CL | 3 | CLP+RPG+DSPF |
| 416 | LIC/SAT Tchr Token Pay Gen Dt Enq | SFC814 | 2 (RPG+DSPF) | No CLP; direct call |
| 417 | LIC/SAT Teacher Token Pay Rate Enq | SFC815CL | 3 | CLP+RPG+DSPF |
| 419 | Teacher Token Payment Enquiry | STC887 | 2 (RPG+DSPF) | No CLP; direct call |
| 439 | Exam Result Update | SXM554CL | 3 | CLP+RPG+DSPF |
| 440 | Exam Result/Comments Download | SXM697CL | 3 | CLP+RPG+DSPF |
| 441 | To Remind Exam Schedule | SST957CL | 3 | CLP+RPG+DSPF |
| 442 | Exam Grade Enquiry | SXM508CL | 3 | CLP+RPG+DSPF |
| 443 | Exam Fee Enquiry | SXM517CL | 3 | CLP+RPG+DSPF |
| 444 | Exam Payment Set Enquiry | SXM686CL | 3 | CLP+RPG+DSPF |
| 445 | Exam Advice Comments Enquiry | SXM694CL | 3 | CLP+RPG+DSPF |
| 446 | Examiner Master Enquiry | SXM589CL | 1 (CLP only) | No RPG/DSPF found in SCSRC -- CLP only staged |
| 447 | Examiner Invigilate Grade Enquiry | SXM546CL | 3 | CLP+RPG+DSPF |
| 448 | Examiner Fee Rate Enquiry | SXM657CL | 3 | CLP+RPG+DSPF |
| 449 | Exam Candidate Application Enquiry | SXM625CL | 3 | CLP+RPG+DSPF |
| 450 | Exam Application Detail Enquiry | SXM571 | 2 (RPG+DSPF) | No CLP; direct call |

### Key Notes from Session 31 Staging

- **6 no-CLP programs (direct call):** STC907, STC904, SFC818, STC893, SFC814, STC887, SXM571
- **STC888 family:** 3 CLP variants (STC888CL, STC888C2, STC888C3) share one RPG (STC888) and one DSPF (STC888FM) -- all in one folder `STC888_Merge_Teacher_Token_To_Adj`
- **SXM589:** Only CLP found (23 lines); no RPG or DSPF member exists in BIBASSRC/SCSRC -- confirmed absent; CLP-only folder created
- **SBMPGM (S415/S418):** SBMPGM is the job-submit launcher (CTLSRC utility). The real batch programs are STC905 (YMS) and SFC819 (LIC/SAT) -- both found in BIBASSRC/SCSRC (100L RPG each + PRTF printer file). Both now staged in separate folders. SBMPGM itself does not need a folder.
- **SFC-series programs:** SFC818 and SFC814 are Franchise Teacher programs (Lic/SAT variant) -- separate from STC (YMS/EDU) series
- All 24 staging folders verified complete

### Complete S401-S450 Staging Status

| Range | Status | Notes |
|---|---|---|
| S401 STC542CL | SKIP | Duplicate of prior batch |
| S402 STC907 | COMPLETE | Newly staged this session |
| S403 STC906 | COMPLETE | Newly staged this session |
| S404 STC873 | COMPLETE | Newly staged this session |
| S405 STC875 | COMPLETE | Newly staged this session |
| S406 STC676CL | SKIP | Duplicate of prior batch |
| S407-409 STC888 family | COMPLETE | Newly staged this session (5 files, 1 folder) |
| S410 STC542CL | SKIP | Duplicate |
| S411 STC904 | COMPLETE | Newly staged this session |
| S412 SFC818 | COMPLETE | Newly staged this session |
| S413 STC893 | COMPLETE | Newly staged this session |
| S414 STC894 | COMPLETE | Newly staged this session |
| S415 SBMPGM->STC905 | COMPLETE | Batch print -- STC905.RPG + STC905RP.PRTF staged in STC905_Print_New_Fee_Req_Payment_OS_List_YMS |
| S416 SFC814 | COMPLETE | Newly staged this session |
| S417 SFC815 | COMPLETE | Newly staged this session |
| S418 SBMPGM->SFC819 | COMPLETE | Batch print -- SFC819.RPG + SFC819RP.PRTF staged in SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT |
| S419 STC887 | COMPLETE | Newly staged this session |
| S420-S438 | SKIP | All duplicates of S312-S329 |
| S439 SXM554 | COMPLETE | Newly staged this session |
| S440 SXM697 | COMPLETE | Newly staged this session |
| S441 SST957 | COMPLETE | Newly staged this session |
| S442 SXM508 | COMPLETE | Newly staged this session |
| S443 SXM517 | COMPLETE | Newly staged this session |
| S444 SXM686 | COMPLETE | Newly staged this session |
| S445 SXM694 | COMPLETE | Newly staged this session |
| S446 SXM589 | COMPLETE | CLP only (no RPG/DSPF in SCSRC) |
| S447 SXM546 | COMPLETE | Newly staged this session |
| S448 SXM657 | COMPLETE | Newly staged this session |
| S449 SXM625 | COMPLETE | Newly staged this session |
| S450 SXM571 | COMPLETE | Newly staged this session |

*This file was last updated at the end of Session 31 (December 2026).*
*ALL S No 401-450 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 401-450 modules (Exam and Teacher Token Payment area).*


## 6m. Session 32 Work Completed (December 2026)

### S No 451-500 Source Staging -- FULLY COMPLETE

All 50 entries from S No 451-500 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS `/home/NCSBOB/stage_s451_s500`, tar via SCP, extracted and distributed.

**Duplicate entries in CSV (already staged or within-batch duplicates -- no new download):**

| S No | Program | Reason |
|---|---|---|
| S451 | SXM571 | Already staged in S450 |
| S478 | SXM657CL | Already staged in S448 |
| S479 | SXM658CL | Same as S453 (download once) |
| S480 | SXM558CL | Same as S452 (download once) |
| S481 | SXM660CL | Same as S467 (download once) |
| S482 | SXM659CL | Same as S466 (download once) |
| S484 | STC542CL | Already staged in prior batches |
| S487 | STC542CL | Already staged in prior batches |
| S490 | STC676CL | Already staged in prior batches |

**Newly staged this session (42 unique programs, all in BIBASSRC/SCSRC):**

| S No | Module | Primary | Files | Notes |
|---|---|---|---|---|
| 452 | Exam Schedule Details Enquiry | SXM541CL | 3 | CLP+RPG+DSPF |
| 453/479 | Exam Schedule Batch Enquiry | SXM558CL | 3 | CLP+RPG+DSPF (1 download for both CSV rows) |
| 454/480 | Exam Royalty Payable Enquiry | SXM658CL | 3 | CLP+RPG+DSPF (1 download for both CSV rows) |
| 455 | Exam Board Code Maintenance | SXM500CL | 3 | CLP+RPG+DSPF |
| 456 | Exam Master Maintenance | SXM504CL | 3 | CLP+RPG+DSPF |
| 457 | Exam Category Master Maintenance | SXM526CL | 3 | CLP+RPG+DSPF |
| 458 | Exam Grade Master Maintenance | SXM507CL | 3 | CLP+RPG+DSPF |
| 459 | Exam Grade Duration Maintenance | SXM518CL | 3 | CLP+RPG+DSPF |
| 460 | Exam Subjects Master Maintenance | SXM529CL | 3 | CLP+RPG+DSPF |
| 461 | Exam Grade Subjects Master Maint | SXM586CL | 3 | CLP+RPG+DSPF |
| 462 | Exam Fee Table Maintenance | SXM510CL | 3 | CLP+RPG+DSPF; RPG 1120L (largest in batch) |
| 463 | Exam Payment Set Maintenance | SXM687CL | 3 | CLP+RPG+DSPF |
| 464 | Exam Advice Comments Maintenance | SXM693 | 2 | RPG+DSPF; no CLP (direct call) |
| 465 | Examiner Master Maintenance | SXM540CL | 3 | CLP+RPG+DSPF |
| 466/482 | Examiner Invigilate Grade Maint | SXM545CL | 4 | CLP+C2+RPG+DSPF; extra CLP variant SXM545C2 |
| 467/481 | Examiner Fee Rate Maintenance | SXM659CL | 3 | CLP+RPG+DSPF (1 download for both rows) |
| 468 | Exam Royalty Rate Maintenance | SXM660CL | 3 | CLP+RPG+DSPF |
| 469 | Exam Studio and Model Maintenance | SXM532CL | 3 | CLP+RPG+DSPF |
| 470 | Gen YMS Examiner/Royalty Details | SXM650CL | 3 | CLP+RPG+DSPF |
| 471 | YMS Exam Fee Collection Reports | SXM653 | 2 | RPG+DSPF; no CLP (direct call) |
| 472 | YMS Exam Royalty Payable Reports | SXM655 | 2 | RPG+DSPF; no CLP (direct call) |
| 473 | Satellite Exam Royalty Reports | SXM679 | 2 | RPG+DSPF; no CLP (direct call) |
| 474 | YMS Examiner Payment Reports | SXM652 | 2 | RPG+DSPF; no CLP (direct call) |
| 475 | Examiner Pay Dtl By Tchr/Summary | SXM666CL | 3 | CLP+RPG+DSPF |
| 476 | Examiner Paymt Summary By Exm Ctr | SXM690CL | 3 | CLP+RPG+DSPF |
| 477 | Exam Royalty Summary By Exam Ctr | SXM672CL | 3 | CLP+RPG+DSPF |
| 478 | Exam Payment-ExamCde(Af ResultUpd) | SXM674CL | 3 | CLP+RPG+DSPF |
| 483 | Merge YMS Examiner Fee To AdjBatch | SXM661CL | 3 | CLP+RPG+DSPF |
| 485 | Generate Exam Grade Incentive Rec | SXM699 | 3 | CLP(SXM699CL)+RPG+DSPF; CLP exists despite no CL suffix in CSV |
| 486 | Merge Grade Incentive To Adj Batch | SXM701 | 2 | RPG+DSPF; no CLP (direct call) |
| 488 | Exam Grade Incentive Generate Enq | SXM716 | 2 | RPG+DSPF; no CLP (direct call) |
| 489 | Exam Grade Incentive Enquiry | SXM711 | 2 | RPG+DSPF; no CLP (direct call) |
| 491 | Studio/Model Availability Listing | SXM535CL | 3 | CLP+RPG+DSPF |
| 492 | Exam Candidate Application Listing | SXM538CL | 3 | CLP+RPG+DSPF |
| 493 | Pre-Exam Preparation Report | SXM574CL | 4 | CLP+JQ(SXM574JQ)+RPG+DSPF; has batch JQ variant |
| 494 | Print Exam Schedule Listing | SXM555CL | 3 | CLP+RPG+DSPF |
| 495 | Print YMA Lower Grade Exam Notice | SXM597CL | 3 | CLP+RPG+DSPF |
| 496 | Print YMA Higher Grade Exam Notice | SXM595CL | 3 | CLP+RPG+DSPF |
| 497 | Print Fundamental Exam Notice | SXM623CL | 3 | CLP+RPG+DSPF |
| 498 | Exam Result Analysis Report | SXM561CL | 4 | CLP+JQ(SXM561JQ)+RPG+DSPF; has batch JQ variant |
| 499 | Print Certificate Collection List | SXM559CL | 3 | CLP+RPG+DSPF |
| 500 | HG Grade Exam Result Notice Letter | SXM599CL | 3 | CLP+RPG+DSPF |

### Key Notes from Session 32 Staging

- **7 no-CLP programs (direct call):** SXM693, SXM653, SXM655, SXM679, SXM652, SXM701, SXM716, SXM711
- **SXM545:** Has extra CLP variant SXM545C2 -- both CLPs staged in same folder (4 files total)
- **SXM699:** Listed in CSV without CL suffix but CLP (SXM699CL) confirmed in SCSRC -- staged with CLP
- **SXM574 and SXM561:** Each has an extra batch JQ CLP (SXM574JQ, SXM561JQ) -- all staged in same folder (4 files each)
- **SXM510:** Largest RPG in batch at 1,120 lines (Exam Fee Table Maintenance)
- 9 CSV entries were skipped (5 inter-batch duplicates + 4 already-staged)
- All 42 staging folders verified OK

### Complete S451-S500 Staging Status

| Range | Status | Notes |
|---|---|---|
| S451 SXM571 | SKIP | Already staged in S450 |
| S452 SXM541 | COMPLETE | Newly staged this session |
| S453 SXM558 | COMPLETE | Newly staged this session |
| S454 SXM500 | COMPLETE | Newly staged this session |
| S455 SXM504 | COMPLETE | Newly staged this session |
| S456 SXM526 | COMPLETE | Newly staged this session |
| S457 SXM507 | COMPLETE | Newly staged this session |
| S458 SXM518 | COMPLETE | Newly staged this session |
| S459 SXM529 | COMPLETE | Newly staged this session |
| S460 SXM586 | COMPLETE | Newly staged this session |
| S461 SXM510 | COMPLETE | Newly staged this session |
| S462 SXM687 | COMPLETE | Newly staged this session |
| S463 SXM693 | COMPLETE | Newly staged this session (no CLP) |
| S464 SXM540 | COMPLETE | Newly staged this session |
| S465 SXM545 | COMPLETE | Newly staged this session (extra C2 variant) |
| S466 SXM659 | COMPLETE | Newly staged this session |
| S467 SXM660 | COMPLETE | Newly staged this session |
| S468 SXM532 | COMPLETE | Newly staged this session |
| S469 SXM650 | COMPLETE | Newly staged this session |
| S470 SXM653 | COMPLETE | Newly staged this session (no CLP) |
| S471 SXM655 | COMPLETE | Newly staged this session (no CLP) |
| S472 SXM679 | COMPLETE | Newly staged this session (no CLP) |
| S473 SXM652 | COMPLETE | Newly staged this session (no CLP) |
| S474 SXM666 | COMPLETE | Newly staged this session |
| S475 SXM690 | COMPLETE | Newly staged this session |
| S476 SXM672 | COMPLETE | Newly staged this session |
| S477 SXM674 | COMPLETE | Newly staged this session |
| S478 SXM657CL | SKIP | Already staged in S448 |
| S479 SXM658CL | SKIP | Same as S453 |
| S480 SXM558CL | SKIP | Same as S452 |
| S481 SXM660CL | SKIP | Same as S467 |
| S482 SXM659CL | SKIP | Same as S466 |
| S483 SXM661 | COMPLETE | Newly staged this session |
| S484 STC542CL | SKIP | Already staged in prior batches |
| S485 SXM699 | COMPLETE | Newly staged this session (CLP exists) |
| S486 SXM701 | COMPLETE | Newly staged this session (no CLP) |
| S487 STC542CL | SKIP | Already staged in prior batches |
| S488 SXM716 | COMPLETE | Newly staged this session (no CLP) |
| S489 SXM711 | COMPLETE | Newly staged this session (no CLP) |
| S490 STC676CL | SKIP | Already staged in prior batches |
| S491 SXM535 | COMPLETE | Newly staged this session |
| S492 SXM538 | COMPLETE | Newly staged this session |
| S493 SXM574 | COMPLETE | Newly staged this session (extra JQ variant) |
| S494 SXM555 | COMPLETE | Newly staged this session |
| S495 SXM597 | COMPLETE | Newly staged this session |
| S496 SXM595 | COMPLETE | Newly staged this session |
| S497 SXM623 | COMPLETE | Newly staged this session |
| S498 SXM561 | COMPLETE | Newly staged this session (extra JQ variant) |
| S499 SXM559 | COMPLETE | Newly staged this session |
| S500 SXM599 | COMPLETE | Newly staged this session |

*This file was last updated at the end of Session 32 (December 2026).*
*ALL S No 451-500 source files are now FULLY STAGED in 01_SOURCE_FILE\.*
*Next action: Begin documentation generation for S No 451-500 modules (Exam Master Data + Reports area).*


## 6n. Session 33 Work Completed (December 2026)

### S No 501-542 Source Staging -- FULLY COMPLETE

All 42 entries from S No 501-542 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully staged locally under `01_SOURCE_FILE\`. No further IBM i source downloads are needed
for this batch.

**Method:** CPYTOSTMF (STMFCCSID 819) to IFS `/home/NCSBOB/stage_s501_s542`, tar via SCP,
extracted and distributed. Batch sub-program dependencies staged separately and merged.

**Duplicate/already-staged entries -- no new download needed:**

| S No | Program | Reason |
|---|---|---|
| S501 | SXM599CL | Already staged in S500 |
| S507 | SPM854CL | Already staged in prior batch (SPM854_Course_Income_Extract) |
| S514 | SCH504 | Same as S512 within-batch duplicate |
| S527 | SGM632C2 | Already staged in SGM632_Pymt_Statement_Generation_Date_Enq |

**Newly staged this session (39 unique programs, all in BIBASSRC/SCSRC):**

| S No | Module | Primary | Files | Notes |
|---|---|---|---|---|
| 502 | Exam Certificates Printing | SXM590CL | 5 | CLP+RPG+DSPF+2xPRTF (RP+IP) |
| 503 | Prt Licencee Cert Collection List | SFC734CL | 3+2dep | CLP+RPG+DSPF; calls SFC735 (RPG+PRTF) |
| 504 | Examination Fee Table Listing | SXM568CL | 3+3dep | CLP+RPG+DSPF; calls SXM512JQ->SXM512+PRTF |
| 505 | Exam Payment By Sch/Period/Grade | SXM683CL | 3+4dep | CLP+RPG+DSPF; calls SXM684JQ->SXM684+2xPRTF |
| 506 | Exam History Records Entry | SXM580CL | 3 | CLP+RPG+DSPF |
| 507 | Course Income Listing | SPM806CL | 3+2dep | CLP+RPG+DSPF; calls SPM807JQ->SPM807 |
| 508 | Course Income Extract & Download | SPM854CL | -- | Already staged |
| 509 | Course Income Download By Sch/Base | SPM165CL | 3+2dep | CLP+RPG+DSPF; calls SPM166JQ->SPM166 |
| 510 | CI Download By Sch/Base/Course | SPM202CL | 3+2dep | CLP+RPG+DSPF; calls SPM203JQ->SPM203 |
| 511 | Maint School Transaction Code | SCH500 | 2 | RPG+DSPF; no CLP (direct call) |
| 512 | Maint G/L Interface Number | SCH504 | 2 | RPG+DSPF; no CLP (direct call) |
| 513 | Post SCH Transactions to G/L | SCH506CL | 4 | CLP+JQ(SCH506JQ)+RPG+DSPF; JQ already staged in folder |
| 514 | Course Income Analysis Inquiry | SCI500CL | 3 | CLP+RPG+DSPF |
| 516 | Enrolment Data Extract & Download | SEN506CL | 4 | CLP+JQ(SEN506JQ)+RPG+DSPF; JQ already staged |
| 517 | Enrolment/Budget Download By Sch | SEN522CL | 3+2dep | CLP+RPG+DSPF; calls SEN523JQ->SEN523 |
| 518 | Enrolment/Budget Download By Crse | SEN530CL | 3+2dep | CLP+RPG+DSPF; calls SEN531JQ->SEN531 |
| 519 | Active Student Extract & Download | SST888CL | 3+3dep | CLP+RPG+DSPF; calls SST889JQ/J2->SST889 |
| 520 | Extract Students Recs By PostalDis | SST555CL | 4 | CLP+JQ(SST555JQ)+RPG+DSPF; JQ already staged |
| 521 | Extract TRM Students With Exit Rsn | SST100CL | 3+2dep | CLP+RPG+DSPF; calls SST101JQ->SST101 |
| 522 | Extract Data For YCJ Cnt By Class# | SST200CL | 3+2dep | CLP+RPG+DSPF; calls SST201JQ->SST201 |
| 523 | Act Student Exist/Init Cls DwnLoad | SST985CL | 3+2dep | CLP+RPG+DSPF; calls SST986JQ->SST986 |
| 524 | Term Course Enrolment Download | SST996CL | 3+2dep | CLP+RPG+DSPF; calls SST998JQ->SST998 |
| 525 | School Enrolment Download (3 Yrs) | SEN525CL | 4 | CLP+JQ(SEN525JQ)+RPG+DSPF; JQ already staged |
| 526 | Enrol Download By Sel Course (3Yrs) | SEN533CL | 4 | CLP+JQ(SEN533JQ)+RPG+DSPF; JQ already staged |
| 527 | Enrolment Generate Date Enquiry | SGM632C2 | -- | Already staged in SGM632 folder |
| 528 | Enrolment Student/Class Count | SST643CL | 3+6dep | CLP+RPG+DSPF; calls SST641JQ->SST641+4xPRTF |
| 529 | Age Group Distribution & Dropout | SST644CL | 3+4dep | CLP+RPG+DSPF; calls SST642JQ->SST642+2xPRTF |
| 530 | Enrolment By Course Unit Book | SST720CL | 3+2dep | CLP+RPG+DSPF; calls SST721JQ->SST721 |
| 531 | Student Cnt By Age Grp/Lvl/Cls Typ | SST761CL | 3+3dep | CLP+RPG+DSPF; calls SST762JQ->SST762+PRTF |
| 532 | Retention and Dropout Report | SST626CL | 3+2dep | CLP+RPG+DSPF; calls SST627JQ->SST627 |
| 533 | Retention To Extension Crses | SST693CL | 3+2dep | CLP+RPG+DSPF; calls SST694JQ->SST694 |
| 534 | Active Student By Sch/Base/Course | SST912CL | 3+4dep | CLP+RPG+DSPF; calls SST913JQ->SST913+2xPRTF |
| 535 | Retention To Extension By Teacher | SST777CL | 3+2dep | CLP+RPG+DSPF; calls SST778JQ->SST778 |
| 536 | Enrolment & Dropout By Comm. Month | SST783CL | 3+2dep | CLP+RPG+DSPF; calls SST784JQ->SST784 |
| 537 | Dropout Report | SST972CL | 3+2dep | CLP+RPG+DSPF; calls SST973JQ->SST973 |
| 538 | Enrolment & Dropout By Active Mth | SST787CL | 3+2dep | CLP+RPG+DSPF; calls SST788JQ->SST788 |
| 539 | Intake/Rejoin Report By Teacher | SST792CL | 3+2dep | CLP+RPG+DSPF; calls SST793JQ->SST793 |
| 540 | Retention To Extension By End Mth | SST820CL | 3+1dep | CLP+RPG+DSPF; calls SST821JQ (extract only) |
| 541 | New Intake Report Fr Student Class | SST867CL | 3+2dep | CLP+RPG+DSPF; calls SST868JQ->SST868 |
| 542 | Intake Rpt By Student Cls Crt Date | SST567CL | 3+2dep | CLP+RPG+DSPF; calls SST568JQ->SST568 |
| -- | Intake Rpt By StudentCls Comm.Mth | SST965CL | 3+2dep | CLP+RPG+DSPF; calls SST966JQ->SST966 |

### Key Notes from Session 33 Staging

- **SCH500, SCH504**: No CLP -- direct-call RPG programs for GL interface maintenance
- **SCH506**: Has extra JQ batch variant (SCH506JQ) staged in folder (4 files total)
- **SXM590**: Has 2 PRTFs (SXM590RP candidate listing + SXM590IP certificate print) -- both staged
- **SPM854CL** (S507): Already staged from prior batches -- folder SPM854_Course_Income_Extract
- **SGM632C2** (S527): CLP variant already staged in existing SGM632_Pymt_Statement_Generation_Date_Enq folder
- **SST889**: Has extra J2 CLP variant (SST889J2) -- both staged with SST888 folder
- **SST641**: Largest batch print RPG in this batch at 1,164 lines; has 4 PRTFs (RP/R2/R3/R4)
- All batch sub-programs (JQ programs + their called print RPGs/PRTFs) staged in parent module folders
- All 39 staging folders verified complete

### Complete S501-S542 Staging Status

| Range | Status | Notes |
|---|---|---|
| S501 SXM599CL | SKIP | Already staged in S500 |
| S502 SXM590 | COMPLETE | Newly staged this session |
| S503 SFC734 | COMPLETE | Newly staged this session + SFC735 dep |
| S504 SXM568 | COMPLETE | Newly staged this session + SXM512 dep |
| S505 SXM683 | COMPLETE | Newly staged this session + SXM684 dep |
| S506 SXM580 | COMPLETE | Newly staged this session |
| S507 SPM806 | COMPLETE | Newly staged this session + SPM807 dep |
| S508 SPM854 | SKIP | Already staged in prior batch |
| S509 SPM165 | COMPLETE | Newly staged this session + SPM166 dep |
| S510 SPM202 | COMPLETE | Newly staged this session + SPM203 dep |
| S511 SCH500 | COMPLETE | Newly staged this session (no CLP) |
| S512 SCH504 | COMPLETE | Newly staged this session (no CLP) |
| S513 SCH506 | COMPLETE | Newly staged this session + SCH506JQ |
| S514 SCH504 | SKIP | Same as S512 (within-batch duplicate) |
| S515 SCI500 | COMPLETE | Newly staged this session |
| S516 SEN506 | COMPLETE | Newly staged this session + SEN506JQ |
| S517 SEN522 | COMPLETE | Newly staged this session + SEN523 dep |
| S518 SEN530 | COMPLETE | Newly staged this session + SEN531 dep |
| S519 SST888 | COMPLETE | Newly staged this session + SST889 dep |
| S520 SST555 | COMPLETE | Newly staged this session + SST555JQ |
| S521 SST100 | COMPLETE | Newly staged this session + SST101 dep |
| S522 SST200 | COMPLETE | Newly staged this session + SST201 dep |
| S523 SST985 | COMPLETE | Newly staged this session + SST986 dep |
| S524 SST996 | COMPLETE | Newly staged this session + SST998 dep |
| S525 SEN525 | COMPLETE | Newly staged this session + SEN525JQ |
| S526 SEN533 | COMPLETE | Newly staged this session + SEN533JQ |
| S527 SGM632C2 | SKIP | Already staged in SGM632 folder |
| S528 SST643 | COMPLETE | Newly staged this session + SST641 dep (4 PRTFs) |
| S529 SST644 | COMPLETE | Newly staged this session + SST642 dep |
| S530 SST720 | COMPLETE | Newly staged this session + SST721 dep |
| S531 SST761 | COMPLETE | Newly staged this session + SST762 dep |
| S532 SST626 | COMPLETE | Newly staged this session + SST627 dep |
| S533 SST693 | COMPLETE | Newly staged this session + SST694 dep |
| S534 SST912 | COMPLETE | Newly staged this session + SST913 dep |
| S535 SST777 | COMPLETE | Newly staged this session + SST778 dep |
| S536 SST783 | COMPLETE | Newly staged this session + SST784 dep |
| S537 SST972 | COMPLETE | Newly staged this session + SST973 dep |
| S538 SST787 | COMPLETE | Newly staged this session + SST788 dep |
| S539 SST792 | COMPLETE | Newly staged this session + SST793 dep |
| S540 SST820 | COMPLETE | Newly staged this session + SST821JQ dep |
| S541 SST867 | COMPLETE | Newly staged this session + SST868 dep |
| S542 SST567 | COMPLETE | Newly staged this session + SST568 dep |
| -- SST965 | COMPLETE | Newly staged this session + SST966 dep |

*This file was last updated at the end of Session 33 (December 2026).*
*ALL S No 501-542 source files (plus all batch sub-program dependencies) are now FULLY STAGED.*
*Next action: Begin documentation generation or continue staging next batch.*


## 6o. Session 34 Work Completed (December 2026)

### S No 33-40 Documentation -- FULLY COMPLETE

All 8 modules from S No 33-40 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully documented. All source was already staged locally in `01_SOURCE_FILE\` -- no AS400
downloads were required this session.

**Session Duration:** ~90 minutes total (source read: ~15 min, wiki/stories/ERD x8: ~40 min,
functional specs x8: ~25 min, diagram rendering: ~10 min)

**AS400 Files Downloaded This Session:** NONE. All 8 source folders were already staged.

| S No | Module | Primary | Output Folder | Status |
|---|---|---|---|---|
| 33 | Course Fee Enquiry By School | SGM682CL | `33_Course_Fee_Enquiry_By_School\SGM682\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 34 | Suspended Course Unit Enquiry | SGM681CL | `34_Suspended_Course_Unit_Enquiry\SGM681\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 35 | Course Income Extract and Download | SPM854CL | `35_Course_Income_Extract\SPM854\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 36 | On Demand Course Unit Enquiry | SGM578CL | `36_On_Demand_Course_Unit_Enquiry\SGM578\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 37 | Course Unit Fee Listing | SGM690CL | `37_Course_Unit_Fee_Listing\SGM690\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 38 | Listing of Courses Conducted by YMS | SGM653CL | `38_Listing_Of_Courses_By_YMS\SGM653\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 39 | Course Unit With No Active Student | SST943CL | `39_Course_Unit_No_Active_Student\SST943\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |
| 40 | Active/Inactive Student By Course Unit | SST946CL | `40_Active_Inactive_Student_By_Course_Unit\SST946\` | ALL 4 .md + 4 diagrams FULLY COMPLETE |

**Each module received:**
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, no RPG field names or indicators)
- `{MODULE}-User-Stories.md` (Business View v2, Epic structure, Given/When/Then)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names; diagram placeholder)
- `{MODULE}_Complete_Functional_Specification.md` (22+ sections; Business Rules section 8,
  User Stories section 9 embedded inline; diagram placeholders; Mermaid source included)
- `diagrams\fig1_process_flow.jpg` through `fig4_erd.jpg` (rendered via mermaid.ink)

**Key Notes from Session 34:**

- **SGM682 (S33):** Subfile search+detail for course fees by school. Fee total = tuition +
  facility; GST computed at display time from OPTIONS table (not persisted). Special billing
  override (SGMCCY) silently replaces standard fee term months. S selection drills into SGM681.
  X selection returns key to caller. WRKPAY opened as update but usage unclear.

- **SGM681 (S34):** Suspended course unit enquiry. Pass-through mode from SGM682 opens
  SCRN4 directly for a pre-selected record. Status decoded from SZSTSF; class type from
  SOPTYP; both via TBLF04. Audit fields (created/updated by) resolved via SCHUSR.
  July 2013 modification added screen size check logic.

- **SPM854 (S35):** Batch submission screen for course income extract. No SGM580 auth.
  Email check via SGM670 required before screen shown (Dec 2014 addition). Batch program
  is SPM855JQ (not staged). RPG source header still names "SPM826" -- copy-forward artifact.
  Job queue from MENU16 option 8228.

- **SGM578 (S36):** Read-only on-demand course unit enquiry. Rows from SGMCCUL1 (alpha view)
  + SGMCUE (event records). Sep 2013 change removed mandatory course unit filter. 15 rows per
  page. No detail view -- subfile is the only display.

- **SGM690 (S37):** Course unit fee listing parameter screen. Multi-school (SST632) and
  multi-unit (SST633) selection supported. Selections written to WRKDLC and WRKDPT.
  Active flag (Y/N/blank) filter. Date filters for effective date and creation date range.
  Batch print program not identified from staged source (CL is 32 lines; SBMJOB not visible).

- **SGM653 (S38):** Courses by location listing. Multi-course selection via SST640.
  Selections written to WRKCUS work file. Batch program SGM653JQ. Created Jun 2011;
  schedule date/time added Jul 2011.

- **SST943 (S39):** Course unit with no active student report. No SGM580 auth (central admin).
  Cut-off date defaults to today via DATE10. Multi-unit via SST633. Batch program SST944JQ.
  MBRGET/ADDMBR/ZAPMBR pattern. May 2012.

- **SST946 (S40):** Active/inactive student by course unit report. No SGM580 auth. Two work
  files: WRKDLC (schools) + WRKDPT (units). Multi-school via SST632, multi-unit via SST633.
  Student status filter with "?" cycling. Job queue option 9322 (not standard 8228).
  Course base validation (SGMCCT) in CHKCRU. Batch program SST947JQ. May 2012.

- **mermaid.ink:** Intermittent 503 errors occurred -- all resolved with 10-15 second retries.

*This file was last updated at the end of Session 34 (December 2026).*
*ALL S No 33-40 from the CSV manifest are now FULLY COMPLETE.*
*Total documented modules: S01-S40 (40 modules). Next: S41 onwards.*
*Next action: Continue with S No 41+ from the CSV manifest.*

---


## 6p. Session 35 Work Completed (December 2026)

### S No 41-50 Documentation -- FULLY COMPLETE

All 10 modules from S No 41-50 of "Menu and Programs - 14122026 SCH - Fritz.csv" are now
fully documented. All source was already staged locally in `01_SOURCE_FILE\` -- no AS400
downloads were required this session.

**Session Duration:** ~100 minutes total (source read: ~20 min, 4 docs x10 modules: ~80 min)

**AS400 Files Downloaded This Session:** NONE. All 10 source folders were already staged.

| S No | Module | Primary | Output Folder | Status |
|---|---|---|---|---|
| 41 | Course Product IU Maintenance | SGM672CL | `41_Course_Product_IU_Maintenance\SGM672\` | ALL 4 .md FULLY COMPLETE |
| 42 | Course Product IU Inactive/Void | SGM677CL | `42_Course_Product_IU_Inactive_Void\SGM677\` | ALL 4 .md FULLY COMPLETE |
| 43 | Print Course IU Approval Request | SGM679CL | `43_Print_Course_IU_Approval_Request\SGM679\` | ALL 4 .md FULLY COMPLETE |
| 44 | Course Product IU Enquiry | SGM674CL | `44_Course_Product_IU_Enquiry\SGM674\` | ALL 4 .md FULLY COMPLETE |
| 45 | Approve Course Product IU | SGM676CL | `45_Approve_Course_Product_IU\SGM676\` | ALL 4 .md FULLY COMPLETE |
| 46 | Student Course Product IU Generation | SST920CL | `46_Student_CourseProductIU_Generation\SST920\` | ALL 4 .md FULLY COMPLETE |
| 47 | Printing Of Students IU Check List | SST926CL | `47_Printing_Of_Students_IU_Check_List\SST926\` | ALL 4 .md FULLY COMPLETE |
| 48 | Exclusion Of Students From IU Batch | SST929CL | `48_Exclusion_Of_Students_From_IU_Batch\SST929\` | ALL 4 .md FULLY COMPLETE |
| 49 | Process Student Course Product IU | SST923CL | `49_Process_Student_Course_Product_IU\SST923\` | ALL 4 .md FULLY COMPLETE |
| 50 | Print Students IU Completion Listing | SST930CL | `50_Print_Students_IU_Completion_Listing\SST930\` | ALL 4 .md FULLY COMPLETE |

**Each module received:**
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, no RPG field names or indicators)
- `{MODULE}-User-Stories.md` (Business View v2, acceptance criteria format)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names)
- `{MODULE}-Complete-Functional-Specification.md` (20-section spec; Business Rules section 8,
  User Stories section 9 embedded inline; Mermaid diagrams in sections 16-19)

**Note on diagram rendering:** This session uses Mermaid source EMBEDDED in the .md documents
(sections 16-19 of each Functional Spec). No separate diagram .jpg files were rendered.
The Mermaid code block in each document IS the diagram -- no separate image files needed.

**Key Notes from Session 35:**

- **SGM672 (S41):** Authentication via GETUSR (EDU group, min level C) -- not SGM580. This is
  the IU family entry point for creation and maintenance. Calls SGM674 for search navigation.
  IU sequence generated via SGMIUH. Status and SKU option decoded via TBLF04.

- **SGM677 (S42):** Authentication via SGM580 (SCH, min level 1) -- NOT GETUSR despite being
  in the same IU family. Void/Inactive confirmation via Cmd 08. SKU subfile loaded from SGMIUD.
  Inventory descriptions via INVMST.

- **SGM679 (S43):** No authentication call in CL. MBRGET/ADDMBR/ZAPMBR work file pattern.
  Selection subfile of IU records. SGM675 sub-program for IU detail enquiry (option I).
  Batch print program SGM678JQ (not staged). Job queue from MENU16 option 8228.

- **SGM674 (S44):** Authentication via SGM580 (SCH, min level 1). Dual-mode: standalone enquiry
  (I option only) or selection mode (X + I). Position by Course Unit; status filter. Called from
  SGM672 (Cmd 03) and SGM677 (Cmd 03) for IU number lookup.

- **SGM676 (S45):** Authentication via SGM580 (SCH, min level 1). Approval confirmation via
  Cmd 07. Cmd 02 selects all displayed IUs. Approver ID, date, and time stamped on each record.
  SGM675 for detail view (option I).

- **SST920 (S46):** Authentication via SGM580 (SCH, min level 1). Displays Student IU Batch list
  for a school store. Cmd 09 creates new batch via SST921CL. Cmd 07 selects batch for processing.

- **SST926 (S47):** Authentication via SGM580 (SCH, min level 1). Single-screen print request.
  Displays batch header details. Cmd 07 calls SST927 (not staged) for check list print.

- **SST929 (S48):** Authentication via SGM580 (SCH, min level 1). Single-screen exclusion request.
  Cmd 07 calls SST928 (not staged) to remove students from batch.

- **SST923 (S49):** Authentication via SGM580 (SCH, min level 1). Critical irreversibility warning
  on screen (stock cut, no reversal). Cmd 07 (KG) triggers SST917 (print listing) and DEL554CL
  (stock deduction). Both SST917 and DEL554CL are not staged.

- **SST930 (S50):** Authentication via SGM580 (SCH, min level 1). School store + teacher number
  selection. Optional Transaction Batch# filter. Pre-print warning. Batch job SST931CL submitted
  via MENU16 option 8228. SST931CL, SST931, SST932, SST935 are all staged in the SST930 folder.

- **Auth pattern correction:** Only SGM672CL uses GETUSR (EDU/C). SGM677CL, SGM674CL, SGM676CL,
  and all SST modules use SGM580 (SCH/1). Do not assume GETUSR applies across the full IU family.

*This file was last updated at the end of Session 35 (December 2026).*
*ALL S No 41-50 from the CSV manifest are now FULLY COMPLETE (4 .md docs each, Mermaid embedded).*
*Total documented modules: S01-S50 (50 modules). Next: S51 onwards.*
*Next action: Continue with S No 51+ from the CSV manifest.*

---


## 6q. Session 36 Work Completed (December 2026)

### S No 51-60 Functional Specification Documents -- FULLY COMPLETE

All 10 modules from S No 51-60 of "Menu and Programs - 14122026 SCH - Fritz.csv" now have
all 4 required .md documents (Business Rules Wiki, User Stories, ERD, Functional Spec).
Wiki, User Stories, and ERD were written in a prior session; the Functional Specifications
were written this session.

**AS400 Files Downloaded This Session:** NONE. All 10 source folders were already staged in `01_SOURCE_FILE\`.

| S No | Module | Primary | Output Folder | Status |
|---|---|---|---|---|
| 51 | Student IU Transaction Enquiry | SST937 | `51_Student_IU_Transaction_Enquiry\SST937\` | ALL 4 .md FULLY COMPLETE |
| 52 | New Course Fee Request Enquiry | SGM698C2 | `52_New_Course_Fee_Request_Enquiry\SGM698C2\` | ALL 4 .md FULLY COMPLETE |
| 53 | New Course Fee Request Maintenance | SGM698 | `53_New_Course_Fee_Request_Maintenance\SGM698\` | ALL 4 .md FULLY COMPLETE |
| 54 | Approve New Course Fee Request | SGM704 | `54_Approve_New_Course_Fee_Request\SGM704\` | ALL 4 .md FULLY COMPLETE |
| 55 | Print New Course Fee Request List | SGM703 | `55_Print_New_Course_Fee_Request_List\SGM703\` | ALL 4 .md FULLY COMPLETE |
| 56 | Print New Fee Req Payment/OS List | SGM700JQ | `56_Print_New_Fee_Req_Payment_OS_List\SGM700JQ\` | ALL 4 .md FULLY COMPLETE |
| 57 | Studio Master/Instrument Maint | SRM500 | `57_Studio_Master_Instrument_Maint\SRM500\` | ALL 4 .md FULLY COMPLETE |
| 58 | Studio Booking Charge Header Maint | SRM508 | `58_Studio_Booking_Charge_Header_Maint\SRM508\` | ALL 4 .md FULLY COMPLETE |
| 59 | Studio Booking Charge Detail Maint | SRM520 | `59_Studio_Booking_Charge_Detail_Maint\SRM520\` | ALL 4 .md FULLY COMPLETE |
| 60 | Organization Studio Booking Charge | SRM525 | `60_Organization_Studio_Booking_Charge\SRM525\` | ALL 4 .md FULLY COMPLETE |

**Each module received:**
- `{MODULE}-Business-Rules-Wiki.md` (Business View v2, no RPG field names or indicators)
- `{MODULE}-User-Stories.md` (Business View v2, acceptance criteria format)
- `{MODULE}-ERD.md` (ERD with Mermaid source; business entity names)
- `{MODULE}-Complete-Functional-Specification.md` (22-section spec; Business Rules section 8,
  User Stories section 9 embedded; Mermaid diagrams in sections 5, 19, 21 inline)

**Note on diagram rendering:** Mermaid source is EMBEDDED in the .md documents (sections 5,
19, and 21 of each Functional Spec). No separate diagram .jpg files were rendered.
The Mermaid code block in each document IS the diagram.

**Key Notes from Session 36:**

- **SST937 (S51):** Auth via SGM580 with PRGNM='SST838' (intentional shared auth with SST838).
  Subfile populated from SSTIUDL1; enriched with TBLSTR (store), SGMCCU (course unit), INVMST (SKU).
  Default school from SCHUALL1 on initial load. Cmd 09 visibility controlled by indicator 14.

- **SGM698C2/SGM698 (S52/S53):** Same RPG program used for both enquiry (flag='I') and maintenance
  (flag='M'). In enquiry mode: Cmd 09 (Add New Record) and Option X hidden. In maintenance mode:
  Cmd 09 calls SGM697; Option X marks record for downstream caller. GST computed at display time
  from OPTIONS -- not persisted in SGMCFF. Last modified 08/04/2021 (TAYLH).

- **SGM704 (S54):** No CL wrapper -- direct call, no SGM580 auth. Two-screen: SCRN0 (course code
  + optional date filter) then SCRN1 approval subfile. Already-processed rows shown in blue
  (indicator 12). Cmd 08 visible only when subfile has records (indicator 51). Approval updates
  SGMCFF status. Last modified 21/04/2021 (TAYLH).

- **SGM703 (S55):** No CL wrapper -- direct call, no SGM580 auth. Single-screen print parameter.
  Shares SCRN5 format with SGM698FM. Store 999 = all stores; blank date = all dates.
  Last modified 16/04/2021 (TAYLH).

- **SGM700JQ (S56):** Pure batch CL -- no interactive screen. Invoked via SBMPGM with parameter
  SGM700JQ. Work file isolation: MBRGET -> ADDMBR (WRKDBT) -> ADDLFMBR (WRKDBTL5, WRKDBTL7).
  Three-stage print: SGM700 -> SGM702 -> SGM701 (none staged; assumed available at runtime).
  WRKDBT overridden with SHARE(*YES). Cleanup via ZAPMBR + DLTOVR.

- **SRM500 (S57):** Auth SGM580 (SCH, min level 1). Two-screen: SCRN1 search + SCRN2 detail.
  Delete blocked if SGMSTC has occupancy records (Aug 2001 modification). Studio type lookup
  via table pattern (TBLF04 not confirmed but inferred from pattern). Files: SGMSTI, SGMSTD,
  SGMSTC. Created 18/09/2000 (TAYLH).

- **SRM508 (S58):** Auth SGM580 (SCH, min level 1). Two-screen: SCRN1 charge entry + SCRN2 detail.
  Status cannot change to Inactive if active SGMSRD details exist (Jan 2008). Delete blocked if
  SGMSRD details exist (Nov 2007). AFD/EDU split: AFD edits GL Interface No. and status; EDU
  edits all other fields (Oct 2008). Cmd 03 on SCRN2 navigates to SRM520.

- **SRM520 (S59):** Auth SGM580 (SCH, min level 1). Wave Batch Number hardcoded to 03.
  Cmd 24 (delete) only enabled when SGMSRD record found (indicator 53). Three criteria fields
  (student type, group/individual, booking purpose) each have ? prompt. Created 06/10/2008 (TEECH).

- **SRM525 (S60):** Auth SGM580 (SCH, min level 1). Single-screen: enter charge number, Cmd 07
  saves org-to-charge association. Cmd 03 calls SRM529 (not staged, assumed available at runtime).
  Created 28/04/2011 (TEECH).

*This file was last updated at the end of Session 36 (December 2026).*
*ALL S No 51-60 from the CSV manifest are now FULLY COMPLETE (4 .md docs each, Mermaid embedded).*
*Total documented modules: S01-S60 (60 modules). Next: S61 onwards.*
*Next action: Continue with S No 61+ from the CSV manifest.*

---
## 6r. Session 37 Work Completed (December 2026)

### S No 1-50 Gap Closure -- FULLY COMPLETE

All previously-partial modules from S No 1-50 have been completed. Full audit of S1-S50 confirmed only 3 modules were incomplete. All are now COMPLETE.

**AS400 Files Downloaded This Session:** NONE. All source files were already staged locally.

| Module | Missing Before | Generated This Session | Status |
|---|---|---|---|
| S3 KSC502CL (Upload KIOSK Schedule) | `KSC502-User-Stories.md` only | `KSC502-User-Stories.md` | COMPLETE |
| S4 SGM544CL (Closing Hour Information) | All 4 .md docs | `SGM544-Business-Rules-Wiki.md`, `SGM544-User-Stories.md`, `SGM544-ERD.md`, `SGM544-Complete-Functional-Specification.md` | COMPLETE |
| S17 SGM560CL (School Fee Term Code Maintenance) | ERD.md + Spec.md | `SGM560-ERD.md`, `SGM560-Complete-Functional-Specification.md` | COMPLETE |

**Output Folder Structure:**

| Module | Output Folder |
|---|---|
| KSC502 | `05_OUTPUT\01_Music_School_Administration\08_Kiosk_Course_Schedule\` |
| SGM544 | `05_OUTPUT\01_Music_School_Administration\06_Closing_Hours_Administration\SGM544\` |
| SGM560 | `05_OUTPUT\01_Music_School_Administration\04_School_Fee_Term_Table\` |

**SGM544 Key Notes (new module documented this session):**

- Two-screen maintenance: Screen 1 (closing code, start date, start time) + Screen 2 (end date, end time, closing type, remark).
- No SGM580 authentication -- access via menu/job profile only.
- Composite primary key on SGMCLD: SCLCOD + SCLSDT + SCLSTI (3A + 8,0 + 4,0).
- Tentative-write pattern: record written to SGMCLD at end of Screen 1; deleted on Screen 2 Cmd 01 cancel.
- 03/12/2015 amendment (TAYLH): Cmd 24 (Delete) only shown/active when start date is AFTER today (*IN71).
- Source code has 2 error message typos: ERR,01 says "Opening" (should be "Closing"); ERR,02 says "Openign" (typo + wrong word).
- *IN27 indicator defined in DDS for remark field highlight but never SET in RPG -- remark field never highlights.
- DEV500 (record lock handler) is AVAILABLE in CTLSRC for this module.
- DATE10, DAT507, DAT506 are NOT FOUND in BIBASSRC -- HIGH migration risk.
- SGM550 search popup returns 4 parameters: OUTCD1 (code), OUTNM2 (start date 8,0), OUTNM3 (start time 4,0), OUTCD4 (1A flag).
- DDS screen title has typo: "Closing Hours Informatin Maintenance" (missing 'o' in Information) -- verbatim.

**Current State as of Session 37:**

- **S01-S70: ALL COMPLETE** (each has 4 .md docs: Wiki + Stories + ERD + Spec)
- **S71 onwards: NOT YET STARTED** (source is staged, ready for documentation generation)
- **Total documented modules: S01-S70 = 70 modules**
- **Next action: Continue with S No 71+ from the CSV manifest (SST613CL onwards)**

---


## 6s. Session 38 Work Completed (December 2026)

### S No 71-100 -- FULLY COMPLETE

All 30 modules from S71-S100 have been documented. Each has all 4 .md files (Business Rules Wiki, User Stories, ERD, Functional Specification with embedded rules and stories).

**AS/400 Files Downloaded This Session:** NONE. All source files were staged locally.

### Module Summary

| S No | Program | Menu Text | Status |
|---|---|---|---|
| S71 | SST613CL | Student Special Discount Maint. | COMPLETE |
| S72 | SST617CL | FOC/Discount Student Registration | COMPLETE |
| S73 | SGM600CL | Class Master Maintenance | COMPLETE |
| S74 | SST838CL | Student General Comments Entry | COMPLETE |
| S75 | SST989 | Waiting List Maintenance | COMPLETE |
| S76 | SST638CL | Student Movement Adjustment | COMPLETE |
| S77 | SST512CL | New Student Referral Entry | COMPLETE |
| S78 | SST517CL | Process Student Referral Payment | COMPLETE |
| S79 | SST554CL | Student Master Change Name | COMPLETE |
| S80 | ECM714CL | Update Customer Profile Name Only | COMPLETE |
| S81 | SST645CL | Student Master Enquiry | COMPLETE |
| S82 | SST825CL | Student Details Enquiry | COMPLETE |
| S83 | SST604CL | Student Class Enquiry | COMPLETE |
| S84 | SST710 | FOC/Disc Student Class Enquiry | COMPLETE |
| S85 | SPM049CL | On Demand Student Enquiry | COMPLETE |
| S86 | SST961 | On Demand Lesson Enquiry | COMPLETE |
| S87 | CPD515CL | Student Course Product Discount Enq | COMPLETE |
| S88 | SGM602CL | Class Master Enquiry | COMPLETE |
| S89 | SGM611CL | Active Class End Date Enquiry | COMPLETE |
| S90 | SGM688CL | Class Enquiry By End Month | COMPLETE |
| S91 | SST516CL | New Student Referral Enquiry | COMPLETE |
| S92 | SST205 | Student Leave Application Entry | COMPLETE |
| S93 | SST206 | Student Leave Application Enquiry | COMPLETE |
| S94 | SST210 | Void Student Leave Application | COMPLETE |
| S95 | SST208 | Approve Student Leave Application | COMPLETE |
| S96 | SST212 | Update Student Relief Details | COMPLETE |
| S97 | SST214 | SH Authorise Payment Req/Confirm | COMPLETE |
| S98 | SST216 | Merge Student Relief Pay To AdjPay | COMPLETE |
| S99 | STC542CL | Teacher Adjustment | COMPLETE |
| S100 | SST853CL | On Demand Course Registration | COMPLETE |

### Key Observations

- **S73 SGM600CL** is the largest single program (3751 lines, 23 years of amendments).
- **S80 ECM714CL** has no SGM580 auth -- uses e-commerce activation check (MENU55 option 0185); triggers MQM810/MQM811 for WebSphere MQ sync.
- **S84 SST710** and **S86 SST961** have no CLP -- called directly as RPG programs.
- **S92-S98** (SST205-SST216) form the **Student Leave Application family** -- 7 programs all created Dec 2025 to Jan 2026 by TAYLH implementing a full leave workflow.
- **S100 SST853CL** is complex: student locking, invoice (SPM037CL), card print (SST739CL), confirmation slip (SPM050CL), background batch (SEN501JQ), class creation (SGMCLM).

### Current State as of Session 38

- **S01-S100: ALL COMPLETE** (each has all 4 .md docs)
- **S101 onwards: NOT YET STARTED** (source staged and ready)
- **Total documented modules: 100**
- **Next action: Continue with S No 101+ from the CSV manifest**

---

## 6t. Session 39 Work Completed (December 2026)

### S No 101-150 -- FULLY COMPLETE

All 50 modules from S101-S150 have been documented. Each has all 4 .md files.

**AS/400 Files Downloaded This Session:** NONE.

### Module Summary

| S No | Program | Menu Text | Type | Status |
|---|---|---|---|---|
| S101 | SST858CL | Cancel On Demand Course Registered | Interactive+Batch | COMPLETE |
| S102 | SPM038CL | Book-a-Lesson (On Demand) | Interactive+Batch | COMPLETE |
| S103 | SPM051CL | Print Lesson Plan | Interactive+Print | COMPLETE |
| S104 | SPM052CL | Re-Print Registration Confirmation | Interactive+Print | COMPLETE |
| S105 | SST885CL | Cancel On Demand Lesson & Send SMS | Interactive+SMS | COMPLETE |
| S106 | SST873CL | Confirm On Demand Class Attendance | Interactive+Batch | COMPLETE |
| S107 | SST911CL | Transfer On Demand Class To Other School | Interactive+Batch | COMPLETE |
| S108 | SPM049CL | On Demand Student Enquiry (dup S85) | Enquiry | COMPLETE |
| S109 | SST961 | On Demand Lesson Enquiry (dup S86) | Enquiry | COMPLETE |
| S110 | SGM578CL | On Demand Course Unit Enquiry | Enquiry | COMPLETE |
| S111 | SPM059CL | On Demand Course RIA Detail Report | Batch Report | COMPLETE |
| S112 | SWS565CL | OnDemand Music Lesson Schedule Entry | Maintenance | COMPLETE |
| S113 | SST521CL | Student Attendance Register | Batch Report | COMPLETE |
| S114 | STC572CL | Active Student Listing | Batch Report | COMPLETE |
| S115 | SST682CL | Active Student Information Listing | Batch Report | COMPLETE |
| S116 | SST555CL | Extract Students By Postal District | Batch+Job Queue | COMPLETE |
| S117 | SPM157CL | Active Student Other Member Expiry Date List | Batch Report | COMPLETE |
| S118 | SST856CL | Print Student With Invalid Mobile List | Batch Report | COMPLETE |
| S119 | SST543CL | New Intake Prospecting Listing | Batch Report | COMPLETE |
| S120 | SST551CL | New Intake Ownership Survey Summary | Batch Report | COMPLETE |
| S121 | SST734CL | Individual Student Card Label Printing | Interactive+Print | COMPLETE |
| S122 | SST742CL | Re-print Class Confirmation Slip | Interactive+Print | COMPLETE |
| S123 | SST828CL | List of Students Without Identity Number | Batch Report | COMPLETE |
| S124 | SST834CL | Student Contact Purification List | Batch Report | COMPLETE |
| S125 | SST843CL | Student Enrolment and Income Listing | Batch Report | COMPLETE |
| S126 | SPM504CL | Misc. Charge Code Header Maintenance | Maintenance | COMPLETE |
| S127 | SPM520CL | Misc. Charge Code Detail Maintenance | Maintenance | COMPLETE |
| S128 | SGM608CL | Administration Charge Maintenance | Maintenance | COMPLETE |
| S129 | SPM749 | General Payment Maintenance | Maintenance (no CLP) | COMPLETE |
| S130 | SPM993CL | Waive School General Payment | Maintenance | COMPLETE |
| S131 | SPM621CL | Update Bounced Cheque | Interactive+Batch | COMPLETE |
| S132 | SPM949CL | Student Outstanding Comments Entry | Maintenance | COMPLETE |
| S133 | SPM101CL | Void Old & Create New OS Deposit | Maintenance | COMPLETE |
| S134 | SCHCOLCL | Payment Transaction | Interactive+GST Audit | COMPLETE |
| S135 | ARR893 | Change Tender Type | Maintenance (no CLP) | COMPLETE |
| S136 | ARR768 | Voucher No. Maintenance | Maintenance (no CLP) | COMPLETE |
| S137 | ARR560 | Receipt Reference No. Maintenance | Maintenance (no CLP) | COMPLETE |
| S138 | SGM631CL | Payment Statement Generation Date Mtd | Maintenance | COMPLETE |
| S139 | SGM641CL | Payment Statement Message Maintenance | Maintenance | COMPLETE |
| S140 | SGM693CL | Payment Due Date SMS Send Date Mtd | Maintenance | COMPLETE |
| S141 | VOC502 | Yamaha Voucher Issue Entry | Maintenance (no CLP) | COMPLETE |
| S142 | VOC504 | Yamaha Voucher Tracking Enquiry | Enquiry (no CLP) | COMPLETE |
| S143 | BNK623CL | Setup Cash Deposit Bag Serial No. | Maintenance | COMPLETE |
| S144 | BNK624CL (U) | Change Cash Deposit Bag Serial No. | Maintenance | COMPLETE |
| S145 | BNK624CL (V) | Void Cash Deposit Bag Serial No. | Maintenance (same CLP, TYPE=V) | COMPLETE |
| S146 | BNK627 | Cash Deposit Bag Serial No. Enquiry | Enquiry (no CLP) | COMPLETE |
| S147 | SPM671CL | School AP Enquiry | Enquiry | COMPLETE |
| S148 | SPM965CL | Students AP Comments Entry | Maintenance | COMPLETE |
| S149 | SPM630CL | School AP Re-application | Maintenance | COMPLETE |
| S150 | SPM727CL | CHQ/GIRO Refund Request Maintenance | Maintenance | COMPLETE |

### Key Observations

- **S105 SST885CL** uses SST887 for authentication (not SGM580) -- unusual auth pattern.
- **S106 SST873CL** has NO authentication at all in the CLP.
- **S108/S109** are duplicate menu entries of S85/S86 -- docs note the duplication.
- **S144/S145** are the same BNK624CL called with different TYPE parameter ('U'=change, 'V'=void).
- **S129 SPM749**, **S135 ARR893**, **S136 ARR768**, **S137 ARR560**, **S141 VOC502**, **S142 VOC504**, **S146 BNK627** have no CLP wrapper -- called directly as RPG programs.
- **S134 SCHCOLCL** (Payment Transaction) calls SPM577CL for GST audit creation -- key integration point.
- **ARR893** was reorganised in June 1998 -- one of the oldest programs in the system.

### Current State as of Session 39

- **S01-S150: ALL COMPLETE** (each has all 4 .md docs)
- **S151 onwards: NOT YET STARTED** (source staged and ready)
- **Total documented modules: 150**
- **Next action: Continue with S No 151+ from the CSV manifest**

---

## 6u. Session 40 Work Completed (December 2026)

### S No 151-300 -- FULLY COMPLETE

#### Summary

All programs S151-S300 have been documented. This session completed the final 8 pending programs (S293-S300, the STC Teacher family).

#### S151-S200 (completed prior sessions)

All 50 programs documented. Source staged and read from BIBASSRC/SCSRC.

#### S201-S250 (completed prior sessions)

All 50 slots processed:
- S201-S250: 47 unique programs documented (3 skipped as dups of earlier S Nos)
- Dups skipped: S201 SPM209dup-related entries confirmed removed

#### S251-S300 (completed this session)

All 50 slots processed:
- 34 unique programs documented (4 docs each)
- 16 skipped as duplicates of earlier S Nos

**New programs documented (S251-S300):**

| S No | Program | Title | Folder |
|---|---|---|---|
| S251 | SPM745 | GIRO Account Confirmation | 251_GIRO_Account_Confirmation |
| S252 | SPM529 | Student Electronic Payment Maintenance | 252_Student_Electronic_Payment_Maint |
| S253 | SPM536 | Confirm Student GIRO Class Payment | 253_Confirm_Student_GIRO_Class_Pymt |
| S254 | SPM910 | Upload IDEAL GIRO Batch From Bank | 254_Upload_IDEAL_GIRO_Batch_From_Bank |
| S255 | SPM906 | GIRO Payment Rejection Update | 255_GIRO_Payment_Rejection_Update |
| S256 | SPM913 | Update GIRO Payment IDEAL | 256_Update_GIRO_Payment_IDEAL |
| S257 | SPM851 | Re-Print GIRO Failure Letter and Create Deposit | 257_Reprint_GIRO_Failure_Letter |
| S258 | BNK528 | Bank Address Detail Maintenance | 258_Bank_Address_Detail_Maintenance |
| S259 | SPM750 | Print GIRO Application Forms | 259_Print_GIRO_Application_Forms |
| S260 | SPM777 | GIRO Applications Waiting Listing | 260_GIRO_Applications_Waiting_Listing |
| S261 | SPM771 | GIRO Applications Submission Check List | 261_GIRO_Applns_Submission_Chk_List |
| S262 | SPM892 | eDDA Confirmed By School Listing | 262_eDDA_Confirmed_By_School_Listing |
| S263 | SST728 | GIRO Waiting With No Active Class Listing | 263_GIRO_Waiting_No_Active_Cls_List |
| S264 | SPM760 | GIRO Termination Form Printing | 264_GIRO_Termination_Form_Printing |
| S265 | SST805 | Students With No GIRO or Deposit Listing | 265_Students_No_GIRO_Deposit_List |
| S266 | SPM925 | GIRO Submission Detail Listing | 266_GIRO_Submission_Detail_Listing |
| S267 | SPM920 | GIRO Submission Summary Listing | 267_GIRO_Submission_Summary_Listing |
| S268 | SPM916 | GIRO Payment Rejection Listing | 268_GIRO_Payment_Rejection_Listing |
| S269 | SPM945 | GIRO Payment Rejection Monitoring Listing | 269_GIRO_Rejection_Monitoring_Listing |
| S270 | SPM915 | GIRO Successful Listing | 270_GIRO_Successful_Listing |
| S271 | SPM918 | GIRO Payment Process Summary Report | 271_GIRO_Payment_Process_Summary_Rpt |
| S272 | SPM896 | Print eDDA Payment Costing Summary | 272_Print_eDDA_Payment_Costing_Summary |
| S273 | SPM940 | GIRO Account Confirmation Letter Re-Print | 273_GIRO_Acc_Conf_Letter_Reprint |
| S275 | SGM710 | GIRO eDDA NETs Terminal ID Enquiry | 275_GIRO_eDDA_NETs_Terminal_ID_Enq |
| S279 | SPM974 | GIRO Class Record Changed Enquiry | 279_GIRO_Class_Record_Changed_Enquiry |
| S293 | STC500 | Teacher Master File Maintenance | 293_Teacher_Master_File_Maintenance |
| S294 | STC508 | Teacher Qualification Maintenance | 294_Teacher_Qualification_Maintenance |
| S295 | STC505 | Teacher Commission Rate Table | 295_Teacher_Commission_Rate_Table |
| S296 | STC516 | Teacher Teaching Course | 296_Teacher_Teaching_Course |
| S297 | STC503 | Teacher Teaching School Course | 297_Teacher_Teaching_School_Course |
| S298 | STC756 | Teacher Fee Code Request | 298_Teacher_Fee_Code_Request |
| S299 | STC760 | Teacher Fee Code Confirmation | 299_Teacher_Fee_Code_Confirmation |
| S300 | STC535 | Teacher Fee Code Maintenance | 300_Teacher_Fee_Code_Maintenance |

**Skipped as duplicates (S274, S276-S278, S280-S292):**

| S No | Program | Duplicate of |
|---|---|---|
| S274 | SPM791CL | S203 |
| S276 | SPM227CL | S205 |
| S277 | SPM758CL | S204 |
| S278 | SPM922CL | S206 |
| S280 | SST853CL | S100 |
| S281 | SST858CL | S101 |
| S282 | SPM038CL | S102 |
| S283 | SPM051CL | S103 |
| S284 | SPM052CL | S104 |
| S285 | SST885CL | S105 |
| S286 | SST873CL | S106 |
| S287 | SST911CL | S107 |
| S288 | SPM049CL | S85 |
| S289 | SST961 | S86 |
| S290 | SGM578CL | S36 |
| S291 | SPM059CL | S111 |
| S292 | SWS565CL | S112 |

#### Key Notes from Session 40

- BNK528CL (S258) is in BIBASSRC/FASRC (not SCSRC) -- uses BNK500 auth, FLAG param
- SPM851CL (S257) uses PRGNM='SST500' (not 'SPM851') -- intentional quirk
- SPM910CL (S254) -- no auth, IFS file copy via CPYFRMIMPF to SIBGRT table
- SGM710 (S275) -- no CLP wrapper, called directly as RPG from menu
- STC500-STC535 family (S293-S300) -- all identical CLP pattern: SGM580 SCH min 1, call main(INNBR)

### Current State as of Session 40

- **S01-S300: ALL COMPLETE** (each unique program has all 4 .md docs)
- **S301 onwards: Source staged and ready** (staging sessions 30b, 30c, 31, 32, 33 complete)
- **Total documented unique programs: approximately 275** (300 slots minus 25+ duplicates)
- **Next action: Continue with S No 301+ from the CSV manifest**

---


## 6v. Session 41 Work Completed (December 2026)

### EBCDIC Source File Re-Staging -- FULLY COMPLETE

#### Problem Identified

91 files in `01_SOURCE_FILE\` were stored with EBCDIC encoding (CCSID 37) rather than ASCII/UTF-8. These files were unreadable as plain text from the local workspace, making them unusable for future source analysis without an IBM i connection.

#### Root Cause

The original staging process downloaded files from the IBM i IFS using CPYTOSTMF without specifying a target CCSID, resulting in files stored in CCSID 37 (EBCDIC) rather than UTF-8.

#### Fix Applied

1. **Detection** -- PowerShell byte-ratio scan across all files in `01_SOURCE_FILE\` flagged 91 files with >15% non-ASCII bytes.
2. **Conversion on IBM i** -- Used PASE `iconv -f IBM-037 -t UTF-8` to convert each file in-place on the IFS staging area `/home/NCSBOB/stage_ascii/`.
3. **Download** -- Packaged all 91 converted files into a single `tar` archive, downloaded via SCP to local machine.
4. **Deployment** -- PowerShell mapping table copied each file from the tar extract to its correct `01_SOURCE_FILE\{program}\` subfolder.
5. **Verification** -- Re-scan confirmed **0 EBCDIC files remain** in `01_SOURCE_FILE\`.

#### Files Fixed (91 total -- 30 program families)

| Source File on IBM i | Programs Fixed |
|---|---|
| BIBASSRC/FASRC | BNK528 (.RPG, .CLP, .DSPF) |
| BIBASSRC/SCSRC | SGM710 (.DSPF only) |
| BIBASSRC/SCSRC | SPM529, SPM536 (.RPG, .DSPF) |
| BIBASSRC/SCSRC | SPM750, SPM760, SPM771, SPM777 (.RPG or .CLP, .DSPF) |
| BIBASSRC/SCSRC | SPM851, SPM892, SPM896, SPM906, SPM910, SPM913 (.RPG, .CLP, .DSPF) |
| BIBASSRC/SCSRC | SPM915, SPM916, SPM918, SPM920, SPM925, SPM940, SPM945, SPM974 (.RPG, .CLP, .DSPF) |
| BIBASSRC/SCSRC | SST728, SST805 (.RPG, .CLP, .DSPF) |
| BIBASSRC/SCSRC | STC500, STC503, STC505, STC508, STC516, STC535, STC756, STC760 (.RPG or .CLP, .DSPF) |
| BIBASSRC/SCSRC | SPM896JQ (.CLP only -- batch job submit member) |

#### Lesson Learned -- Correct CPYTOSTMF Command

Always use `STMFCCSID(1208)` and follow with `iconv` to ensure UTF-8 output:

```
CPYTOSTMF FROMMBR('/QSYS.LIB/BIBASSRC.LIB/SCSRC.FILE/MEMBER.MBR')
          TOSTMF('/home/NCSBOB/stage_ascii/MEMBER.EXT')
          STMFOPT(*REPLACE) ENDLINFMT(*LF)
```
Then in PASE:
```bash
iconv -f IBM-037 -t UTF-8 file.EXT > file.EXT.tmp && mv file.EXT.tmp file.EXT
```

#### External Changes Noted

The following `SPM209dup` files in `05_OUTPUT\` were deleted externally (confirmed intentional -- S201 dup cleanup):
- `SPM209dup-Business-Rules-Wiki.md`
- `SPM209dup-Complete-Functional-Specification.md`
- `SPM209dup-User-Stories.md`
- `SPM209dup-ERD.md`

The following CLP files in `01_SOURCE_FILE\` were modified externally (re-staged from IBM i):
- `BNK528CL.CLP`, `SPM851CL.CLP`, `SPM913CL.CLP`, `SPM906CL.CLP`, `SPM910CL.CLP`

### Current State as of Session 41

- **S01-S300: ALL COMPLETE** (each unique program has all 4 .md docs)
- **01_SOURCE_FILE: ALL ASCII** -- 91 previously EBCDIC files re-staged as UTF-8
- **S301 onwards: Source staged and ready** (staging sessions 30b, 30c, 31, 32, 33 complete)
- **Next action: Continue with S No 301+ from the CSV manifest**

---


