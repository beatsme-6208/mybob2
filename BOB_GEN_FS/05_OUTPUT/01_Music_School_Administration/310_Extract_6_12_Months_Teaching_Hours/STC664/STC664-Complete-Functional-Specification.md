# STC664 -- Extract 6/12 Months Teaching Hours
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 Process Flow Diagram | Main process flow | to be rendered separately (mermaid source in this doc) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 Component Dependency Diagram | Component dependencies | to be rendered separately (mermaid source in this doc) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 Program Call Hierarchy | Call hierarchy | to be rendered separately (mermaid source in this doc) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 ERD Diagram | Entity relationship diagram | to be rendered separately (mermaid source in this doc and in STC664-ERD.md) |

---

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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

STC664CL/STC664 is the interactive selection screen for the "Extract 6/12 Months
Teaching Hours" batch report. The user defines the extract scope -- School Base (blank
= all authorised schools, single entry or multi-select), Course Base (blank = all,
single entry or multi-select), Report Month As At (pre-filled with the current month,
cannot be future), and the reporting-window Option ('1' = 6 Months Teaching Hours,
'2' = 12 Months Teaching Hours) -- and optionally a scheduled Run at Date/Time. On
Accept, the controller creates per-run work members (WRKDLC for schools, WRKDPT for
course bases), stores the single selections, chooses a job queue interactively (MENU16
option 9322), and submits batch job STC665JQ (immediately or scheduled). On Cancel,
both work members are zapped. The extraction logic itself lives in STC665JQ, which was
not found locally. Notably, the staged controller contains NO authentication call
(see 18 and 23.4).

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC664CL.CLP | CLP | 74 | BIBASSRC/SCSRC | Controller -- work members, call STC664, submit STC665JQ (no auth) |
| STC664.RPG | OPM RPG | 483 | BIBASSRC/SCSRC | Selection screen, validation, work-file writes |
| STC664FM.DSPF | DDS DSPF | 105 | BIBASSRC/SCSRC | SCRN1 single selection screen incl. 6/12-month Option |

### 1.2 Scope

This document covers all staged source members of the STC664 family and describes the
interfaces of every program it calls. STC665JQ (the batch extraction job), SST681,
IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, and ZAPMBR were not found in local
staging and are marked "Not found" per the batch availability rules.

---

## 2. Program Overview

### 2.1 STC664CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC664CL |
| Program Type | CL (Control Language) |
| Purpose | Create per-run work members (MBRGET/ADDMBR + OVRDBF); call STC664; on CANCEL zap members; on ACCEPT pick job queue via MENU16(9322) and SBMJOB STC665JQ (immediate or scheduled); MSGJOBQ confirmation |
| Auth Check | NONE in the staged source -- no RTVUSRPRF/SGM580 call (see 23.4) |
| Notes | A commented 'GOTO INTERACT' shortcut exists (line 43); parameters declared but unset before the STC664 call |

### 2.2 STC664 -- Selection Screen Program

| Attribute | Value |
|---|---|
| Program Name | STC664 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Purpose | Interactive scope selection; validation; write single selections to work files; return ACCEPT/CANCEL |
| Entry Parameters | WASYM (month as at), MTRNUM (school flag), MCRBSE (base flag), WOPT (6/12-month option, stamp 281112), WRUNDT, WRUNTM (run at), CANCOD (result) |
| Subroutines | INIT (defaults incl. current month), CHKSTR (school validation + authority), CHKBSE (base validation), WRTDTA (write work-file rows) |
| Files Accessed | TBLSTR (K), SGMBSE (K), MENUPRF (K), MENUCTL (UC), WRKDPT (UF, auto-lock), WRKDLC (UF, auto-lock); SCHUAL definition commented out |
| External Calls | DAT508, DAT507, DATGET, DATCHG, DATE10, DAT505, DAT506, SGM525, SGM527, IDATE, SST632, SST681 |
| Header Notes | Written 24 Jul 2006 (Janice Tay); stamps 060312 TAYLH (school-authority check) and 281112 TAYLH (6/12-month option) |

### 2.3 STC664FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC664FM |
| Record Format | SCRN1 (single screen, KEEP; screen ID 'STC664') |
| DDS TEXT | 'Event performance reporting selection screen' (reused screen; real title from compile-time TTL record: 'Extract 6/12 Months Teaching Hours') |
| Last Modified | 2013-12-09 by TAYLH (TS comment) |

---

## 3. Functional Specification

### 3.1 STC664CL -- Controller Flow

1. (No authentication in the staged source.) MBRGET returns a new member name;
   ADDMBR creates it in WRKDPT and WRKDLC; OVRDBF points both files at the member.
2. CALL STC664 with (month as at, school flag, base flag, option, run date, run time,
   cancel code -- all initialized empty).
3. If CANCOD = 'CANCEL  ': ZAPMBR both members, end.
4. Else: DLTOVR *ALL; MENU16 with option 9322 returns the job queue; convert the month
   parameter to character form; if run date = 0 submit immediately (SCREEN1 path), else
   SBMJOB with SCDDATE/SCDTIME; then MSGJOBQ 'STC665JQ'.

### 3.2 STC664 -- Startup (INIT)

Sets flags MTRNUM/MCRBSE to 'N'; loads title text; gets the system date (DATGET +
DATCHG, then DATE10 + DAT507); pre-fills Report Month As At with the current system
year-month; maps the IBM i profile (from SDS) through MENUPRF to the user number (0 if
unmapped).

### 3.3 Selection Screen and Commands

SCRN1 fields: School Base (number + name), Course Base (number + name), Report Month
As At (YYYYMM), Option (1 = 6 Months Teaching Hours, 2 = 12 Months Teaching Hours),
Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS). Commands: Cmd01 Return (= F3
cancel), Cmd03 Multi School (SST632), Cmd04 Multi Course Base (SST681), Cmd07 Accept
Selections. Multi-select results write directly into the run's work members and
write-protect the single-entry fields showing 'Multi-selected'.

### 3.4 Validation Chain (Cmd 07 / Enter)

1. School (unless write-protected): exists in TBLSTR (ERR,1); user authorised (SGM527,
   ERR,10 -- conditional per change markers, see 23.4).
2. Course base (unless write-protected): exists in SGMBSE (ERR,9).
3. Month as at: non-zero (ERR,6); valid via SGM525 (ERR,7); year range via DAT506;
   <= system month (ERR,8).
4. Option: must be '1' or '2' (ERR,12 "Pls enter 1 or 2 for your option.").
5. Run at Date/Time: both zero skips scheduling checks; else date mandatory (ERR,2),
   valid (DAT505 + IDATE, ERR,2), year range (DAT506 message), not before current date
   (ERR,3); time mandatory (ERR,4), valid HH:MM:SS within 00:00:00-23:59:59 (ERR,5),
   and later than now if the date is today (ERR,5).

### 3.5 Accept and Work-File Writes (WRTDTA)

On full validation: if school entry is not write-protected and a school number is
given, chain WRKDLC and write the row if absent; flag 'Y'. Blank school sets flag 'N'
(24076 change; the old 'A' = all-schools block is commented out). Same pattern for
course base into WRKDPT (base number with dept/sub-dept/class/sub-class zeroed);
blank sets flag 'N'. Then CANCOD = 'ACCEPT  ' and the program ends; the controller
submits STC665JQ with the month, flags, option, and member name.

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Dependencies |
|---|---|---|
| Controller (STC664CL) | Run isolation; job submission (no auth in staged source) | MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, STC665JQ |
| Scope Screen (STC664) | Field validation; flag/result handling | TBLSTR, SGMBSE, MENUPRF, MENUCTL |
| Authority Check (CHKSTR) | School authorisation | SGM527 (conditional SCHUAL) |
| Scope Writer (WRTDTA) | Work-member rows | WRKDLC, WRKDPT |
| Multi-Selection Delegates | Group selection | SST632, SST681 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC664CL prepares per-run work members (no authentication in the staged source).
2. STC664 shows the selection screen with the current month pre-filled.
3. The user optionally multi-selects schools/bases (written straight to the work
   members) and fills in the scope fields and the 6/12-month option.
4. Cmd 07 validates everything; on success the single selections are written and
   'ACCEPT  ' is returned.
5. The controller picks the job queue and submits STC665JQ (now or scheduled).
6. Cmd 01 cancels; the controller zaps both work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option selected] --> B[Create run work members WRKDPT and WRKDLC]
    B --> C[Selection screen, month prefilled]
    C --> D{User action}
    D -- Cmd 03 --> E[Multi school selection writes WRKDLC member]
    E --> C
    D -- Cmd 04 --> F[Multi course base selection writes WRKDPT member]
    F --> C
    D -- Cmd 01 --> G[Return CANCEL]
    G --> H[Zap both work members]
    H --> I[End]
    D -- Cmd 07 --> J{Validate school, base, month, option, run at}
    J -- error --> C
    J -- ok --> K[Write single selections, return ACCEPT]
    K --> L[Choose job queue via menu option 9322]
    L --> M{Run at date given}
    M -- yes --> N[Schedule STC665JQ with date and time]
    M -- no --> O[Submit STC665JQ immediately]
    N --> P[Message job queue confirmation]
    O --> P
    P --> I
```

---

## 6. Decision Logic

### 6.1 Validation Summary

| Field | Conditions | Messages |
|---|---|---|
| School Base | Blank = skip; must exist; must be authorised | ERR,1 / ERR,10 |
| Course Base | Blank = skip; must exist | ERR,9 |
| Month As At | Non-blank; valid YYYYMM; <= system month | ERR,6 / ERR,7 / ERR,8 |
| Option | Must be '1' or '2' | ERR,12 |
| Run at Date | Optional pair; mandatory if paired with time; valid; >= today | ERR,2 / ERR,3 |
| Run at Time | Required if date given; valid HH:MM:SS; future if today | ERR,4 / ERR,5 |

### 6.2 Multi-Select vs Single Entry

| Condition | Behaviour |
|---|---|
| Cmd 03 returns 'Y' | School field write-protected, name shows 'Multi-selected'; WRKDLC filled by SST632 |
| Cmd 04 returns 'Y' | Base field write-protected, name shows 'Multi-selected'; WRKDPT filled by SST681 |
| Single school entered | Written to WRKDLC if absent; flag 'Y' |
| Single school blank | Flag 'N' (24076 change replaces 'A') |
| Single base entered | Written to WRKDPT if absent (dept fields zero); flag 'Y' |
| Single base blank | Flag 'N' |

### 6.3 Scheduling

| Condition | Behaviour |
|---|---|
| Run date = 0 and time = 0 | Validation skipped; immediate submission |
| Run date given | Scheduled via SCDDATE/SCDTIME; must be >= today; time > now if today |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Selection screen | Startup | Waiting for input |
| Multi-select popup | Cmd 03 / Cmd 04 | Back to screen with write-protected field |
| Validation error | Failed check | Screen redisplays with message + cursor on field |
| Accepted | Cmd 07 all valid | Work members written; controller submits job; program ends |
| Cancelled | Cmd 01 | Controller zaps members; program ends |

---

## 8. Business Rules

(Embedded from STC664-Business-Rules-Wiki.md)

- **BR-001:** Staged controller performs no authentication (no RTVUSRPRF/SGM580). Source: STC664CL.CLP lines 30-37.
- **BR-002:** Per-run work members: MBRGET name, ADDMBR in WRKDPT/WRKDLC, OVRDBF both. Source: STC664CL.CLP lines 30-34.
- **BR-003:** Cancel zaps both work members. Source: STC664CL.CLP lines 39-41, 72-74.
- **BR-004:** Accept submits STC665JQ with month, flags, option, member name. Source: STC664CL.CLP lines 47-70.
- **BR-005:** Scheduled if Run at Date given, else immediate; MSGJOBQ confirmation. Source: STC664CL.CLP lines 57-70.
- **BR-006:** Job queue chosen via MENU16 option 9322. Source: STC664CL.CLP lines 48-52.
- **BR-007:** School Base blank = all authorised schools; typed value must exist (ERR,1) and be authorised (ERR,10, conditional). Source: STC664.RPG lines 372-405.
- **BR-008:** Course Base blank = all; typed value must exist (ERR,9). Source: STC664.RPG lines 409-424.
- **BR-009:** Month As At pre-filled current month; mandatory, valid, not future. Source: STC664.RPG lines 455-461, 116-159.
- **BR-010:** Option must be '1' (6 months) or '2' (12 months). Source: STC664.RPG lines 160-166; STC664FM lines 98-105.
- **BR-011:** Cmd03 multi-school writes WRKDLC directly; field write-protected. Source: STC664.RPG lines 79-93.
- **BR-012:** Cmd04 multi-base writes WRKDPT directly. Source: STC664.RPG lines 95-110.
- **BR-013:** Single school written once to WRKDLC; flag 'Y'; blank = 'N' (24076). Source: STC664.RPG lines 294-327.
- **BR-014:** Single base written once to WRKDPT; flag 'Y'; blank = 'N'. Source: STC664.RPG lines 329-367.
- **BR-015:** Run at Date valid and not past. Source: STC664.RPG lines 172-237.
- **BR-016:** Run at Time required when scheduled, valid, future if today. Source: STC664.RPG lines 239-276.
- **BR-017:** User number from SDS profile via MENUPRF; unmapped = 0. Source: STC664.RPG lines 60-62.
- **BR-018:** F3 = 'CANCEL  ', Cmd07 = 'ACCEPT  ' after validation and writes. Source: STC664.RPG lines 73-76, 280-285.
- **BR-019:** ERR,11 defined but unreferenced in staged logic. Source: STC664.RPG line 482.

---

## 9. User Stories

(Embedded from STC664-User-Stories.md)

- **US-001 | Isolated, Repeatable Runs** -- per-run work members; cancel clears them; no auth in staged controller (flagged). Covers BR-001..BR-003.
- **US-002 | Define the School and Course Base Scope** -- filters with full validation. Covers BR-007..BR-009.
- **US-003 | Multi-Select Schools and Course Bases** -- Cmd03/Cmd04 write group selections into the run's work members. Covers BR-011..BR-014.
- **US-004 | Choose 6 or 12 Months of Teaching Hours** -- Option '1'/'2' validated. Covers BR-010.
- **US-005 | Run Now or Schedule** -- job queue choice; immediate or scheduled submission with date/time rules. Covers BR-004..BR-006, BR-015, BR-016.
- **US-006 | Cancel Without Leaving Data Behind** -- F3 zaps members, no job submitted. Covers BR-003, BR-018.

---

## 10. Validation Rules

See Business Rules Wiki section 6 (V-001 .. V-011). Summary: school existence/
authority (01/10); base existence (09); month blank/format/future (06/07/08); option
1-or-2 (12); run date invalid/past (02/03); run time required/invalid (04/05).
ERR,11 unused; ERR slots 13-14 not visible in the truncated capture.

---

## 11. Business Objects

| Entity | Description | Related File | Related Processing |
|---|---|---|---|
| Selected School (run scope) | School picked for this run | WRKDLC | Single write; multi via SST632 |
| Selected Course Base (run scope) | Base picked for this run | WRKDPT | Single write; multi via SST681 |
| School Master | School directory | TBLSTR | Validation, name |
| Base Master | Course base directory | SGMBSE | Validation, name |
| User Profile Mapping | Profile to user number | MENUPRF | Authority identity |
| System Control | Header text | MENUCTL | Screen header |

---

## 12. Database Analysis

### 12.1 WRKDLC / WRKDPT -- Run Scope Work Files (update, auto-lock, multi-member)

WRKDLC keyed on school/store number (single provable field). WRKDPT keyed on base
number with dept/sub-dept/class/sub-class fields (zeroed for whole-base selection).
Both overridden to the per-run member; consumed by batch job STC665JQ; zapped on
cancel. Same physical work files as STC673 -- members differ per run.

### 12.2 TBLSTR / SGMBSE -- Reference Directories

Read for existence and display names of typed selections.

### 12.3 MENUPRF / MENUCTL / SCHUAL

MENUPRF maps profile to user number. MENUCTL supplies header (UC flag). SCHUAL file
definition is commented out in the staged source; the sales-team/staff authority check
is conditionally present (see 23.4).

### 12.4 ERD Diagram

> **Figure 4 -- ERD Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SELECTED_SCHOOL_RUN_SCOPE {
        num SchoolNumber PK
        char SelectedFlag
    }
    SELECTED_COURSE_BASE_RUN_SCOPE {
        num BaseNumber PK
        num DeptNumber
        num SubDeptNumber
        num ClassNumber
        num SubClassNumber
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolName
    }
    BASE_MASTER {
        num BaseNumber PK
        char BaseName
    }
    SELECTED_SCHOOL_RUN_SCOPE }o--|| SCHOOL_MASTER : "validates against"
    SELECTED_COURSE_BASE_RUN_SCOPE }o--|| BASE_MASTER : "validates against"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller start | (no user check) | MBRGET/ADDMBR/OVRDBF | Run member name |
| Screen init | SDS user ID | MENUPRF map; DATGET/DATE10 | User number; default month |
| Multi-select | Cmd 03 / 04 | SST632 / SST681 write members | WRKDLC / WRKDPT rows |
| Validation | All screen fields | TBLSTR, SGMBSE, SGM525, DAT506, DAT505, IDATE, DATCHG, SGM527 | Error messages or pass |
| Accept | Validated fields | WRTDTA writes | WRKDLC / WRKDPT rows; flags 'Y'/'N' |
| Submission | Params + member | MENU16 queue; SBMJOB STC665JQ | Batch job (now or scheduled) |

---

## 14. User Interface Analysis

### 14.1 SCRN1 (screen ID 'STC664')

Title: compile-time title 'Extract 6/12 Months Teaching Hours' (DDS TEXT is stale --
'Event performance reporting selection screen'). Fields: School Base (row 6: number
3Y 0B + name 40A), Course Base (row 8: number + name), Report Month As At (row 10,
YYYYMM, '(YYYYMM)' hint), Option (row 12, 1 char; legends '1.  6 Months Teaching
Hours' / '2. 12 Months Teaching Hours'), Run at Date (row 15, DD/MM/YYYY) and Run at
Time (row 17, HH:MM:SS). Error line row 21 (blink). Footer: 'Cmd 01 = Return', 'Cmd 03
= Multi School', 'Cmd 04 = Multi Course Base', 'Cmd 07 = Accept Selections'. Write
protection: school fields under indicator 22 (multi-selected), base fields under
indicator 24.

---

## 15. Reports

No report is produced by STC664 itself. The report output (6/12-month teaching hours)
is produced by batch job STC665JQ, which was not found in local staging. Unable to
determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| MBRGET | STC664CL | Generate work member name | Not found |
| ADDMBR | STC664CL | Create work members | Not found |
| ZAPMBR | STC664CL | Clear work members on cancel | Not found |
| MENU16 | STC664CL | Job queue selection (option 9322) | Available (CTLSRC) |
| MSGJOBQ | STC664CL | Job submission confirmation | Available (CTLSRC) |
| STC665JQ | STC664CL | Batch extraction job | Not found |
| DAT508 | STC664 (startup) | Current date retrieval | Not found |
| DAT507 | STC664 (startup/validation) | Date format conversion | Available (CTLSRC) |
| DATGET | STC664 (INIT) | System date | Available |
| DATCHG | STC664 (INIT/validation) | Date format split/convert | Available |
| DATE10 | STC664 (INIT) | Date with century | Available (CTLSRC) |
| DAT505 | STC664 (run date) | Century derivation | Available |
| DAT506 | STC664 (validation) | Year range check | Not found |
| SGM525 | STC664 (validation) | Date validity check | Not found |
| SGM527 | STC664 (CHKSTR) | School authority | Available |
| IDATE | STC664 (run date) | Date validation | Not found |
| SST632 | STC664 (Cmd03) | School multi-selection | Available |
| SST681 | STC664 (Cmd04) | Course-base multi-selection | Not found |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC664FM | STC664 | SCRN1 selection screen |

---

## 17. Error Handling

Compile-time ERR array (14 slots x 60 chars) plus DSC description records (3 slots).
Messages 01-12 are visible in the staged capture; ERR,11 ("At least one report must be
selected.") is defined but never referenced; slots 13-14 are not visible (capture ends
inside the table). Errors display on the blinking row-21 error line with cursor
positioning per field (indicators 21/23/27/28/31/32); nothing aborts the session except
cancel.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in the staged controller -- no SGM580 call (unlike every sibling module). See 23.4 and Known Gaps; live source must be re-read |
| School authority | SGM527 check on typed school (ERR,10); conditional on change-marker state |
| Identity | SDS user profile -> MENUPRF; unmapped = 0 = authority failure |
| Run isolation | Per-run work members; cancel zaps them |
| Submission control | Job queue chosen via MENU16 (option 9322) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> STC664CL[STC664CL controller]
    STC664CL --> MBRGET[MBRGET member name]
    STC664CL --> ADDMBR[ADDMBR create members]
    STC664CL --> STC664[STC664 selection screen]
    STC664CL --> MENU16[MENU16 job queue pick]
    STC664CL --> STC665JQ[STC665JQ batch job]
    STC664CL --> MSGJOBQ[MSGJOBQ confirmation]
    STC664CL --> ZAPMBR[ZAPMBR cancel cleanup]
    STC664 --> SST632[SST632 multi school]
    STC664 --> SST681[SST681 multi course base]
    STC664 --> UTILS[DAT508, DAT507, DATGET, DATCHG, DATE10, DAT505, DAT506, SGM525, SGM527, IDATE]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC664CL | MBRGET / ADDMBR / ZAPMBR | Work member lifecycle | Setup / cancel |
| STC664CL | STC664 | Selection screen | After setup |
| STC664CL | MENU16 / MSGJOBQ | Queue pick / confirmation | After accept |
| STC664CL | STC665JQ | Batch extraction | After accept |
| STC664 | SST632 / SST681 | Multi-selection | Cmd 03 / 04 |
| STC664 | DAT*/SGM525/SGM527/IDATE | Dates + authority | INIT / validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC664CL[STC664CL CLP] --> STC664[STC664 RPG]
    STC664 --> STC664FM[STC664FM DSPF]
    STC664 --> WRKDLC[WRKDLC work file update]
    STC664 --> WRKDPT[WRKDPT work file update]
    STC664 --> TBLSTR[TBLSTR PF]
    STC664 --> SGMBSE[SGMBSE PF]
    STC664 --> MENUPRF[MENUPRF PF]
    STC664 --> MENUCTL[MENUCTL PF]
    STC664CL --> STC665JQ[STC665JQ batch job]
    STC664 --> UTILS[MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, DAT utilities, SGM525, SGM527, IDATE, SST632, SST681]
```

---

## 21. Logical Architecture

Two-tier pattern: STC664CL is the controller (run isolation, job submission). STC664 is
a single-screen OPM RPG with four subroutines; it validates, writes selection rows to
per-run work members, and returns a result code. The extraction itself is a separate
batch program (STC665JQ) reading the work members -- the same submit-from-screen batch
pattern as STC673 (which shares the WRKDPT/WRKDLC work files).

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| RPG source lines | 483 (capture ends inside ERR table) |
| Subroutines | 4 (INIT, CHKSTR, CHKBSE, WRTDTA) |
| External program calls | 17 distinct programs (incl. controller's) |
| Files accessed | 6 active (+1 commented-out) |
| Error messages | 14 slots defined, 12 visible, 11 referenced |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Submit-from-screen batch | Screen collects parameters; SBMJOB with optional SCDDATE/SCDTIME; MSGJOBQ confirms |
| Multi-member run isolation | MBRGET/ADDMBR/OVRDBF/ZAPMBR keep concurrent runs apart |
| Dual selection paths | Single entry written by STC664; multi-select written directly by SST632/SST681 into the same member |
| 281112 option addition | The 6/12-month Option parameter and its validation were added by stamp 281112 TAYLH |
| 24076 behavioural change | Blank scope flag changed from 'A' (all) to 'N'; old blocks commented out, not removed |
| Sibling of STC673 | Nearly identical structure; STC673 replaces the Option with joined/terminated date filters |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC665JQ | Not found; the core extraction/averaging logic and report output are undocumented. |
| SST681, IDATE, DAT506, DAT508, SGM525 | Not found; marked "Not found" per batch rules. |
| MBRGET, ADDMBR, ZAPMBR | Library UNKNOWN per batch rules; marked "Not found" until confirmed. |
| WRKDPT/WRKDLC DDS | Not staged locally; field meanings derived from program usage only. |

### 23.4 Commented-out / Removed Code

| Location | Content | Note |
|---|---|---|
| STC664CL.CLP (whole file) | No RTVUSRPRF / SGM580 authentication block | Project notes record an SGM664CL auth quirk passing PRGNM 'SWS556' to SGM580 -- NOT present in the staged source. Either the note refers to a different member or the staged copy predates/postdates the auth addition. Live member must be re-read; documented verbatim from source here. |
| STC664.RPG line 15 | SCHUAL F-spec ('06032F*' prefix) | Commented out -- sales-team/staff file not declared |
| STC664.RPG lines 311-326, 350-366 | 'A' (all schools / all bases) blocks wrapped in ******* markers | Replaced by 'N' behaviour (stamp 24076) |
| STC664.RPG lines 389-402 | SCHUAL chain + SGM527 authority lines carry mixed comment/change markers (06032C, '---', '   |') | Exact active state ambiguous from the fixed-format capture; ERR,10 message and SGM527 call appear intended active per stamp 060312. Unable to determine from source code for the residual lines. |
| STC664CL.CLP line 43 | '/* GOTO INTERACT */' | Commented shortcut that would skip job submission |
| STC664FM.DSPF line 17 | TEXT 'Event performance reporting selection screen' | Stale reused-screen text; real title from TTL record |
| Staged capture end (line 483) | ERR table ends after message 12 (array declares 14 slots) | Capture truncation; messages 13-14 not visible |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Status |
|---|---|---|
| WRKDLC | School selections work file (update) | Not staged locally |
| WRKDPT | Course-base selections work file (update) | Not staged locally |
| TBLSTR | School Master | Not staged locally |
| SGMBSE | Base Master | Not staged locally |
| MENUPRF | User Profile Mapping | Available (staged in SGM534 folder) |
| MENUCTL | System Control | Available (CTLSRC) |
| SCHUAL | School User Authority | Not staged locally (definition commented out in source) |

### A.2 Programs

| Program | Role | Status |
|---|---|---|
| STC664CL | Controller | Available |
| STC664 | Selection screen | Available |
| MENU16 | Job queue pick | Available (CTLSRC) |
| MSGJOBQ | Submission confirmation | Available (CTLSRC) |
| DATGET | System date | Available |
| DATCHG | Date conversion | Available |
| DATE10 | Date with century | Available (CTLSRC) |
| DAT505 | Century derivation | Available |
| DAT507 | Date format | Available (CTLSRC) |
| SGM527 | School authority | Available |
| SST632 | Multi school | Available |
| STC665JQ | Batch extraction job | Not found |
| SST681 | Multi course base | Not found |
| IDATE | Date validation | Not found |
| DAT506 | Year range check | Not found |
| DAT508 | Current date | Not found |
| SGM525 | Date check | Not found |
| MBRGET | Member name | Not found |
| ADDMBR | Create member | Not found |
| ZAPMBR | Zap member | Not found |

### A.3 Display Files

| File | Program | Status |
|---|---|---|
| STC664FM | STC664 | Available |

### A.4 Printer Files

None (report output belongs to STC665JQ, not staged).

### A.5 Summary

| Category | Available | Not found / not staged | Total |
|---|---|---|---|
| Database Files | 2 | 5 | 7 |
| Programs | 10 | 9 | 19 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC664CL.CLP | CLP | 74 | 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\ |
| STC664.RPG | RPG OPM | 483 (truncated capture) | 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\ |
| STC664FM.DSPF | DDS DSPF | 105 | 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation from local staged sources (Business View v2, md only, diagrams as mermaid placeholders) |

---

## Appendix D: Program Call Matrix

### D.1 STC664CL (6 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | MBRGET | &MBR1 | Work member name |
| 2 | ADDMBR | 'WRKDPT', &MBR1 / 'WRKDLC', &MBR1 | Create work members |
| 3 | STC664 | &ASYM, &MSTR, &MBSE, &OPT, &XRUNDT, &XRUNTM, &CANCOD | Selection screen |
| 4 | MENU16 | 9322, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue selection |
| 5 | STC665JQ (via SBMJOB) | &ASYMC, &MSTR, &MBSE, &OPT, &MBR1 (+SCDDATE/SCDTIME) | Batch extraction |
| 6 | MSGJOBQ | 'STC665JQ  ' | Submission confirmation |
| 7 | ZAPMBR | 'WRKDPT  '/&MBR1, 'WRKDLC  '/&MBR1 | Cancel cleanup |

### D.2 STC664 (distinct callees)

| Call Site | Called Program | Purpose |
|---|---|---|
| Startup | DAT508 / DAT507 | Current date / conversion |
| INIT | DATGET / DATCHG / DATE10 / DAT507 | System date assembly; default month |
| Cmd 03 | SST632 | School multi-selection |
| Cmd 04 | SST681 | Course-base multi-selection |
| Month/date validation | SGM525 / DAT506 | Format and year range |
| Run date validation | DAT505 / IDATE / DAT506 / DATCHG | Century, validity, range, split |
| CHKSTR | SGM527 | School authority |

---

*End of STC664 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\*
*Document standard: Business View v2 | December 2026*
