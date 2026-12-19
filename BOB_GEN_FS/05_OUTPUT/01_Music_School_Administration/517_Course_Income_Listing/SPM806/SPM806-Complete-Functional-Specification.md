# SPM806 -- Course Income Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S517.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

Course Income Listing (module S517) lets a school finance user select one or more of five
course-income report formats, restrict them by school and course base, set a report date
From/To range, and optionally schedule the run. The interactive program (SPM806) is a
validation and selection screen behind the controller (SPM806CL). On accept the controller
submits a batch job (CI_RPT running SPM807JQ) to a configurable job queue. The batch job
opens the school audit log with an OPNQRYF date-window selection, calls SPM807 to build the
school course-income workfile (WRKSCH), and then runs the selected report writers
(SPM808/809/810/811 for formats 1-4 and SPM087+SPM086 for format 5). The report writers are
not staged.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806CL.CLP | 108 | Controller: workfile members, auth-none, submit CI_RPT |
| 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806.RPG | 708 | Selection screen + validation + write selections |
| 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806FM.DSPF | 179 | Screen SPM806FM (record SCRN1) |
| 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM807JQ.CLP | 176 | Batch driver: OPNQRYF SCHAUD, build WRKSCH, run writers |
| 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM807.RPG | 321 | Build WRKSCH workfile from SCHAUD + lookups |

### 1.2 Scope

In scope: selection screen, school/base/report/date validation, per-user workfile writes,
job submission, and the batch workfile build (SPM807). Out of scope: the six report writers
(SPM808/809/810/811/086/087 -- not staged), the multi-selectors SST632/SGM639 and authority
program SGM527 (not staged).

## 2. Program Overview

### 2.1 SPM806CL.CLP (controller)

Declares report flags &REP1-5, report From/To (&REPFR/&REPTO and char forms), multi flags
&MTRNUM/&MCRSCD, run-at date/time, &CANCOD, and job-queue variables. It generates a unique
member (MBRGET), adds and overrides WRKDP and WRKDLC members, and CALLs SPM806 with the
report flags, From/To, multi flags, run-at date/time and cancel code. On 'CANCEL  ' it
deletes both workfile members (ZAPMBR) and ends. Otherwise it reads option 8228 (MENU16)
for the job queue, converts the From/To to char, and -- if a run-at date is set -- submits
job CI_RPT (CALL SPM807JQ with the report flags, From/To, multi flags and member) with
SCDDATE/SCDTIME; else submits it immediately (label SCREEN1). It then calls MSGJOBQ with
job name 'CI_RPT'. An earlier version (Report YM, immediate/interactive) is fully commented
out.

### 2.2 SPM806.RPG (selection program, OPM)

*ENTRY PLIST receives the five report flags, report From/To (8 numeric), the two multi
flags, run-at date/time and cancel code. Opens SPM806FM (workstation), MENUPRF (K),
SGMBSE (K), SCHUAL (K, now unused), SCHUCT (K), SCHCPD (K), TBLSTR (K), MENUCTL, and the
workfiles WRKDLC / WRKDP (update). Error record ERR (22 messages). Subroutines: INIT
(dates, system YM, defaults), WRTDTA (write selections to workfiles), CHKSTR (single-school
check), CHKCRS (base existence + user scope). Main loop at tag START: EXFMT SCRN1, clear
error, dispatch on command keys (KA return, KB multi-school, KD multi-base, Enter validate,
KG accept).

### 2.3 SPM806FM.DSPF (screen)

Record SCRN1, 24x80, function keys CF01/CF02/CF04/CF07, KEEP. Title "SPM806" / "Course
Income Reports". Fields: School (WTRNUM 3 numeric + WTRNAM name, write-protect indicator 22),
Course Base / Sub-Base / Category / Sub-Category (INDPT/INSDP/INCLS/INSCL 3 numeric,
write-protect indicator 24, "blank = all" hints), five report checkboxes (WREP1-5,
indicators 27-31), Date From (WFRDT) and To (WTODT) 8 numeric DD/MM/YYYY (indicators 25/26),
Run at Date (WWRUND) and Run at Time (WRUNTM), system date/time, error line (60 red), help
lines "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 04 = Multi Base", "Cmd 07 = Accept
Selections".

### 2.4 SPM807JQ.CLP (batch driver)

PGM PARM(report flags, From/To char, multi flags, member). Adds/overrides WRKSCH and WRKBSE
members and re-overrides WRKDP/WRKDLC (shared). Converts From/To (YYYYMMDD) to an MMDD day
window, builds the SCHAUD selection (centre = 1, transaction date within window), clears
WRKSCH, and CALLs SPM807 with the two multi flags. Then, per selected report, re-keys WRKSCH
and CALLs the corresponding writer (SPM808/809/810/811; report 5 runs SPM087 then SPM086
with the SPM086R2/SPM086RP 240-line/15-CPI override). Finally deletes the four workfile
members (ZAPMBR) and releases overrides.

### 2.5 SPM807.RPG (workfile builder)

PGM PARM(MTRNUM, MCRSCD). Opens SCHAUD, SGMMSH, SGMBSEL1, SCHGLR, SCHGLI, SGMCCU, SGMCCT,
WRKDLC, WRKDP, TBLSTR, SCHCPD, SCHUCT, SGMBSE, WRKSCH (O) and WRKBSE (UF). Declares
50-element arrays CRG/BSE/GLN/STR for the GL mapping. Initialises MENUPRF user. If no
school selected (MTRNUM='N') it expands all SGM527-authorised schools into WRKDLC; if no
base selected (MCRSCD='N') it walks major bases (SGMBSE) filtered by the user's SCHUCT
scope ('A'/'S') and SCHCPD, writing to WRKDP. It loads the GL-mapping arrays from SCHGLR
(course or detail 601) resolved via SGMBSEL1/SGMMSH. Then it reads SCHAUD and, for each
record that resolves location (WRKDLC), item (SGMCCU), category (SGMCCT) and base scope
(WRKDP), writes a WRKSCH record; for misc-income types (04/24/44/64) with a loaded mapping
it also writes sub-base 2 / category 999 records.

## 3. Functional Specification

### 3.1 School selection

- Single school: WTRNUM entered. CHKSTR chains TBLSTR (miss -> error 01), then calls SGM527
  (user+school); a 'N' returns error 11. (The prior SCHUAL chain is commented out.)
- Multi-school: Cmd 02 (indicator KB) calls SST632; a 'Y' return write-protects the field
  (indicator 22) and shows "Multi-selected". On accept, a single entered school is written
  to WRKDLC and MTRNUM='Y'; otherwise MTRNUM='N'.

### 3.2 Course-base selection

- Single base: INDPT/INSDP/INCLS/INSCL entered. CHKCRS validates existence on SGMBSE at the
  deepest level (error 12) and user scope (MENUPRF error 13, SCHUCT error 14, SCHCPD error
  15 when scope is not 'A').
- Multi-base: Cmd 04 (indicator KD) calls SGM639; a 'Y' return write-protects the fields
  (indicator 24), shows "Multi-selected" and copies the result into MCRSCD; WRKDP is
  unlocked. On accept a single entered base key is written to WRKDP and MCRSCD='Y'.

### 3.3 Report and date selection

- At least one of WREP1-5 must be 'X' (error 10).
- Report Date From/To (8 numeric DD/MM/YYYY) are passed to the job. All From/To
  validations (blank, format, From<=To, To<=system, 12-month window) are commented out and
  not enforced (BR-005).
- Run at Date/Time: validated for validity, year range, not-in-future, and time range;
  a zero time is allowed only when the date is blank; on the same day the time must be in
  the future.

### 3.4 Accept and job submission

On Cmd 07 (KG), WRTDTA writes the single school (if any) to WRKDLC and the single base key
(if any) to WRKDP and sets the multi flags, the cancel code becomes 'ACCEPT  ' and the
program returns. The CLP then resolves the job queue and submits CI_RPT (scheduled if a
run-at date was set).

### 3.5 Batch workfile build (SPM807)

- Expand "all schools" (MTRNUM='N') to SGM527-authorised schools into WRKDLC; expand "all
  bases" (MCRSCD='N') to the user's major bases (SCHUCT scope A/S, SCHCPD for 'S') into
  WRKDP.
- Load GL-mapping arrays from SCHGLR (course or detail 601) via SGMBSEL1/SGMMSH.
- For each SCHAUD record: require location in WRKDLC, item in SGMCCU, category in SGMCCT,
  and base scope in WRKDP (base then sub-base/category/sub-category); on full match write
  WRKSCH with reference = base name. The original transaction-type filter is commented out.
- For misc-income types (04/24/44/64) with a mapping loaded, additionally write sub-base 2
  / category 999 records per matched mapping entry.

## 4. Logical Application Structure

- Controller CLP -> selection RPG (one screen, four subroutines) -> on accept submit batch
  job.
- Batch: CL driver (SPM807JQ) -> OPNQRYF SCHAUD -> workfile builder (SPM807) -> per-report
  writers (SPM808/809/810/811/087/086).
- Read-mostly selection program; workfiles (WRKDP/WRKDLC/WRKSCH/WRKBSE) are the write
  targets.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP creates per-user workfile members and shows the selection screen. The user selects
schools (single or Cmd 02 multi), bases (single or Cmd 04 multi), report formats, the report
date range and an optional run-at time. On Enter the program validates the school, base,
reports and run-at date/time; on Cmd 07 it writes the single selections to the workfiles
and returns 'ACCEPT  '. The CLP resolves the job queue and submits CI_RPT (SPM807JQ),
scheduled or immediate. The job opens SCHAUD for the date window, builds WRKSCH via SPM807,
runs the selected report writers, and cleans up the workfile members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM806CL] --> B[Create per-user WRKDP and WRKDLC members]
    B --> C[Show selection screen SPM806]
    C --> D{Command key}
    D -- Cmd01 Return --> E[Set cancel code]
    E --> F[Delete WRKDP and WRKDLC members]
    F --> Z[End]
    D -- Cmd02 Multi School --> G[SST632 multi-school select]
    D -- Cmd04 Multi Base --> H[SGM639 multi-base select]
    G --> C
    H --> C
    D -- Enter --> I[Validate school, base, reports, dates]
    I -- error --> J[Show error, re-highlight]
    J --> C
    I -- ok --> K{Cmd07 Accept}
    K -- no --> C
    K -- yes --> L[Write selections to WRKDP and WRKDLC]
    L --> M[Resolve job queue option 8228]
    M --> N{Run-at date set}
    N -- yes --> O[Submit CI_RPT scheduled]
    N -- no --> P[Submit CI_RPT immediately]
    O --> Q[MSGJOBQ notify CI_RPT]
    P --> Q
    Q --> R[Batch: OPNQRYF SCHAUD date window]
    R --> S[SPM807 build WRKSCH workfile]
    S --> T{Which reports selected}
    T -- R1 --> U[SPM808]
    T -- R2 --> V[SPM809]
    T -- R3 --> W[SPM810]
    T -- R4 --> X[SPM811]
    T -- R5 --> Y[SPM087 then SPM086]
    U --> Gg[Clean up workfile members]
    V --> Gg
    W --> Gg
    X --> Gg
    Y --> Gg
    Gg --> Z
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| Cancel vs accept | CANCOD = 'CANCEL  ' | CLP deletes workfile members and ends |
| Multi-school | SST632 returns 'Y' | write-protect field, "Multi-selected" |
| Single school exists | CHAIN TBLSTR hit/miss | miss: error 01 |
| Single school authorised | SGM527 = 'Y' | 'N': error 11 |
| Base exists | CHAIN SGMBSE at deepest level | miss: error 12 |
| User profile | CHAIN MENUPRF | miss: error 13 |
| Course assignment | CHAIN SCHUCT | miss: error 14 |
| Base scope | SUSBSL='A' or CHAIN SCHCPD | fail: error 15 |
| Reports selected | any WREP1-5 = 'X' | none: error 10 |
| Run-at date | valid / year / not future | errors 03/04 |
| Run-at time | range / future-if-today | errors 05/06 |
| Job scheduling | run-at date set | scheduled vs immediate |
| Workfile record | location/item/category/base all resolve | else skip record |
| Misc-income extra | type 04/24/44/64 and mapping loaded | write sub-base 2 / category 999 |

## 7. State Transitions

No record state transitions. The only state is the per-run workfile lifecycle: members
created (ADDMBR) -> filled (WRKDP/WRKDLC/WRKSCH/WRKBSE) -> deleted (ZAPMBR). The cancel path
deletes WRKDP/WRKDLC early.

## 8. Business Rules

### BR-001: The controller performs no explicit authority check
SPM806CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority.
Source: SPM806CL.CLP full text.

### BR-002: Per-user workfiles isolate concurrent runs
The controller creates unique WRKDP/WRKDLC members (MBRGET/ADDMBR) and overrides them; on
cancel the members are deleted (ZAPMBR) before overrides are released.
Source: SPM806CL.CLP lines 46-50, 105-107.

### BR-003: At least one report format must be selected
If none of WREP1-5 is 'X', error 10 is raised.
Source: SPM806.RPG lines 266-280.

### BR-004: Report Date From/To replaced the old Report Year/Month
From 18 Oct 2018 the input is report date From/To; the legacy Report YM path is commented
out.
Source: SPM806CL.CLP lines 52-57; SPM806.RPG lines 122-160 (comments).

### BR-005: Report-date validation is currently disabled
All From/To validations (blank, format, From<=To, To<=system, 12-month) are commented out;
no active report-date validation exists.
Source: SPM806.RPG lines 168-261.

### BR-006: School selection is single or multi
Cmd 02 multi (write-protect + "Multi-selected"); else single editable. On accept a single
school is written to WRKDLC (MTRNUM='Y'); blank means all (MTRNUM='N'). The TBLSTR
expansion here is commented out (moved to the batch builder).
Source: SPM806.RPG lines 83-97, 408-441.

### BR-007: A single school must exist and be authorised
Must exist in TBLSTR (error 01) and SGM527 must return 'Y' (error 11 otherwise).
Source: SPM806.RPG CHKSTR lines 496-530.

### BR-008: Course-base selection is single or multi, base must exist
Cmd 04 multi; single base validated against SGMBSE at the deepest level (error 12).
Source: SPM806.RPG lines 99-118, CHKCRS lines 534-582.

### BR-009: Users are limited to assigned course bases
MENUPRF (error 13), SCHUCT (error 14), and SCHCPD when scope is not 'A' (error 15).
Source: SPM806.RPG CHKCRS lines 585-619.

### BR-010: Accepted selections are written to the per-user workfiles
Single school -> WRKDLC; single base key -> WRKDP; multi flags set accordingly.
Source: SPM806.RPG WRTDTA lines 408-492.

### BR-011: The batch builder expands "all" to the authorised scope
MTRNUM='N' expands SGM527-authorised schools; MCRSCD='N' expands the user's major bases
(SCHUCT scope A/S, SCHCPD for 'S').
Source: SPM807.RPG lines 132-185.

### BR-012: GL mapping for course income is loaded from the GL tables
SCHGLR records with course or detail 601 resolve a base (SGMBSEL1) and load
(charge, base, GL, store) arrays from SGMMSH.
Source: SPM807.RPG lines 187-223.

### BR-013: The transaction-type filter in the main workfile loop is commented out
The original CI transaction-type filter (01/09/10/21/31/35/40/53 + SCHGLI) is commented
out; the main path writes every record passing the school/item/category/base lookups.
Source: SPM807.RPG lines 225-271.

### BR-014: Misc-income course income is reported under a fixed misc sub-base
For types 04/24/44/64 with a loaded mapping, extra WRKSCH records are written with
sub-base 2 / category 999 and the mapped GL reference.
Source: SPM807.RPG lines 275-305; header note lines 39-41.

### BR-015: A workfile record is written only if all lookups resolve
Location in WRKDLC, item in SGMCCU, category in SGMCCT, base scope in WRKDP; else skip.
Source: SPM807.RPG lines 243-271.

### BR-016: The report date range is applied to the school audit read
SPM807JQ converts From/To to an MMDD window and OPNQRYFs SCHAUD (centre = 1, transaction
date within window).
Source: SPM807JQ.CLP lines 55-89.

### BR-017: Five report formats are produced by dedicated writers
R1 SPM808, R2 SPM809, R3 SPM810, R4 SPM811, R5 SPM087 then SPM086 (240-line/15-CPI).
Writers not staged.
Source: SPM807JQ.CLP lines 91-169.

### BR-018: The job is submitted to a configurable job queue, optionally scheduled
Option 8228 (MENU16) resolves the queue; SCDDATE/SCDTIME when a run-at date is set;
MSGJOBQ notifies 'CI_RPT'.
Source: SPM806CL.CLP lines 66-103.

### BR-019: The batch job cleans up its workfile members
ZAPMBR on WRKDP/WRKDLC/WRKBSE/WRKSCH at the end; overrides released.
Source: SPM807JQ.CLP lines 171-175.

## 9. User Stories

### US-001 | Choose which report formats to produce

**As a** school finance user
**I want to** tick one or more of the five course-income report formats
**So that** I get the detail and summary views I need in a single run

Acceptance Criteria:
- The screen shows the five report options (details and four summaries).
- Selecting none and pressing Enter shows error 10.
- Each ticked report is produced by its dedicated writer (SPM808/809/810/811; SPM087+086 for
  report 5).

Source: SPM806FM.DSPF SCRN1; SPM806.RPG lines 266-280; SPM807JQ.CLP lines 91-169.

### US-002 | Restrict the reports to particular schools

**As a** school finance user
**I want to** select a single school or multi-select several schools
**So that** the reports cover exactly the schools I need

Acceptance Criteria:
- A single school must exist (error 01) and be authorised (error 11).
- Cmd 02 opens a multi-school selector; the field write-protects and shows "Multi-selected".
- A blank school means all authorised schools (expanded by SPM807 via SGM527).

Source: SPM806.RPG lines 83-97, 496-530; SPM807.RPG lines 132-153.

### US-003 | Restrict the reports to particular course bases

**As a** school finance user
**I want to** select a single course base (or multi-select) down to sub-category
**So that** the reports cover the course bases in my scope

Acceptance Criteria:
- The entered base hierarchy must exist (error 12).
- Cmd 04 opens a multi-base selector; the fields write-protect and show "Multi-selected".
- Access requires a user profile (error 13), an assignment (error 14) and, where scope is
  not 'All', a base permission (error 15).

Source: SPM806.RPG lines 99-118, 534-619.

### US-004 | Set the report date range and the run-at date/time

**As a** school finance user
**I want to** set a report Date From/To and optionally schedule the run
**So that** the reports cover the right period and run when I want

Acceptance Criteria:
- Report Date From/To entered as DD/MM/YYYY (8 numeric).
- Run at Date/Time optional; date must be valid and not in the future (03/04), time valid
  and future-if-today (05/06).
- With a run-at date the job is scheduled; without it it runs immediately.

Source: SPM806FM.DSPF; SPM806.RPG lines 281-392; SPM806CL.CLP lines 43-103.

### US-005 | Receive the reports in the chosen format

**As a** school finance user
**I want to** the selected reports printed from the school course-income workfile
**So that** I can review course income for the period

Acceptance Criteria:
- The batch job extracts SCHAUD for the date window and builds WRKSCH.
- Report 5 runs two passes with a 240-line/15-CPI override for the second pass.
- The exact layout of each report is "Unable to determine from source code.".

Source: SPM807JQ.CLP lines 82-169.

### US-006 | Be limited to the schools and bases I am authorised for

**As a** system security officer
**I want** reporting limited to each user's authorised schools and bases
**So that** users cannot report on data outside their authority

Acceptance Criteria:
- An unauthorised single school is rejected (error 11).
- A base outside the user's scope is rejected (13/14/15).
- "All" selections expand only to the user's authorised scope in the batch builder.
- No CLP-level SGM580/GETUSR check; menu + object authority gate entry.

Source: SPM806.RPG CHKSTR/CHKCRS; SPM807.RPG lines 132-185; SPM806CL.CLP.

### US-007 | Have the job queued and be notified

**As a** school finance user
**I want to** the job submitted to the configured queue and notified when queued
**So that** I know the run has been accepted

Acceptance Criteria:
- The queue is resolved from option 8228 (MENU16).
- Job CI_RPT is submitted, scheduled if a run-at date was set.
- MSGJOBQ raises the queued notification for CI_RPT.
- The job deletes its workfile members on completion.

Source: SPM806CL.CLP lines 66-103; SPM807JQ.CLP lines 171-175.

## 9A. Embedded ERD (Business View)

> **Module:** Course Income Listing (SPM806CL / SPM806)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, TBLSTR, SGMBSE, SCHGLR, SGMMSH, SGMCCU, SGMCCT, SCHGLI, SGMBSEL1, MENUPRF, SCHUCT, SCHCPD, MENUCTL, WRKDP, WRKDLC, WRKSCH, WRKBSE
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions |
| School List | TBLSTR | school # | Single-school existence; "all schools" expansion |
| Course Base | SGMBSE | base + sub-base + category + sub-category | Base hierarchy existence + scope |
| School GL Relationship | SCHGLR | GL number | GL mapping source (course/detail 601) |
| GL Number Master | SGMMSH | GL number | GL number to charge/base mapping |
| Course Unit | SGMCCU | item # | Course item lookup |
| Course Category | SGMCCT | category # | Course category lookup |
| User Preference | MENUPRF | user | Profile existence |
| User Course Assignment | SCHUCT | user | Assignment scope (A/S) |
| User Base Permission | SCHCPD | user + base | Base-specific permission |
| GL Base Selection | SGMBSEL1 | base | Resolve base from GL mapping |
| Workfile: Course Selection | WRKDP | base key | Selected/authorised bases (update) |
| Workfile: School Selection | WRKDLC | school | Selected/authorised schools (update) |
| Workfile: School Income | WRKSCH | location+base+...+item | Built course-income workfile (update) |
| Workfile: School Base | WRKBSE | base | GL store/base for headings (update) |
| Menu Control | MENUCTL | -- | Read at start |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o| SCHOOL : "recorded at"
    SCHOOL_AUDIT_LOG }o--|| COURSE_BASE : "belongs to base"
    SCHOOL_AUDIT_LOG }o--|| COURSE_UNIT : "for item"
    COURSE_UNIT }o--|| COURSE_CATEGORY : "classified by"
    SCHOOL_GL_RELATIONSHIP }o--|| GL_NUMBER_MASTER : "maps GL number"
    SCHOOL_GL_RELATIONSHIP }o--|| COURSE_BASE : "resolves base"
    USER_COURSE_ASSIGNMENT }o--|| USER_PREFERENCE : "assigned to user"
    USER_BASE_PERMISSION }o--|| COURSE_BASE : "grants base access"
    WORK_SCHOOL_SELECTION }o--|| SCHOOL : "selected school"
    WORK_COURSE_SELECTION }o--|| COURSE_BASE : "selected base"
    WORK_SCHOOL_INCOME }o--|| SCHOOL_AUDIT_LOG : "summarizes"
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
    }
    SCHOOL {
        string SchoolNumber
        string SchoolName
    }
    COURSE_BASE {
        string Base
        string SubBase
        string Category
        string SubCategory
        string BaseName
    }
    COURSE_UNIT {
        string ItemNumber
        string CourseNumber
    }
    COURSE_CATEGORY {
        string CategoryNumber
        string CategoryName
    }
    GL_NUMBER_MASTER {
        string GLNumber
        string Charge
        string Base
        string GLStore
    }
    USER_PREFERENCE {
        string User
    }
    USER_COURSE_ASSIGNMENT {
        string User
        string Scope
    }
    USER_BASE_PERMISSION {
        string User
        string Base
    }
    WORK_SCHOOL_INCOME {
        string Location
        string Base
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Audit Log (SCHAUD)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC | numeric | School/location of the transaction |
| STITEM | numeric | Course item |
| STXTYP | numeric | Transaction type (CI / misc-income) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date (MMDD day window in the query) |
| STRREF / STRRET / STRQTY | char / numeric | Reference, amount, quantity (writers) |

#### 9A.3.2 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | numeric | Base number |
| SGBSBS / SGBCAT / SGBSCT | numeric | Sub-base / category / sub-category |
| SGBSNM | char | Base/school name (report column headings) |
| SGBMAJ | numeric | Major-base indicator (non-zero = reportable) |

#### 9A.3.3 GL Number Master (SGMMSH)

| Field | Type | Business meaning |
|---|---|---|
| SGLNUM | numeric | GL number |
| SMMNUM | numeric | Charge/segment loaded into the mapping array |

#### 9A.3.4 School GL Relationship (SCHGLR)

| Field | Type | Business meaning |
|---|---|---|
| SGLCM2 / SGLDM2 | numeric | Course / detail code; 601 = course-income mapping |
| SGLCM1 / SGLDM1 | numeric | Major base used to resolve the base |

#### 9A.3.5 Workfile: School Income (WRKSCH)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC / SGBNUM / SGBSBS / SGBCAT / SGBSCT / STRREF / STITEM | mixed | Workfile key: location, base hierarchy, reference, item |

#### 9A.3.6 User Course Assignment (SCHUCT) / User Base Permission (SCHCPD)

| Field | Type | Business meaning |
|---|---|---|
| SUSBSL | char | Scope: 'A' = all, 'S' = specific (SCHCPD required) |
| (user + base key) | numeric | User and base-specific permission |

### 9A.4 Relationship Descriptions

- A **School Audit Log** record is recorded at a **School** and belongs to a **Course
  Base**; its item is a **Course Unit** classified by a **Course Category**.
- **School GL Relationship** maps a **GL Number Master** entry to a **Course Base** (via
  SGMBSEL1); these drive the misc-income workfile records (sub-base 2, category 999).
- **User Course Assignment** and **User Base Permission** constrain reportable bases;
  **User Preference** must exist.
- The per-run workfiles bridge the selection screen and the report writers.

### 9A.5 Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job, not chained directly.
- WRKDP/WRKDLC/WRKSCH/WRKBSE are workfiles overridden per user/run; members are created
  (ADDMBR) and deleted (ZAPMBR) around the run.
- Report writers key WRKSCH differently per format (BR-017).

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Reports 1-5 | At least one 'X' | 10 |
| School (single) | Exists in TBLSTR | 01 |
| School (single) | SGM527 = 'Y' | 11 |
| Base hierarchy | Deepest level exists in SGMBSE | 12 |
| User profile | MENUPRF record | 13 |
| Course assignment | SCHUCT record | 14 |
| Base permission | Scope 'A' or SCHCPD record | 15 |
| Report date From/To | blank / format / From<=To / To<=system / 12-month | **commented out (BR-005)** |
| Run at Date | valid / year range / not future | 03 / 04 |
| Run at Time | range / future-if-today / 0 only if date blank | 05 / 06 |

## 11. Business Objects

- Course income report (five formats)
- School course-income workfile record (WRKSCH)
- School / course-base selection (WRKDLC / WRKDP)
- GL course-income mapping (SCHGLR / SGMMSH / SGMBSEL1)
- User course-base scope (SCHUCT / SCHCPD)

## 12. Database Analysis

### 12.1 SCHAUD -- School Audit Log (read, OPNQRYF)
Opened in the batch job with a date-window selection; source of all workfile records.

### 12.2 TBLSTR -- School List (K, read)
Single-school existence check; batch "all schools" read source.

### 12.3 SGMBSE -- Course Base (K, read)
Base hierarchy existence and major-base scope walk.

### 12.4 SCHGLR / SGMMSH / SGMBSEL1 -- GL mapping (K, read)
Course-income GL mapping (course or detail 601) resolved to base and charge arrays.

### 12.5 SGMCCU / SGMCCT -- Course Unit / Category (K, read)
Item and category lookups gating workfile writes.

### 12.6 MENUPRF / SCHUCT / SCHCPD / MENUCTL (K, read)
User profile, assignment scope, base permission, menu control.

### 12.7 WRKDP / WRKDLC / WRKSCH / WRKBSE (workfiles, update)
Per-run working files; created and deleted around the run.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: report flags, school (single/multi), base hierarchy (single/multi), report date
From/To, run-at date/time. Processing: validation, workfile writes (WRKDLC/WRKDP), job
submission; batch: SCHAUD OPNQRYF -> SPM807 WRKSCH build -> report writers. Output: spooled
reports (writers not staged), MSGJOBQ notification, cleaned-up workfile members.

## 14. User Interface Analysis

### 14.1 Screen SPM806FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| School | Input 3 numeric + name display; write-protected (ind 22) when multi-selected; highlight on error 01/11 |
| Course Base / Sub-Base / Category / Sub-Category | Input 3 numeric, "blank = all"; write-protected (ind 24) when multi-selected; highlight on error 12 |
| Report 1-5 checkboxes | Indicators 27-31; at least one required (error 10) |
| Date From / To | Input 8 numeric DD/MM/YYYY; highlight (ind 25/26); validation currently disabled |
| Run at Date / Time | Input 8 numeric DD/MM/YYYY and 6 numeric HH:MM:SS; highlight (ind 41/42) |
| Error line | 60-char red message (ERR) |
| Function keys | Cmd 01 Return, Cmd 02 Multi School, Cmd 04 Multi Base, Cmd 07 Accept |

## 15. Reports

Five report formats (writers not staged): (1) Details By Sch/Base/Course/Course Unit
(SPM808), (2) Summary By Sch/Base/Sub-Base/Course (SPM809), (3) Summary By Base/Sub-Base/
Course (SPM810), (4) Summary By Base/Sub-Base (SPM811), (5) Summary By Base/Course/School
(SPM087 + SPM086, 240-line/15-CPI). Printed layouts: "Unable to determine from source
code.".

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| MBRGET / ADDMBR / ZAPMBR | member | Workfile member name / add / delete | Not found |
| MENU16 | option 8228 | Resolve output job queue | Available (CTLSRC) |
| MSGJOBQ | job name CI_RPT | Notify job queued | Available (CTLSRC) |
| SST632 | multi-school flag | Cmd 02 multi-school selector | Not found |
| SGM639 | multi-base flag | Cmd 04 multi-base selector | Not found |
| SGM527 | user, school, Y/N | User+school authority | Not found |
| SGM525 / DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | dates | Date conversion / validation | Available (CTLSRC) |
| IDATE | run-at date, Y/N | Validate run-at date | Not found |
| SPM807 | MTRNUM, MCRSCD | Build WRKSCH workfile | Available (staged) |
| SPM808 / SPM809 / SPM810 / SPM811 | From/To | Report writers 1-4 | Not found |
| SPM087 / SPM086 | From/To | Report writer 5 | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SPM806FM | SCRN1 | Selection screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (ERR record); field indicators re-highlight
the offending input (21 school, 23 base, 25/26 dates, 41/42 run-at). The 22-message list is
defined in the E-spec; report-date messages 16-22 are defined but not raised because their
checks are commented out. No rollback is needed (selection program writes only workfiles).

## 18. Security

- No CLP auth call (SGM580/GETUSR) in SPM806CL; entry gated by calling menu + object
  authority.
- Runtime: single-school SGM527 check (BR-007); base scope via MENUPRF/SCHUCT/SCHCPD
  (BR-009); batch "all" expansion limited to authorised scope (BR-011).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Finance/Payroll menu] --> CLP[SPM806CL controller]
    CLP --> MBR[MBRGET / ADDMBR / ZAPMBR]
    CLP --> M16[MENU16 option 8228]
    CLP --> RPG[SPM806 selection program]
    RPG --> S632[SST632 multi-school]
    RPG --> S639[SGM639 multi-base]
    RPG --> S527[SGM527 school authority]
    RPG --> D507[DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508]
    CLP --> SUB[SBMJOB CI_RPT]
    SUB --> JQ[SPM807JQ batch driver]
    JQ --> S807[SPM807 workfile builder]
    JQ --> W1[SPM808]
    JQ --> W2[SPM809]
    JQ --> W3[SPM810]
    JQ --> W4[SPM811]
    JQ --> W5a[SPM087]
    JQ --> W5b[SPM086]
    JQ --> MJOBQ[MSGJOBQ]
```

| Level | Program | Role |
|---|---|---|
| 0 | SPM806CL | Controller (workfiles, submit job) |
| 1 | SPM806 | Selection + validation |
| 1 | SPM807JQ | Batch driver |
| 2 | SPM807 | Workfile builder |
| 2 | SPM808/809/810/811/087/086 | Report writers (not staged) |
| 3 | SST632/SGM639/SGM527/date utils | Selectors and utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM806CL] --> RPG[SPM806]
    RPG --> DSPF[SPM806FM screen]
    RPG --> WK1[WRKDP / WRKDLC workfiles]
    CLP --> SUB[SBMJOB CI_RPT]
    SUB --> JQ[SPM807JQ]
    JQ --> S807[SPM807]
    S807 --> F1[SCHAUD read]
    S807 --> F2[TBLSTR / SGMBSE / SGMCCU / SGMCCT read]
    S807 --> F3[SCHGLR / SGMMSH / SGMBSEL1 read]
    S807 --> F4[MENUPRF / SCHUCT / SCHCPD read]
    S807 --> F5[WRKSCH / WRKBSE write]
    JQ --> WR[SPM808 / 809 / 810 / 811 / 087 / 086 not staged]
```

## 21. Logical Architecture

Interactive selection RPG behind a CLP controller, submitting a batch job (SBMJOB) to a
configurable job queue. The batch driver (CL) opens SCHAUD with an OPNQRYF selection, builds
a workfile via a builder RPG, and dispatches to per-report writer RPGs. Per-user workfile
members (ADDMBR/ZAPMBR) isolate concurrent runs. No spooling from the selection program.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.8 |

## 23. Technical Observations

### 23.1 Code Complexity
Moderate. The selection program is a long validation cascade (school, base scope, reports,
run-at date/time) with heavy commented-out legacy (Report YM, SCHUAL). The batch builder
(SPM807) has the most logic: school/base expansion, GL-mapping arrays, and the SCHAUD
workfile build with a commented-out transaction-type filter.

### 23.2 Notable Patterns
- Named indicators (KA return, KB multi-school, KD multi-base, KG accept).
- Per-user workfile-member pattern (MBRGET/ADDMBR/OVRDBF/ZAPMBR).
- ERR message subfile pattern (E-spec, MOVELERR,n ERROR).
- OPNQRYF-based extraction in CL (date window built with string concatenation).

### 23.3 Missing Documentation
- Report writers SPM808/809/810/811/086/087: not staged -- printed layouts "Unable to
  determine from source code.".
- Selectors SST632/SGM639 and authority SGM527: not staged.
- SCHGLI is opened by SPM807 but its CHAINSCHGLI logic is commented out; active use "Unable
  to determine from source code.".

### 23.4 Commented-out / removed code
- Report YM (YYYYMM) path fully commented (CLP lines 52-54, 75, 82-85, 95-97; RPG lines
  122-166).
- All report-date From/To validations commented (RPG lines 168-261); To<=System-Date removed
  251011.
- SCHUAL single-school chain replaced by SGM527 (RPG CHKSTR, 181011).
- TBLSTR "all schools" expansion in WRTDTA commented (RPG lines 425-439); now in SPM807.
- Transaction-type filter (01/09/10/21/31/35/40/53 + SCHGLI) commented in SPM807 lines
  227-242.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHAUD, TBLSTR, SGMBSE, SCHGLR, SGMMSH, SGMCCU, SGMCCT, SCHGLI, SGMBSEL1 | Read; physical definitions not staged |
| MENUPRF, SCHUCT, SCHCPD, MENUCTL | Read |
| WRKDP, WRKDLC, WRKSCH, WRKBSE | Update (workfiles); definitions not staged |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16, MSGJOBQ, SGM525, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET | Available (CTLSRC) |
| SPM807, SPM807JQ | Available (staged companion) |
| MBRGET, ADDMBR, ZAPMBR | Not found |
| SST632, SGM639, SGM527, IDATE | Not found |
| SPM808, SPM809, SPM810, SPM811, SPM086, SPM087 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM806FM | Available (staged) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SPM086R2, SPM086RP | Referenced (OVRPRTF) in SPM807JQ; definitions not staged |

### A.5 Summary

13+ callee programs, 16 database files, 1 display file, 2 printer files referenced. Not
found: MBRGET/ADDMBR/ZAPMBR, SST632, SGM639, SGM527, IDATE, and the six report writers.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM806CL.CLP | 108 | 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806CL.CLP |
| SPM806.RPG | 708 | 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806.RPG |
| SPM806FM.DSPF | 179 | 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM806FM.DSPF |
| SPM807JQ.CLP | 176 | 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM807JQ.CLP |
| SPM807.RPG | 321 | 01_SOURCE_FILE\SPM806_Course_Income_Listing\SPM807.RPG |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S517) |

## Appendix D: Program Call Matrix

### SPM806CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Unique member name | Not found |
| ADDMBR | Add WRKDP/WRKDLC members | Not found |
| SPM806 | Start selection program | Own folder |
| MENU16 | Option 8228 job queue | CTLSRC (available) |
| SPM807JQ | Batch job (via SBMJOB) | Own folder |
| MSGJOBQ | Notify CI_RPT queued | CTLSRC (available) |
| ZAPMBR | Delete workfile members (cancel) | Not found |

### SPM806.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Cmd 02 multi-school | Not found |
| SGM639 | Cmd 04 multi-base | Not found |
| SGM527 | User+school authority | Not found |
| SGM525 / DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date utils | CTLSRC (available) |
| IDATE | Validate run-at date | Not found |

### SPM807JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| ADDMBR | Add WRKSCH/WRKBSE members | Not found |
| SPM807 | Build WRKSCH workfile | Own folder |
| SPM808 / SPM809 / SPM810 / SPM811 | Report writers 1-4 | Not found |
| SPM087 / SPM086 | Report writer 5 | Not found |
| ZAPMBR | Delete workfile members | Not found |

### SPM807.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM527 | School authority (expansion) | Not found |
| (no other CALLs; file lookups only) | -- | -- |

---
## Provenance

Module S517 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SPM806_Course_Income_Listing\ (batch S516-S520, agent log
05_OUTPUT\_BUILDLOG_S516_S520.md).
