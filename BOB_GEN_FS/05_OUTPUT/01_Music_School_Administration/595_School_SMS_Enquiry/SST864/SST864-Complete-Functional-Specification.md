# SST864 -- School SMS Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | section 9A / 12.x |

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

---

## 1. Executive Summary

SST864 ("School SMS Enquiry") is a read-only enquiry over the SMS history:
it lists school SMS batches (MKTSMH, type 'SCH') within a send-date window,
filtered by school, batch status, and detail-level mobile / reference /
student-payer type criteria (MKTSMD). The listing is scoped to the user's
authorised schools (SCHUALL1 chain, amendment 290212). Selecting a row opens
the per-batch detail view SST865. The staged controller (SST864CL) is a bare
wrapper with no authorisation call. No data is written by this module.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST864CL.CLP | 7 | Bare wrapper: passes store number to SST864 |
| SST864.RPG | 513 | Main program: criteria, listing, detail call |
| SST864FM.DSPF | 143 | Display file: SCRN1 (criteria + subfile control), SCRN2 (rows), SCRN3 (footer) |

### 1.2 Scope

In scope: all behaviour of the three staged files. Out of scope: SST865
detail view, SGM526 school search, STTYPE/SMHSTS table contents, the SMS
send side that writes MKTSMH/MKTSMD, and the menu definition.

## 2. Program Overview

### 2.1 SST864CL.CLP -- Controller (bare)

Declares &STRNUM and calls SST864 with it. No RTVUSRPRF, no SGM580, no
work-file handling.

### 2.2 SST864.RPG -- Main Program (513 lines)

PLIST: INSTR (store number). Initialisation: QMHTYP='SCH'; MENUCTL; MENUPRF
(USERID -> INUSR#, zero on miss); store default (INSTR or SCHUALL1
STRNUM); TBLSTR name; DATE10; SCRNSZ=12; READP MKTSMHL2 for last send date;
window defaults. Subroutines: NEWOPT (re-key + clear + load first page),
LDSFLE (load one page with all filters). Screen: SCR01 (criteria + SFL
control).

### 2.3 SST864FM.DSPF -- Display File

SCRN1: SFLCTL (SFLSIZ 13, SFLPAG 12); CF01, CF02 CHANGE(02), CF04
ROLLUP(03); criteria: WTESTR (store#), WTRNAM, WFRDAT/WTODAT (DDMMYYYY),
WSTS (1A, '?'), WMDTEL (mobile, 270910), WMDREF (reference), WTTYPE (1A,
'?', 260912). SCRN2 rows: SEL, YMHTXT (38A), YMHSSD, YMHSTS, YMHSTR,
YMHBCH (hidden), YMDREF, YMDTEL (declared, unpopulated). SCRN3 footer: "Cmd
01 = Return", "Sel: I-Detail", "Roll Keys to Page", "Cmd 02 = School",
"Cmd 04 = View Sts".

## 3. Functional Specification

### 3.1 Initialisation
Internal user number from MENUPRF (zero when unregistered). Store: passed
INSTR, else the user's default store from SCHUALL1 (zero on miss). Store
name from TBLSTR. Date window: today; if the history is empty, the window
collapses to the last send date in MKTSMH (READP). Page size 12 (270910).
NEWOPT loads the first page.

### 3.2 Criteria screen (SCR01)
Cmd 01 exit; Cmd 02 school search (SGM526 -> WTESTR + relist); Cmd 04 view
status codes (TBLF03 'SMHSTS'). Validation: store valid (ERR,2; the SGM527
authority block is commented out, 16050C); dates required (ERR,4/6), format
(ERR,5/7, SGM525), year range (DAT506, re-latch only), from <= to (ERR,8);
status table-validated (TBLF03/TBLF04 'SMHSTS', ERR,1); student/payer type
table-validated (TBLF03/TBLF04 'STTYPE', ERR,9). Changed criteria (indicator
02) relist via NEWOPT.

### 3.3 Listing (LDSFLE)
MKTSMHL2 read (key: type 'SCH' + from date); batch filters: send date within
window and <= last send date; status match (when given); store match (when
given); SCHUALL1 chain (user + batch store) excludes unauthorised schools
(290212). Per batch: MKTSMD detail match -- mobile (270910/021110),
reference, student/payer type ('1' -> SMDSRC 'C' only; '0' -> SMDSRC not
'C'; 26092). Rows: batch#, store#, text (first 38 of 459), send date,
reference, status. 12 rows per page; roll keys (03/N71) load more.

### 3.4 Row selection
SEL = 'I' -> CALL SST865 with the batch number; mark cleared. Read-only.

### 3.5 Exit
Cmd 01 -> END (LR) -> menu.

## 4. Logical Application Structure

- Presentation: SST864FM (criteria + subfile), SST865 detail, SGM526
  school search.
- Control: SST864CL (bare pass-through).
- Processing: SST864 (criteria validation, two-level filtered listing).
- Data: MKTSMH (L2), MKTSMD, SCHUALL1, MENUPRF, TBLSTR, MENUCTL -- all
  read-only.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
The wrapper passes the store number. The program resolves the user, default
school and date window, then shows the criteria screen with the first page
already loaded. Each criteria change re-validates and relists; roll keys
load further pages. Batches are filtered by date, status, store, and user
school authority; details are matched by mobile, reference and
student/payer type. Selecting a row opens the SST865 batch detail; Cmd 01
returns to the menu. Nothing is written.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu passes store number] --> B[SST864CL calls SST864]
    B --> C[Resolve user, default school, date window]
    C --> D[Screen 1: criteria entry]
    D --> E{Criteria valid}
    E -->|no| D
    E -->|yes| F[Load page from SMS history]
    F --> G[Filter by school, status, date, user authority]
    G --> H[Match details by mobile, reference, type]
    H --> I{More pages requested}
    I -->|yes| F
    I -->|no| J[Rows displayed]
    J --> K{Row marked I}
    K -->|yes| L[SST865 detail view]
    L --> J
    J -->|Cmd 01| M[Return to menu]
```

## 6. Decision Logic

| Decision | True path | False path |
|---|---|---|
| INSTR <> 0 | use passed store | default store from SCHUALL1 |
| INUSR# = 0 (unregistered) | no default store, no scope rows | resolve default store |
| Store = 0 | list all authorised schools | filter to that store |
| WSTS blank or '?' | all statuses | status filter + validation |
| Date blank / invalid / backwards | ERR,4-8 | proceed |
| SMHSSD > window or > last send | skip batch | keep |
| SMHSTS <> WSTS (when given) | skip batch | keep |
| SCHUALL1 chain (user + store) miss | skip batch (290212) | keep |
| Detail mobile/ref mismatch (when given) | skip detail | keep detail |
| WTTYPE '1' and SMDSRC <> 'C' | skip detail (26092) | keep |
| WTTYPE '0' and SMDSRC = 'C' | skip detail (26092) | keep |
| No detail matched in batch | batch not listed | list batch row |
| SEL = 'I' | CALL SST865 | ignore/clear |

## 7. State Transitions

INIT (user/store/window resolution, first page) -> CRITERIA (screen + page)
-> PAGED (roll loads) -> DETAIL (SST865 call) -> CRITERIA -> EXIT. No data
states change; the module has no writes.

## 8. Business Rules

(Complete business rules, same as the Business Rules Wiki section 4.)

### BR-001: Bare Controller -- No Auth Call
SST864CL only passes the store number; no SGM580 or other auth call.
Restrictions are in-program (SCHUALL1) plus menu/object authority.
Source: SST864CL.CLP.

### BR-002: School Defaults and Search
Passed store used when given; else SCHUALL1 default store (zero when
unregistered); entered store must exist in TBLSTR (ERR,2); Cmd 02 = SGM526
school search. Source: SST864.RPG initialisation + Cmd02.

### BR-003: Send-Date Window Defaults
Window defaults to today; empty history collapses the window to the last
send date (READP MKTSMHL2); entered dates validated (ERR,4-8; DAT506
re-latch). Source: SST864.RPG initialisation + SCR01.

### BR-004: Listing Is Restricted to the User's Authorised Schools
SCHUALL1 chain (user + batch store, 290212) excludes unauthorised batches;
the older SGM527 check is commented out (16050C); store 0 = all authorised
schools. Source: SST864.RPG LDSFLE.

### BR-005: Batch-Level Filtering
Batches listed only when send date in window (and <= last send date),
status matches (when given), store matches (when given); '?' / blank status
= all; status table-validated (ERR,1). Source: SST864.RPG LDSFLE + SCR01.

### BR-006: Detail-Level Matching by Mobile / Reference
Entered mobile must equal detail mobile (270910; 021110 skip rules);
entered reference must equal detail reference; only batches with at least
one matching detail are listed. Source: SST864.RPG LDSFLE MKTSMD block.

### BR-007: Student / Payer Type Filter (260912)
Optional 1-char type, table-validated ('STTYPE', ERR,9); '1' keeps SMDSRC
'C' details only; '0' keeps SMDSRC not 'C'. Code labels from the unstaged
STTYPE table. Source: SST864.RPG SCR01 + 26092 block.

### BR-008: Rows Show Batch Summary Fields
Row: store#, text (first 38 of the 459-char batch text, 020810), send date,
reference, status; mobile column (YMDTEL) declared but unpopulated; "send
by" name commented out (27090). Source: SST864.RPG row build; DSPF SCRN2.

### BR-009: Paged Listing
12 rows per page (SCRNSZ = 12, 270910; 9999 commented); roll-up/roll-down
load pages in send-date order. Source: SST864.RPG SCRNSZ/03 handling.

### BR-010: Row Selection Opens the Detail Program
'I' -> SST865 with batch number; mark cleared; read-only.
Source: SST864.RPG READC loop.

### BR-011: Teachers Are Included in the Enquiry (170320)
Per amendment 170320 teacher-related messages are included; the effective
matching is the 260912/270910 rules (BR-006/BR-007). Source: SST864.RPG
header + LDSFLE.

## 9. User Stories

(Complete user stories with acceptance criteria, same as
SST864-User-Stories.md.)

### US-001 | As a school user, I see the SMS message batches for my default
school
So that I can review what has been sent or scheduled to my school.
Acceptance criteria:
1. No store passed in -> my default school (SCHUALL1) is used; name shown.
2. Window defaults to today; empty history collapses to last send date.
3. Rows show store#, text (first 38 chars), send date, reference, status.
4. Paged at 12 rows; roll keys load more in send-date order.
Trace: SST864.RPG initialisation; SCRNSZ = 12; LDSFLE.

### US-002 | As a school user, I filter the list by school, status, mobile,
reference and student/payer type
So that I can find a specific message quickly.
Acceptance criteria:
1. School changeable via Cmd 02; must be valid (ERR,2).
2. Dates required, valid DD/MM/YYYY (ERR,4-7), forward window (ERR,8).
3. Status validated (ERR,1); blank/'?' = all.
4. Mobile / reference restrict to batches with matching details.
5. Student/payer type validated (ERR,9); '1' = student-source ('C') only,
   '0' = non-student-source only.
6. Cmd 04 shows valid status codes.
Trace: SST864.RPG SCR01; LDSFLE match block.

### US-003 | As a school user, I only see batches for schools I am
authorised for
So that I cannot read SMS history of other schools.
Acceptance criteria:
1. SCHUALL1 chain (user + batch store) excludes unauthorised batches
   (290212).
2. Entered school lists only that school; otherwise all authorised.
3. Unregistered user (zero) sees no batches.
Trace: SST864.RPG LDSFLE 29022; MENUPRF initialisation.

### US-004 | As a school user, I open the detail of a selected message
batch
So that I can see the individual messages in the batch.
Acceptance criteria:
1. 'I' opens SST865 for the batch.
2. Mark cleared after return.
3. No row action changes data.
Trace: SST864.RPG READC loop.

### US-005 | As a school user, I return to the menu without changing
anything
So that the enquiry leaves no side effects.
Acceptance criteria:
1. Cmd 01 returns to the menu.
2. The program performs no writes.
Trace: SST864.RPG END; no U-file specs.

## 9A. Embedded ERD (Business View)

(Full ERD content, same as SST864-ERD.md.)

### Entity Overview

| Business Entity | Physical File | Key | Role |
|---|---|---|---|
| SMS History Batch | MKTSMH (L2) | type + batch | Listed batches (type 'SCH') |
| SMS Message Detail | MKTSMD | batch, ref | Per-recipient messages |
| School | TBLSTR | store number | School validity/name |
| User Authorised School | SCHUALL1 | user, store | Default + scope |
| User Profile Map | MENUPRF | user profile | Internal user number |
| Command Key Table | MENUCTL | 1 | Command key labels |

### Entity Relationships Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ SMS_HISTORY_BATCH : "receives"
    SMS_HISTORY_BATCH ||--o{ SMS_MESSAGE_DETAIL : "contains"
    USER_PROFILE_MAP ||--o{ USER_AUTHORISED_SCHOOL : "authorised for"
    SCHOOL ||--o{ USER_AUTHORISED_SCHOOL : "granted to user"
    USER_AUTHORISED_SCHOOL }o--o{ SMS_HISTORY_BATCH : "scopes listing of"
```

### Relationship Descriptions
- School receives batches; the enquiry lists one school or all authorised.
- Batch contains details; detail-level criteria (mobile, reference, type)
  decide which batches surface.
- User profile maps to authorised schools; the default store row supplies
  the default enquiry school.
- Authorised-school rows scope the listing (290212 chain).

### Key Design Notes
- Read-only; SMS history is written by the send side (S591-S594 family).
- Batch + detail pair maps to messages + recipients for migration.
- Listing key type + date via logical L2 (161214/020318).
- YMDTEL column declared but unpopulated.

### Known Gaps
- MKTSMH/MKTSMD definitions not staged; STTYPE/SMHSTS contents not staged.
- SST865, SGM526 not staged; menu path unknown.

## 10. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | Status valid when entered | ERR,1 |
| V2 | Store valid when entered | ERR,2 |
| V3 | Send date from entered | ERR,4 |
| V4 | Send date from valid DD/MM/YYYY | ERR,5 |
| V5 | Send date to entered | ERR,6 |
| V6 | Send date to valid DD/MM/YYYY | ERR,7 |
| V7 | From <= to | ERR,8 |
| V8 | Student/payer type valid when entered | ERR,9 |
| V9 | Year range on both dates (DAT506) | re-latch (no text) |

Inactive: ERR,3 (SGM527 path) and ERR,10 (blank store) are raised only from
commented-out code (16050C).

## 11. Business Objects

| Object | Carried by | Notes |
|---|---|---|
| Criteria set | SCR01 fields | store, dates, status, mobile, ref, type |
| Batch row | SCRN2 subfile | store#, text(38), date, ref, status |
| Batch detail match | MKTSMD row | mobile/ref/type tests |
| User scope | SCHUALL1 rows | default store + authorised list |

## 12. Database Analysis

| File | Access | Key used | Purpose |
|---|---|---|---|
| SST864FM | CF | - | SCRN1-SCRN3 |
| MENUCTL | IF | 1 | Command key labels |
| MENUPRF | IF | USERID | Internal user number |
| SCHUALL1 | IF | user / user+store | Default store; scope check |
| TBLSTR | IF | store | Store name/validity |
| MKTSMHL2 | IF | type + date | SMS history batches |
| MKTSMD | IF | batch | Message details |

### 12.1 ERD Diagram
See section 9A (embedded ERD) and SST864-ERD.md.

## 13. Data Flow

Menu -> SST864CL (store number) -> SST864 (MENUPRF/SCHUALL1/TBLSTR
resolution; SCR01 validate; NEWOPT/LDSFLE over MKTSMHL2 + MKTSMD with
SCHUALL1 scope; SEL 'I' -> SST865) -> Cmd 01 -> menu. No writes.

## 14. User Interface Analysis

### SCRN1 -- Criteria + Subfile Control
Store# (WTESTR) + name; send date from/to (DDMMYYYY); status (1A, '?');
mobile# (WMDTEL, 270910); reference# (WMDREF); or student/payer type
(WTTYPE, 260912); subfile 13 rows / 12 per page; CF02 = change, CF04 =
roll-up (03).

### SCRN2 -- Batch Rows
SEL (I), store#, message text (38A), send date, reference#, mobile# column
(unpopulated), status.

### SCRN3 -- Footer
"Cmd 01 = Return", "Sel: I-Detail", "Roll Keys to Page", "Cmd 02 = School",
"Cmd 04 = View Sts".

## 15. Reports

None. No printed output.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose |
|---|---|---|
| SST864 | SST864CL | Main program |
| SGM526 | SST864 | School search (Cmd 02) |
| SST865 | SST864 | Batch detail ('I') |
| TBLF03 | SST864 | Table value lookup (SMHSTS/STTYPE) |
| TBLF04 | SST864 | Table value validation (SMHSTS/STTYPE) |
| DATE10 | SST864 | System date |
| DAT507 | SST864 | DMY/YMD conversion |
| SGM525 | SST864 | Date format validity |
| DAT506 | SST864 | Year range validity |

### 16.2 Display Files

SST864FM (SCRN1, SCRN2, SCRN3).

## 17. Error Handling

| # | Message (as in source) | Trigger |
|---|---|---|
| 01 | Status is invalid. | TBLF04 'SMHSTS' fail |
| 02 | School number must be valid school number. | TBLSTR chain miss |
| 03 | You are not authorised to access this school. | Inactive (commented SGM527 block, 16050C) |
| 04 | Schedule Send Date from must not be blank ! | From = 0 |
| 05 | Schedule Send Date from must be in DD/MM/YYYY format. | SGM525 fail (from) |
| 06 | Schedule Send Date to m must not be blank ! | To = 0 |
| 07 | Schedule Send Date to must be in DD/MM/YYYY format. | SGM525 fail (to) |
| 08 | Send Date from must be <= Send Date to. | Backwards window |
| 09 | Student/Payer type does not exist. | TBLF04 'STTYPE' fail |
| 10 | School number must not be blank. | Inactive (commented block, 16050C) |

## 18. Security

- No auth call in the staged wrapper; menu + object authority apply.
- In-program scoping: SCHUALL1 chain (user + store) excludes unauthorised
  batches (290212); earlier SGM527 path commented out (16050C).
- Unregistered users (MENUPRF miss -> INUSR# = 0) have no scope rows.
- Read-only: no write operations in the staged source.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu] --> CLP[SST864CL]
    CLP --> MAIN[SST864]
    MAIN --> SGM526[SGM526]
    MAIN --> TBLF03[TBLF03 / TBLF04]
    MAIN --> DATES[DATE10 / DAT507 / SGM525 / DAT506]
    MAIN --> SST865[SST865]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SST864CL --> SST864
    SST864 --> SST864FM
    SST864 --> MKTSMHL2
    SST864 --> MKTSMD
    SST864 --> SCHUALL1
    SST864 --> MENUPRF
    SST864 --> TBLSTR
    SST864 --> MENUCTL
    SST864 --> SST865
    SST864 --> SGM526
```

## 21. Logical Architecture

Bare CL wrapper / single RPG processor (criteria validation + two-level
filtered listing) / read-only file layer. The two-level model (batch +
detail) is the central design element and matches the SMS send side's
output.

## 22. Diagram Index

| Figure | Topic | Mermaid source |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependencies | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD (business view) | section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
513 lines, one screen, filter-heavy listing loop; moderate complexity in
LDSFLE (batch + detail matching).

### 23.2 Notable Patterns
Two-level filtered listing; table-driven codes (TBLF03/TBLF04); file-based
user scoping (SCHUALL1) replacing a commented program call (SGM527);
amendment layering visible in-line (020810, 270910, 021110, 290212, 260912,
161214, 020318, 170320).

### 23.3 Missing Documentation
SST865, SGM526, STTYPE/SMHSTS tables, menu path; write side of MKTSMH/
MKTSMD (send programs) not in this module.

### 23.4 Commented-out / removed code
- 16050C: ERR,10 blank-store check and the SGM527 authority block commented
  out (replaced by the 290212 SCHUALL1 chain) -- ERR,3/ERR,10 inactive.
- 27090: "send by" name (SCHUSR chain) commented out; YMDTEL mobile MOVEL
  commented out (column declared, unpopulated).
- 16124: MKTSMHL1 references commented out in favour of MKTSMHL2.
- 02038: earlier page-load logic superseded by the 270910 12-row paging.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Not found |
| SCHUALL1 | Not found |
| TBLSTR | Not found |
| MKTSMH / MKTSMHL2 | Not found |
| MKTSMD | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SST864 / SST864CL | Available (staged in this folder) |
| TBLF03 | Available (MMSRC / _SUBPROGRAMS) |
| TBLF04 | Available (MMSRC / _SUBPROGRAMS) |
| DATE10 | Available (CTLSRC / _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC / _SUBPROGRAMS) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| SGM526 | Available (staged in _SUBPROGRAMS) |
| SST865 | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SST864FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary
3 staged files in module folder. Not found: SST865 (detail view) and the
definitions of MENUPRF, SCHUALL1, TBLSTR, MKTSMH(L2), MKTSMD.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST864CL.CLP | 7 | 01_SOURCE_FILE\SST864CL_School_SMS_Enquiry\ |
| SST864.RPG | 513 | same folder |
| SST864FM.DSPF | 143 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S595 (SST864) from staged source, per S501-S600 build instructions |

## Appendix D: Program Call Matrix

### SST864CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SST864 | Main program (store number passed) | this folder |

### SST864.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM526 | School search | _SUBPROGRAMS |
| TBLF03 / TBLF04 | Table lookup/validate | _SUBPROGRAMS (MMSRC) |
| DATE10 / DAT507 | Dates | _SUBPROGRAMS (CTLSRC) |
| SGM525 | Date format | _SUBPROGRAMS |
| DAT506 | Year range | _SUBPROGRAMS |
| SST865 | Batch detail | Not found |

---

*End of SST864 Functional Specification (Business View v2.0) -- Module S595*
