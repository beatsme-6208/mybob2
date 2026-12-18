# STC673 -- Extract Teacher Info & 6 Mths Tching Avg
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
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 ERD Diagram | Entity relationship diagram | to be rendered separately (mermaid source in this doc and in STC673-ERD.md) |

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

STC673CL/STC673 is the interactive selection screen for the "Extract Teacher Info & 6
Mths Tching Avg" batch report. The user defines the extract scope -- School Base
(blank = all authorised schools, single entry or multi-select), Course Base (blank =
all, single entry or multi-select), Report Month As At (pre-filled with the current
month, cannot be future), Teachers Joined After/on and Teachers Terminated Before/on
dates (both mandatory) -- and optionally a scheduled Run at Date/Time. On Accept, the
controller creates per-run work members (WRKDLC for schools, WRKDPT for course bases),
stores the single selections, chooses a job queue interactively (MENU16 option 9322),
and submits batch job STC674JQ (immediately or scheduled). On Cancel, both work
members are zapped. The extraction logic itself lives in STC674JQ, which was not found
locally.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC673CL.CLP | CLP | 101 | BIBASSRC/SCSRC | Controller -- auth, work members, submit STC674JQ |
| STC673.RPG | OPM RPG | 554 | BIBASSRC/SCSRC | Selection screen, validation, work-file writes |
| STC673FM.DSPF | DDS DSPF | 114 | BIBASSRC/SCSRC | SCRN1 single selection screen |

### 1.2 Scope

This document covers all staged source members of the STC673 family and describes the
interfaces of every program it calls. STC674JQ (the batch extraction job), SST681,
IDATE, DAT506, DAT508, SGM525, MBRGET, ADDMBR, and ZAPMBR were not found in local
staging and are marked "Not found" per the batch availability rules.

---

## 2. Program Overview

### 2.1 STC673CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC673CL |
| Program Type | CL (Control Language) |
| Purpose | SGM580 auth; create per-run work members (MBRGET/ADDMBR + OVRDBF); call STC673; on CANCEL zap members; on ACCEPT pick job queue via MENU16(9322) and SBMJOB STC674JQ (immediate or scheduled); MSGJOBQ confirmation |
| Auth Check | SGM580; if CANCD2 not 'OK', silent exit |
| Notes | A commented 'GOTO INTERACT' shortcut exists (line 68), bypassing MENU16/job submission |

### 2.2 STC673 -- Selection Screen Program

| Attribute | Value |
|---|---|
| Program Name | STC673 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Purpose | Interactive scope selection; validation; write single selections to work files; return ACCEPT/CANCEL |
| Entry Parameters | WASYM (month as at), MTRNUM (school flag), MCRBSE (base flag), WJNTD8 (joined YMD), WTRMD8 (terminated YMD), WRUNDT, WRUNTM (run at), CANCOD (result) |
| Subroutines | INIT (defaults incl. current month), CHKSTR (school validation + authority), CHKBSE (base validation), WRTDTA (write work-file rows) |
| Files Accessed | TBLSTR (K), SGMBSE (K), MENUPRF (K), MENUCTL (UC), WRKDPT (UF, auto-lock), WRKDLC (UF, auto-lock); SCHUAL definition commented out |
| External Calls | DAT508, DAT507, DATGET, DATCHG, DATE10, DAT505, DAT506, SGM525, SGM527, IDATE, SST632, SST681 |
| Header Notes | Written 16 Aug 2007 (Janice Tay), "To allow user to multi-select Company"; stamp 060312 TAYLH: school-authority check addition |

### 2.3 STC673FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC673FM |
| Record Format | SCRN1 (single screen, KEEP; screen ID 'STC673') |
| DDS TEXT | 'Event performance reporting selection screen' (reused screen; real title from compile-time TTL record: 'Extract Teacher Info & 6 Mths Tching Avg') |
| Last Modified | 2007-08-16 by TAYLH (TS comment) |

---

## 3. Functional Specification

### 3.1 STC673CL -- Controller Flow

1. RTVUSRPRF; SGM580 ('SCH', profile, MINLVL=1, 'STC673'); silent exit unless 'OK'.
2. MBRGET returns a new member name; ADDMBR creates it in WRKDPT and WRKDLC; OVRDBF
   points both files at the member.
3. CALL STC673 with (month as at, school flag, base flag, joined date, terminated date,
   run date, run time, cancel code -- all initialized empty).
4. If CANCOD = 'CANCEL  ': ZAPMBR both members, end.
5. Else: DLTOVR *ALL; MENU16 with option 9322 returns the job queue; convert parameters
   to character form; if run date = 0 submit immediately (SCREEN1 path), else SBMJOB
   with SCDDATE/SCDTIME; then MSGJOBQ 'STC674JQ'.

### 3.2 STC673 -- Startup (INIT)

Sets flags MTRNUM/MCRBSE to 'N'; loads title text; gets the system date (DATGET +
DATCHG, then DATE10 + DAT507); pre-fills Report Month As At with the current system
year-month; maps the IBM i profile (from SDS) through MENUPRF to the user number (0 if
unmapped).

### 3.3 Selection Screen and Commands

SCRN1 fields: School Base (number + name), Course Base (number + name), Report Month
As At (YYYYMM), Teachers Joined After/on (DD/MM/YYYY), Teachers Terminated Before/on
(DD/MM/YYYY), Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS). Commands: Cmd01
Return (= F3 cancel), Cmd03 Multi School (SST632), Cmd04 Multi Course Base (SST681),
Cmd07 Accept Selections. Multi-select results write directly into the run's work
members and write-protect the single-entry fields showing 'Multi-selected'.

### 3.4 Validation Chain (Cmd 07 / Enter)

1. School (unless write-protected): exists in TBLSTR (ERR,1); user authorised (SGM527,
   ERR,10 -- conditional per change markers, see 23.4).
2. Course base (unless write-protected): exists in SGMBSE (ERR,9).
3. Month as at: non-zero (ERR,6); valid via SGM525 (ERR,7); year range via DAT506;
   <= system month (ERR,8).
4. Joined date: mandatory (ERR,12); DDMMYYYY (ERR,13); year range; convert to YYYYMMDD.
5. Terminated date: mandatory (ERR,14); DDMMYYYY (ERR,15); year range; convert to
   YYYYMMDD.
6. Run at Date/Time: both zero skips scheduling checks; else date mandatory (ERR,2),
   valid (DAT505 + IDATE, ERR,2), year range (DAT506 message), not before current date
   (ERR,3); time mandatory (ERR,4), valid HH:MM:SS within 00:00:00-23:59:59 (ERR,5),
   and later than now if the date is today (ERR,5).

### 3.5 Accept and Work-File Writes (WRTDTA)

On full validation: if school entry is not write-protected and a school number is
given, chain WRKDLC and write the row if absent; flag 'Y'. Blank school sets flag 'N'
(24076 change; the old 'A' = all-schools block is commented out). Same pattern for
course base into WRKDPT (base number with dept/sub-dept/class/sub-class zeroed);
blank sets flag 'N'. Then CANCOD = 'ACCEPT  ' and the program ends; the controller
submits STC674JQ with the parameters and member name.

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Dependencies |
|---|---|---|
| Controller (STC673CL) | Auth; run isolation; job submission | SGM580, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, STC674JQ |
| Scope Screen (STC673) | Field validation; flag/result handling | TBLSTR, SGMBSE, MENUPRF, MENUCTL |
| Authority Check (CHKSTR) | School authorisation | SGM527 (conditional SCHUAL) |
| Scope Writer (WRTDTA) | Work-member rows | WRKDLC, WRKDPT |
| Multi-Selection Delegates | Group selection | SST632, SST681 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC673CL authenticates and prepares per-run work members.
2. STC673 shows the selection screen with the current month pre-filled.
3. The user optionally multi-selects schools/bases (written straight to the work
   members) and fills in the scope fields.
4. Cmd 07 validates everything; on success the single selections are written and
   'ACCEPT  ' is returned.
5. The controller picks the job queue and submits STC674JQ (now or scheduled).
6. Cmd 01 cancels; the controller zaps both work members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option selected] --> B{School user auth min level 1}
    B -- fail --> Z[Silent exit]
    B -- pass --> C[Create run work members WRKDPT and WRKDLC]
    C --> D[Selection screen, month prefilled]
    D --> E{User action}
    E -- Cmd 03 --> F[Multi school selection writes WRKDLC member]
    F --> D
    E -- Cmd 04 --> G[Multi course base selection writes WRKDPT member]
    G --> D
    E -- Cmd 01 --> H[Return CANCEL]
    H --> I[Zap both work members]
    I --> Z
    E -- Cmd 07 --> J{Validate school, base, month, dates, run at}
    J -- error --> D
    J -- ok --> K[Write single selections, return ACCEPT]
    K --> L[Choose job queue via menu option 9322]
    L --> M{Run at date given}
    M -- yes --> N[Schedule STC674JQ with date and time]
    M -- no --> O[Submit STC674JQ immediately]
    N --> P[Message job queue confirmation]
    O --> P
    P --> Z
```

---

## 6. Decision Logic

### 6.1 Validation Summary

| Field | Conditions | Messages |
|---|---|---|
| School Base | Blank = skip; must exist; must be authorised | ERR,1 / ERR,10 |
| Course Base | Blank = skip; must exist | ERR,9 |
| Month As At | Non-blank; valid YYYYMM; <= system month | ERR,6 / ERR,7 / ERR,8 |
| Joined date | Mandatory; DDMMYYYY; year range | ERR,12 / ERR,13 |
| Terminated date | Mandatory; DDMMYYYY; year range | ERR,14 / ERR,15 |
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

(Embedded from STC673-Business-Rules-Wiki.md)

- **BR-001:** School User authentication required (SGM580, MINLVL=1, silent exit). Source: STC673CL.CLP lines 46-50.
- **BR-002:** Per-run work members: MBRGET name, ADDMBR in WRKDPT/WRKDLC, OVRDBF both. Source: STC673CL.CLP lines 55-59.
- **BR-003:** Cancel zaps both work members. Source: STC673CL.CLP lines 64-66, 99-101.
- **BR-004:** Accept submits STC674JQ with month, dates, flags, member name. Source: STC673CL.CLP lines 72-97.
- **BR-005:** Scheduled if Run at Date given, else immediate; MSGJOBQ confirmation. Source: STC673CL.CLP lines 84-97.
- **BR-006:** Job queue chosen via MENU16 option 9322. Source: STC673CL.CLP lines 73-77.
- **BR-007:** School Base blank = all authorised schools; typed value must exist (ERR,1) and be authorised (ERR,10, conditional). Source: STC673.RPG lines 440-473.
- **BR-008:** Course Base blank = all; typed value must exist (ERR,9). Source: STC673.RPG lines 477-492.
- **BR-009:** Month As At pre-filled current month; mandatory, valid, not future. Source: STC673.RPG lines 523-529, 116-159.
- **BR-010:** Joined date mandatory, DDMMYYYY, converted to YYYYMMDD. Source: STC673.RPG lines 163-196.
- **BR-011:** Terminated date mandatory, DDMMYYYY, converted. Source: STC673.RPG lines 201-234.
- **BR-012:** Cmd03 multi-school writes WRKDLC directly; field write-protected 'Multi-selected'. Source: STC673.RPG lines 79-93.
- **BR-013:** Cmd04 multi-base writes WRKDPT directly. Source: STC673.RPG lines 95-110.
- **BR-014:** Single school written once to WRKDLC; flag 'Y'; blank = 'N' (24076 change). Source: STC673.RPG lines 362-395.
- **BR-015:** Single base written once to WRKDPT; flag 'Y'; blank = 'N'. Source: STC673.RPG lines 397-435.
- **BR-016:** Run at Date valid and not past. Source: STC673.RPG lines 240-305.
- **BR-017:** Run at Time required when scheduled, valid, future if today. Source: STC673.RPG lines 307-344.
- **BR-018:** User number from SDS profile via MENUPRF; unmapped = 0. Source: STC673.RPG lines 60-62.
- **BR-019:** F3 = 'CANCEL  ', Cmd07 = 'ACCEPT  ' after validation and writes. Source: STC673.RPG lines 73-76, 348-353.
- **BR-020:** ERR,11 defined but unreferenced in staged logic. Source: STC673.RPG line 550.

---

## 9. User Stories

(Embedded from STC673-User-Stories.md)

- **US-001 | Secure, Isolated Runs** -- auth gate; per-run work members; cancel clears them. Covers BR-001..BR-003.
- **US-002 | Define the Teacher Population** -- school/base/month/date filters with full validation. Covers BR-007..BR-011.
- **US-003 | Multi-Select Schools and Course Bases** -- Cmd03/Cmd04 write group selections into the run's work members. Covers BR-012..BR-015.
- **US-004 | Run Now or Schedule** -- job queue choice; immediate or scheduled submission with date/time rules. Covers BR-004..BR-006, BR-016, BR-017.
- **US-005 | Cancel Without Leaving Data Behind** -- F3 zaps members, no job submitted. Covers BR-003, BR-019.

---

## 10. Validation Rules

See Business Rules Wiki section 6 (V-001 .. V-014). Summary: school existence/
authority (01/10); base existence (09); month blank/format/future (06/07/08); joined
date mandatory/format (12/13); terminated date mandatory/format (14/15); run date
invalid/past (02/03); run time required/invalid (04/05). ERR,11 unused.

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
Both overridden to the per-run member; consumed by batch job STC674JQ; zapped on
cancel.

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
| Controller start | IBM i profile | SGM580; MBRGET/ADDMBR/OVRDBF | Run member name |
| Screen init | SDS user ID | MENUPRF map; DATGET/DATE10 | User number; default month |
| Multi-select | Cmd 03 / 04 | SST632 / SST681 write members | WRKDLC / WRKDPT rows |
| Validation | All screen fields | TBLSTR, SGMBSE, SGM525, DAT506, DAT505, IDATE, DATCHG, SGM527 | Error messages or pass |
| Accept | Validated fields | WRTDTA writes | WRKDLC / WRKDPT rows; flags 'Y'/'N' |
| Submission | Params + member | MENU16 queue; SBMJOB STC674JQ | Batch job (now or scheduled) |

---

## 14. User Interface Analysis

### 14.1 SCRN1 (screen ID 'STC673')

Title: compile-time title 'Extract Teacher Info & 6 Mths Tching Avg' (DDS TEXT is stale
-- 'Event performance reporting selection screen'). Fields: School Base (row 5: number
3Y 0B + name 40A), Course Base (row 7: number + name), Report Month As At (row 9,
YYYYMM, '(YYYYMM)' hint), 'Exclude the following:' group with Teachers Joined After/on
(row 12, DD/MM/YYYY) and Teachers Terminated Before/on (row 13), Run at Date (row 16,
DD/MM/YYYY) and Run at Time (row 18, HH:MM:SS). Error line row 21 (blink). Footer:
'Cmd 01 = Return', 'Cmd 03 = Multi School', 'Cmd 04 = Multi Course Base', 'Cmd 07 =
Accept Selections'. Write protection: school fields under indicator 22 (multi-selected),
base fields under indicator 24.

---

## 15. Reports

No report is produced by STC673 itself. The report output (teacher info + 6-month
teaching-hours average) is produced by batch job STC674JQ, which was not found in
local staging. Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC673CL | School User auth (MINLVL=1) | Available |
| MBRGET | STC673CL | Generate work member name | Not found |
| ADDMBR | STC673CL | Create work members | Not found |
| ZAPMBR | STC673CL | Clear work members on cancel | Not found |
| MENU16 | STC673CL | Job queue selection (option 9322) | Available (CTLSRC) |
| MSGJOBQ | STC673CL | Job submission confirmation | Available (CTLSRC) |
| STC674JQ | STC673CL | Batch extraction job | Not found |
| DAT508 | STC673 (startup) | Current date retrieval | Not found |
| DAT507 | STC673 (startup/validation) | Date format conversion | Available (CTLSRC) |
| DATGET | STC673 (INIT) | System date | Available |
| DATCHG | STC673 (INIT/validation) | Date format split/convert | Available |
| DATE10 | STC673 (INIT) | Date with century | Available (CTLSRC) |
| DAT505 | STC673 (run date) | Century derivation | Available |
| DAT506 | STC673 (validation) | Year range check | Not found |
| SGM525 | STC673 (validation) | Date validity check | Not found |
| SGM527 | STC673 (CHKSTR) | School authority | Available |
| IDATE | STC673 (run date) | Date validation | Not found |
| SST632 | STC673 (Cmd03) | School multi-selection | Available |
| SST681 | STC673 (Cmd04) | Course-base multi-selection | Not found |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC673FM | STC673 | SCRN1 selection screen |

---

## 17. Error Handling

Compile-time ERR array (15 slots x 60 chars) plus DSC description records (3 slots).
All 15 messages are visible in the staged source; ERR,11 ("At least one report must be
selected.") is defined but never referenced. Errors display on the blinking row-21
error line with cursor positioning per field (indicators 21/23/27/28/29/31/32); nothing
aborts the session except cancel.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, area 'SCH', MINLVL=1, PRGNM='STC673'; silent exit on failure |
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
    MENU[Menu] --> STC673CL[STC673CL controller]
    STC673CL --> SGM580[SGM580 auth gate]
    STC673CL --> MBRGET[MBRGET member name]
    STC673CL --> ADDMBR[ADDMBR create members]
    STC673CL --> STC673[STC673 selection screen]
    STC673CL --> MENU16[MENU16 job queue pick]
    STC673CL --> STC674JQ[STC674JQ batch job]
    STC673CL --> MSGJOBQ[MSGJOBQ confirmation]
    STC673CL --> ZAPMBR[ZAPMBR cancel cleanup]
    STC673 --> SST632[SST632 multi school]
    STC673 --> SST681[SST681 multi course base]
    STC673 --> UTILS[DAT508, DAT507, DATGET, DATCHG, DATE10, DAT505, DAT506, SGM525, SGM527, IDATE]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC673CL | SGM580 | Authentication | Entry |
| STC673CL | MBRGET / ADDMBR / ZAPMBR | Work member lifecycle | Setup / cancel |
| STC673CL | STC673 | Selection screen | After setup |
| STC673CL | MENU16 / MSGJOBQ | Queue pick / confirmation | After accept |
| STC673CL | STC674JQ | Batch extraction | After accept |
| STC673 | SST632 / SST681 | Multi-selection | Cmd 03 / 04 |
| STC673 | DAT*/SGM525/SGM527/IDATE | Dates + authority | INIT / validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC673CL[STC673CL CLP] --> STC673[STC673 RPG]
    STC673 --> STC673FM[STC673FM DSPF]
    STC673 --> WRKDLC[WRKDLC work file update]
    STC673 --> WRKDPT[WRKDPT work file update]
    STC673 --> TBLSTR[TBLSTR PF]
    STC673 --> SGMBSE[SGMBSE PF]
    STC673 --> MENUPRF[MENUPRF PF]
    STC673 --> MENUCTL[MENUCTL PF]
    STC673CL --> STC674JQ[STC674JQ batch job]
    STC673 --> UTILS[SGM580, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, DAT utilities, SGM525, SGM527, IDATE, SST632, SST681]
```

---

## 21. Logical Architecture

Two-tier pattern: STC673CL is the controller (auth, run isolation, job submission).
STC673 is a single-screen OPM RPG with four subroutines; it validates, writes selection
rows to per-run work members, and returns a result code. The extraction itself is a
separate batch program (STC674JQ) reading the work members -- a classic submit-from-
screen batch pattern shared across the system (cf. SGM574CL/SGM594CL).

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
| RPG source lines | 554 |
| Subroutines | 4 (INIT, CHKSTR, CHKBSE, WRTDTA) |
| External program calls | 19 distinct programs (incl. controller's) |
| Files accessed | 6 active (+1 commented-out) |
| Error messages | 15 defined, 14 referenced (ERR,11 unused) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Submit-from-screen batch | Screen collects parameters; SBMJOB with optional SCDDATE/SCDTIME; MSGJOBQ confirms |
| Multi-member run isolation | MBRGET/ADDMBR/OVRDBF/ZAPMBR keep concurrent runs apart |
| Dual selection paths | Single entry written by STC673; multi-select written directly by SST632/SST681 into the same member |
| 24076 behavioural change | Blank scope flag changed from 'A' (all) to 'N'; old blocks commented out, not removed |
| Flag hand-off | Scope flags MTRNUM/MCRBSE passed to the batch job alongside the member name |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC674JQ | Not found; the core extraction/averaging logic and report output are undocumented. |
| SST681, IDATE, DAT506, DAT508, SGM525 | Not found; marked "Not found" per batch rules. |
| MBRGET, ADDMBR, ZAPMBR | Library UNKNOWN per batch rules; marked "Not found" until confirmed. |
| WRKDPT/WRKDLC DDS | Not staged locally; field meanings derived from program usage only. |

### 23.4 Commented-out / Removed Code

| Location | Content | Note |
|---|---|---|
| STC673.RPG line 14 | SCHUAL F-spec ('06032F*' prefix) | Commented out -- sales-team/staff file not declared |
| STC673.RPG lines 379-394, 418-434 | 'A' (all schools / all bases) blocks wrapped in ******* markers | Replaced by 'N' behaviour (stamp 24076) |
| STC673.RPG lines 457-470 | SCHUAL chain + SGM527 authority lines carry mixed comment/change markers (06032C, '---', '   |') | Exact active state ambiguous from the fixed-format capture; ERR,10 message and SGM527 call appear intended active per stamp 060312. Unable to determine from source code for the residual lines. |
| STC673CL.CLP line 68 | '/* GOTO INTERACT */' | Commented shortcut that would skip job submission |
| STC673FM.DSPF line 17 | TEXT 'Event performance reporting selection screen' | Stale reused-screen text; real title from TTL record |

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
| STC673CL | Controller | Available |
| STC673 | Selection screen | Available |
| SGM580 | Auth gate | Available |
| MENU16 | Job queue pick | Available (CTLSRC) |
| MSGJOBQ | Submission confirmation | Available (CTLSRC) |
| DATGET | System date | Available |
| DATCHG | Date conversion | Available |
| DATE10 | Date with century | Available (CTLSRC) |
| DAT505 | Century derivation | Available |
| DAT507 | Date format | Available (CTLSRC) |
| SGM527 | School authority | Available |
| SST632 | Multi school | Available |
| STC674JQ | Batch extraction job | Not found |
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
| STC673FM | STC673 | Available |

### A.4 Printer Files

None (report output belongs to STC674JQ, not staged).

### A.5 Summary

| Category | Available | Not found / not staged | Total |
|---|---|---|---|
| Database Files | 2 | 5 | 7 |
| Programs | 11 | 9 | 20 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC673CL.CLP | CLP | 101 | 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\ |
| STC673.RPG | RPG OPM | 554 | 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\ |
| STC673FM.DSPF | DDS DSPF | 114 | 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation from local staged sources (Business View v2, md only, diagrams as mermaid placeholders) |

---

## Appendix D: Program Call Matrix

### D.1 STC673CL (7 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'STC673', &CANCD2, &STRNUM, &SPELVL | School User authentication |
| 2 | MBRGET | &MBR1 | Work member name |
| 3 | ADDMBR | 'WRKDPT', &MBR1 / 'WRKDLC', &MBR1 | Create work members |
| 4 | STC673 | &ASYM, &MSTR, &MBSE, &JNTDT, &TRMDT, &XRUNDT, &XRUNTM, &CANCOD | Selection screen |
| 5 | MENU16 | 9322, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue selection |
| 6 | STC674JQ (via SBMJOB) | &ASYMC, &JNTDTC, &TRMDTC, &MSTR, &MBSE, &MBR1 (+SCDDATE/SCDTIME) | Batch extraction |
| 7 | MSGJOBQ | 'STC674JQ  ' | Submission confirmation |
| 8 | ZAPMBR | 'WRKDPT  '/&MBR1, 'WRKDLC  '/&MBR1 | Cancel cleanup |

### D.2 STC673 (distinct callees)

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

*End of STC673 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\*
*Document standard: Business View v2 | December 2026*
