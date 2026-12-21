# SST231 -- Extract Data For Email Blast
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A |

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

**Extract Data For Email Blast** (menu S627) is a selection front-end for a batch
extraction job. The user scopes the extraction by school (single, multi, or all
authorised), course unit (single, multi, or all) and active month range (From/To in
YYYYMM), chooses exactly one consent option (consent to receive marketing emails, or all
records including not-consent), answers the duplicate-elimination question (Y/N), and
optionally enters a run-at date/time to schedule the run. On Accept, the selection
records are written to per-session work files and the controller submits the extraction
job (SST232JQ) to the job queue resolved from system control option 9322 -- immediately,
or at the scheduled date/time -- and reports the job queue status via MSGJOBQ.

The extraction itself (student name and email, self or guardian's, filtered by the
marketing consent flags: cumulative flags 1, 2, 5, 6 = consent, all = not-consent;
students with student end date = 0 only) is performed by SST232JQ, which is not staged;
its behaviour is "Unable to determine from source code."

There is no SGM580/GETUSR authorisation call in the staged entry path. In-program, a
single-entered school must pass the user-school link check and, after that, the
cross-school authorisation check: program SGM527 is called with the user number and the
school code, and a not-authorised result raises error 16 ("You are not authorised to
access this school.") and re-prompts (change ID 29022; the SGM527 call and its result
test are active code -- only the preceding SCHUAL chain is commented out, see BR-008).
Access is otherwise enforced by the calling menu, IBM i object authority, and the
in-program record checks (menu control record, per-user preference record, user-school
link record).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST231CL.CLP | 83 | Controller: work-file member setup, run SST231, job queue lookup, SBMJOB of SST232JQ (immediate or scheduled), MSGJOBQ, cleanup |
| SST231.RPG | 529 | Main program: entry screen, scope validation, month/option/schedule validation, work-file build, ACCEPT/CANCEL return |
| SST231FM.DSPF | 130 | Display file: single record format SCRN1 (entry screen, 24x80) |

### 1.2 Scope

In scope: the controller call chain, the entry screen and all its validations, the
multi-selection command handling, the work-file selection build, the job submission and
job queue status report, and the cancellation cleanup.
Out of scope / not traceable: the internal behaviour of SST232JQ (extraction job),
SST632 / SST633 (multi-selection programs), MENU16 (system control lookup), and the
un-staged date utilities (SGM525, DAT505, DAT506, DATGET, DATCHG, IDATE) -- "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SST231CL (CLP, controller)

1. Declares variables: work-file member name (&MBR1), multi-store flag (&MSTR), multi
   course unit flag (&MCRSEU), From/To month numeric (&FRYM/&TOYM) and character
   (&FRYMC/&TOYMC) forms, run-at date/time (&XRUNDT/&XRUNTM) and schedule character
   forms (&XSCHDT/&XSCHTM), cancel code (&CANCOD), options (&OPT1, &OPT2), no-duplicate
   flag (&NODUP), and the job queue lookup variables (&CTLQS, &CTLQDS, &CTLQST,
   &CTLQNV, &CTLQED, &CTLQAL, &RUNQ).
2. CALL MBRGET -> &MBR1 (free work-file member name).
3. CALL ADDMBR 'WRKDPT' &MBR1; CALL ADDMBR 'WRKLC' &MBR1 (add members to the course
   unit and school selection work files).
4. OVRDBF FILE(WRKLC) MBR(&MBR1); OVRDBF FILE(WRKDPT) MBR(&MBR1) (override both files
   to the session member).
5. CALL SST231 PARM(&MSTR &MCRSEU &FRYM &TOYM &XRUNDT &XRUNTM &CANCOD &OPT1 &OPT2
   &NODUP) -- all initialised blank/zero; SST231 fills them.
6. If &CANCOD = 'CANCEL  ' -> label END1 (cleanup) -> END.
7. CHGVAR &CTLQS = 9322; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED
   &CTLQAL); &RUNQ = &CTLQAL (job queue name from the alphabetic value).
8. CHGVAR &FRYMC = &FRYM; CHGVAR &TOYMC = &TOYM (character forms for the job).
9. If &XRUNDT = 0: SBMJOB CMD(CALL PGM(SST232JQ) PARM(&FRYMC &TOYMC &MSTR &MCRSEU
   &OPT1 &OPT2 &NODUP &MBR1)) JOB(SST232JQ) JOBQ(&RUNQ) (immediate).
   Otherwise: CHGVAR &XSCHDT/&XSCHTM from the run-at date/time; SBMJOB the same command
   with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (scheduled).
10. CALL MSGJOBQ 'SST232JQ' (report the job queue status messages).
11. END1: DLTOVR FILE(*ALL); CALL ZAPMBR 'WRKLC  ' &MBR1; CALL ZAPMBR 'WRKDPT  '
    &MBR1.
12. END: DLTOVR FILE(*ALL); ENDPGM.

### 2.2 SST231 (RPG, main program)

A fixed-format OPG display program (single screen SCRN1). It:

- initialises the cancel code to 'CANCEL';
- chains the menu control record (MENUCTL, key 1, no failure branch);
- chains the per-user preference record (MENUPRF) by the signed-in user ID; the two
  Z-ADD variants handle the found/not-found cases for the internal user number (INUSR#);
- runs the INIT subroutine: defaults (title, labels, From month = current YYYYMM,
  system date/century via DATGET/DATCHG/DATE10/DAT507);
- runs the EXFMT entry loop (START tag) with all input validation (sections 3, 6, 10):
  - Cmd 01 (Return) -> 'CANCEL', END;
  - Cmd 02 (Multi School) -> CALL SST632, lock/label the school field;
  - Cmd 04 (Multi Course Unit) -> CALL SST633, lock/label the course unit field;
  - CHKSTR (school link and SGM527 cross-school validation, single mode);
  - CHKCRU (course unit and course validation, single mode);
  - active month From/To validation (SGM525 format, DAT506 year range, ordering);
  - consent option validation (X/blank, at least one, not both);
  - duplicate flag validation (Y/N);
  - run-at date/time validation (DAT505, IDATE, DAT506, DATCHG, system time);
  - Cmd 07 (Accept Selections) -> EXSR WRTDTA, 'ACCEPT', END;
- WRTDTA writes the single-mode school record (WRKLC) and course unit record (WRKDPT,
  selectors zeroed) to the session work files;
- returns with 'ACCEPT' or 'CANCEL'.

Subroutines: WRTDTA (work-file build), CHKSTR (school link check), CHKCRU (course unit
check), INIT (defaults and system date).

### 2.3 SST231FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry screen (24x80, *DS3, CHGINPDFT(CS), MSGLOC 24, PRINT): program label 'SST231', system date/time banner, title "Active Student Name/Email Download", school number + label, course unit code + label, active month From/To (YYYYMM), the two consent options, duplicate flag (Y/N), run-at date (DD/MM/YYYY) and time (HH:MM:SS), red error line at row 21, command hints: Cmd 01 Return, Cmd 02 Multi School, Cmd 04 Multi Course Unit, Cmd 07 Accept Selections. Notice at row 9: "Only select student end date = 0". |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the title "Active Student Name/Email Download",
and the input fields: school number (with name label), course unit code (with
description label), active month From/To (YYYYMM), the two record selection options
(consent / all including not-consent), the "Eliminates duplicate Student#" flag (Y/N),
and the optional run-at date and time. The notice "Only select student end date = 0"
reminds the user of the target population.

Validation order per screen entry:

1. Cmd 01 (Return): end with 'CANCEL'; nothing is submitted.
2. Cmd 02 (Multi School): open SST632; on selection, lock the school number field and
   show "Multi-selected"; otherwise show "(Blank = all authorised schools)".
3. Cmd 04 (Multi Course Unit): open SST633; on selection, lock the course unit field
   and show "Multi-selected"; otherwise show "(Blank = all)".
4. School validation (single mode only): the school must have a user-school link record
   (error 01) and must pass the SGM527 cross-school authorisation check (error 16).
5. Course unit validation (single mode only): the course unit must exist (error 02) and
   carry an existing course (error 17).
6. Active month From/To validation (errors 09, 10, 18).
7. Consent option validation (errors 04, 03, 19).
8. Duplicate flag validation (error 20).
9. Run-at date/time validation (errors 05, 06, 07, 08).
10. Cmd 07 (Accept Selections): write the single-mode selections to the work files,
    return 'ACCEPT'.

### 3.2 Multi-Selection Commands

- **Cmd 02 (Multi School):** CALL SST632 with a blank input parameter; it returns 'Y' in
  the multi-store flag when one or more stores are selected. The selected stores are
  recorded in the school selection work file by the selection program under the same
  session override (the controller has overridden the file for the session). The school
  number field becomes write-protected and the label shows "Multi-selected". If nothing
  is selected the field is unlocked, the label shows "(Blank = all authorised schools)"
  and the flag is 'N'.
- **Cmd 04 (Multi Course Unit):** CALL SST633 similarly; selected course units are
  recorded in the course unit selection work file. Field locked with "Multi-selected"
  on selection; otherwise "(Blank = all)" and flag 'N'. The course unit work file is
  explicitly unlocked after the call.

SST632 and SST633 are not staged; their internal behaviour is "Unable to determine from
source code."

### 3.3 Acceptance And Job Submission

On Cmd 07, WRTDTA writes (single mode only, i.e. when the corresponding field is not
write-protected):

- School: if a school number was entered, one record to the school selection work file
  (school number, multi-store flag 'Y' on the record); if none, the multi-store flag is
  'N' (all authorised schools).
- Course unit: if a course unit was entered, one record to the course unit selection
  work file with the course unit number and zeroed department / sub-department / class /
  sub-class selectors (all of that course unit); if none, the multi course unit flag is
  'N' (all).

The cancel code is set to 'ACCEPT' and the program returns. The controller then:
resolves the job queue from system control option 9322 (MENU16, alphabetic value),
submits job SST232JQ with the eight parameters (From month, To month, multi-store flag,
multi course unit flag, consent flag, not-consent flag, no-duplicate flag, session
work-file member name), with SCDDATE/SCDTIME when a run-at date was entered, and
reports via MSGJOBQ. The work-file member is kept (not zapped) so the job can read the
selections.

### 3.4 Cancellation

Cmd 01 sets 'CANCEL'. The controller removes all file overrides (DLTOVR *ALL) and zaps
both work-file members (WRKLC, WRKDPT); no job is submitted.

## 4. Logical Application Structure

```
Menu S627
  +-- SST231CL (controller)
      +-- MBRGET ................ session work-file member name
      +-- ADDMBR x2 ............. add members to WRKDPT / WRKLC
      +-- OVRDBF x2 ............. override both work files to the member
      +-- SST231 ................ main selection program
      |     +-- MENUCTL / MENUPRF ... control and per-user record setup
      |     +-- SST632 .............. multi-school selection (Cmd 02)
      |     +-- SST633 .............. multi course unit selection (Cmd 04)
      |     +-- TBLSTR / SGMCCUL1 / SGMCCT ... scope validation
      |     +-- DATE10, DAT507, DATGET, DATCHG, DAT505, DAT506, SGM525, IDATE ... date handling
      |     +-- WRKLC / WRKDPT ...... selection work file build (Cmd 07)
      +-- MENU16 ................ job queue lookup (system control option 9322)
      +-- SBMJOB SST232JQ ....... submit extraction job (immediate or scheduled)
      +-- MSGJOBQ ............... job queue status report
      +-- DLTOVR *ALL ........... remove overrides
      +-- ZAPMBR x2 (cancel) .... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which prepares a per-session work-file member for the two
selection work files and runs the selection program. The user defines the school scope
(single, multi via SST632, or all), the course unit scope (single, multi via SST633, or
all), the active month range, exactly one consent option, the duplicate flag, and
optionally a run-at date/time. Every entry is validated as described in section 10; a
single-entered school is gated by the user-school link record and, after that, by the
active cross-school SGM527 authorisation check (a not-authorised result shows error 16
and re-prompts). On Accept, the single-mode
selections are written to the work files (multi-mode rows were already written by the
selection programs), and the program returns 'ACCEPT'. The controller resolves the job
queue from system control option 9322, submits job SST232JQ with the selection
parameters and the session member name -- immediately, or scheduled at the run-at
date/time -- and reports the job queue status via MSGJOBQ. On Return, the controller
zaps the work-file members and ends without submitting anything.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow** (mermaid source below; rendered image to be created
> separately)

```mermaid
flowchart TD
    A[Menu S627 Extract Data For Email Blast] --> B[Controller SST231CL]
    B --> C[Obtain free member, add and override session work file members]
    C --> D[Run SST231 selection program]
    D --> E[MENUCTL control chain, per-user MENUPRF record setup]
    E --> F[Entry screen: school, course unit, active months, consent option, no-duplicate flag, run at date/time]
    F --> G{Cmd 01 Return}
    G -- yes --> H[Status CANCEL]
    H --> I[Remove overrides, zap work file members, end]
    G -- no --> J{Cmd 02 or Cmd 04 pressed}
    J -- yes --> K[Open SST632 multi school or SST633 multi course unit, lock field, label Multi-selected]
    K --> F
    J -- no --> L{All entry validations pass}
    L -- no --> M[Show error, re-enter]
    M --> F
    L -- yes --> N{Cmd 07 Accept Selections}
    N -- no --> F
    N -- yes --> O[Write single school and course unit selections to work files, status ACCEPT]
    O --> P[Controller resolves job queue from system control option 9322 via MENU16]
    P --> Q{Run at date entered}
    Q -- no --> R[Submit job SST232JQ to job queue immediately]
    Q -- yes --> S[Submit job SST232JQ scheduled at run at date and time]
    R --> T[MSGJOBQ reports job queue status]
    S --> T
    T --> U[Remove overrides, keep work file member for the job, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False/other branch |
|---|---|---|---|
| D1 | Access (no SGM580/GETUSR in staged path) | calling menu + object authority | not applicable |
| D2 | MENUCTL control record chain (key 1) | MENUCTL | no failure branch in staged code |
| D3 | Per-user preference record found | MENUPRF chain (97) | internal user number zeroed |
| D4 | Cmd 01 Return pressed | command key | 'CANCEL', END |
| D5 | Cmd 02: multi-store selection returned 'Y' | SST632 return | field unlocked, "all authorised schools" |
| D6 | Cmd 04: multi course unit selection returned 'Y' | SST633 return | field unlocked, "all" |
| D7 | School link record found (single mode, number entered) | TBLSTR chain by internal user number + school number | error 01, re-enter |
| D7a | Cross-school authorisation passed (single mode, link found) | SGM527 call (user number, school code, result flag) | error 16, re-enter |
| D8 | Course unit found and course exists (single mode, code entered) | SGMCCUL1 chain, then SGMCCT chain | error 02 / 17, re-enter |
| D9 | Active month From non-zero, valid month, in year range | SGM525 / DAT506 | error 09 / 10, re-enter |
| D10 | Active month To non-zero, valid month, in year range | SGM525 / DAT506 | error 09 / 10, re-enter |
| D11 | To month >= From month | comparison | error 18, re-enter |
| D12 | Options are X/blank, at least one marked, not both | user input | error 04 / 03 / 19, re-enter |
| D13 | Duplicate flag is Y or N | user input | error 20, re-enter |
| D14 | Run-at date/time valid (or both zero = immediate) | DAT505 / IDATE / DAT506 / DATCHG / system date-time | error 05 / 06, re-enter |
| D15 | Run-at time valid (required with date; range; future if today) | user input / system time | error 07 / 08, re-enter |
| D16 | Cmd 07 Accept Selections pressed | command key | WRTDTA, 'ACCEPT', END |
| D17 | Controller: cancel code 'ACCEPT' | CANCOD | if 'CANCEL': zap members, end |
| D18 | Controller: run-at date non-zero | &XRUNDT | zero: immediate SBMJOB; else scheduled SBMJOB |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Workspace prepared (member added, overrides set) |
| Workspace prepared | SST231 start | Entry screen |
| Entry screen | Cmd 01 Return | Ended with 'CANCEL' (members zapped, no job) |
| Entry screen | validation failure | Entry screen (error shown, field(s) protected) |
| Entry screen | Cmd 02 / Cmd 04 | Multi-selection open (SST632 / SST633) |
| Multi-selection | return with selection | Entry screen (field locked, "Multi-selected") |
| Multi-selection | return without selection | Entry screen ("all" label, field unlocked) |
| Entry screen | all validations pass + Cmd 07 | Accepted ('ACCEPT') |
| Accepted | run-at date blank | Job submitted immediately (MSGJOBQ reported) |
| Accepted | run-at date entered | Job scheduled at run-at date/time (MSGJOBQ reported) |
| Job submitted / Ended | controller cleanup | Ended (overrides removed; member kept on accept, zapped on cancel) |

## 8. Business Rules

(Embedded in full from `SST231-Business-Rules-Wiki.md`.)

### BR-001: No Standard Program Authorisation Gate In The Staged Entry Path
The controller CLP and the RPG contain no SGM580 or GETUSR authorisation call. Access
is enforced by the calling menu and IBM i object authority, plus the in-program record
checks described in BR-002 to BR-008. No PRGNM/min-level pattern is present in this
module's staged entry path.
Source: SST231CL.CLP (entire file, no SGM580/GETUSR call); SST231.RPG (no SGM580/
GETUSR call).

### BR-002: Menu Control Record Is Chained At Entry
At program start the program opens the menu control file, chains the control record
(key 1) and closes the file. No branch tests the chain result, so the entry screen is
presented even if the control record is absent; the practical effect of this chain is
not determinable from the staged source.
Source: SST231.RPG lines 49-51.

### BR-003: A Per-User Preference Record Supplies The Internal User Number
The program chains the per-user preference record (MENUPRF) by the signed-in user ID.
The listing shows two variants: when the record is found a Z-ADD to the user preference
record is issued; when it is not found the internal user number is zeroed (a new user
starts with no school links). The internal user number is the first part of the school
link key used in BR-007. The exact runtime effect of the two Z-ADD variants cannot be
fully established from the listing (the file is opened for input only; see Known Gaps).
Source: SST231.RPG lines 53-55; I-spec lines 28-29.

### BR-004: A Per-Session Work File Member Is Created, Then Removed Or Handed Over
The controller obtains a free member name (MBRGET), adds a member to the course unit
selection work file (WRKDPT) and to the school selection work file (named WRKLC in the
CLP; the RPG file specification names it WRKDLC -- see Known Gaps), and overrides both
files to that member. On cancel, all overrides are removed and both members are zapped.
On accept, overrides are removed but the members are kept, and the member name is passed
as a parameter to the submitted job so the job reads the same selection records.
Source: SST231CL.CLP lines 36-40, 42-43, 65-77, 79-82.

### BR-005: School Scope Is Single, Multi, Or All
- Single: the user enters a school number (3 digits); the school name is displayed
  against it.
- Multi (Cmd 02): the program calls SST632 (multi-store selection; not staged). If one
  or more stores come back selected, the school number field is locked, the label shows
  "Multi-selected", and the selected stores are recorded in the school selection work
  file by the selection program under the same session override.
- All: when nothing is selected (the multi call returns 'N' or the field is blank), the
  label shows "(Blank = all authorised schools)" and the multi-store flag returned to
  the job is 'N' (meaning all authorised schools).
Source: SST231.RPG lines 73-87, 352-368; SST231FM.DSPF (school field row 4, Cmd 02 hint
row 24); DSC label texts (RPG lines 506-508).

### BR-006: Course Unit Scope Is Single, Multi, Or All
- Single: the user enters an 8-character course unit code; the course unit description
  is displayed against it.
- Multi (Cmd 04): the program calls SST633 (multi course unit selection; not staged).
  If course units come back selected, the course unit field is locked, the label shows
  "Multi-selected", and the selections are recorded in the course unit selection work
  file by the selection program.
- All: blank / not selected means all course units; the multi course unit flag returned
  to the job is 'N'.
Source: SST231.RPG lines 89-102, 370-392; DSC label text "(Blank = all)".

### BR-007: A Single-Entered School Must Be Linked To The User
In single-school mode the entered school number is chained to the school master file
keyed by the user's internal user number plus the school number (TBLSTR). If no link
record is found, the error "School code does not exist." is shown and the entry is
re-requested. If found, the school name is displayed in the label. A school with no
link record for the user therefore cannot be selected in single mode.
Source: SST231.RPG lines 397-431 (CHKSTR); F-spec TBLSTR keyed.

### BR-008: The Cross-School Authorisation Check (SGM527) Is Active
In single-school mode, after the user-school link record is found (BR-007), the school
validation subroutine calls program SGM527 (purpose per its staged header: "Check
authorised school access authority") with the user's internal user number, the entered
school code, and a one-character result flag (call-site comment: "Y-OK,N-Err"). If the
result flag is 'Y' the school error indicator is cleared; otherwise the error "You are
not authorised to access this school." (text 16) is displayed and the entry is
re-requested. A 5-column change ID 29022 is visible on the affected lines in the
listing; the CALL, its parameters, and the result test are active code (column 7 is
blank on those lines), so the cross-school check is enforced.
Anomaly: the block that precedes the call -- the CHAIN to the school user
authorisation file SCHUAL keyed by the same user number + school code, its found-test,
and the clearing of the result flag -- is commented out (column 7 = '*'), lines 415-417.
As staged, SGM527 is therefore called unconditionally whenever the TBLSTR link chain
succeeds. SST231 itself does not access SCHUAL in active code (the file is opened by
SGM527 per its own staged source); the SCHUAL DDS is not staged.
Source: SST231.RPG lines 415-428 (commented lines 415-417; active CALL SGM527 lines
418-421; active result test and error branch lines 422-428); ERR text 16 (line 525);
SGM527 header (01_SOURCE_FILE/_SUBPROGRAMS/SGM527.rpg).

### BR-009: A Single-Entered Course Unit Must Exist And Carry A Course
In single course-unit mode the course unit code must be found in the course unit lookup
file (else error 02 "Course unit does not exist."), and the course code carried by the
found record must exist in the course master (else error 17 "Course code does not exist
for course unit selected."). The course unit description is displayed in the label.
Source: SST231.RPG lines 435-459 (CHKCRU; CHAIN SGMCCUL1, then CHAIN SGMCCT).

### BR-010: Active Month From And To Are Mandatory, Valid Months, In Year Range, Ordered
Both active month fields are entered as YYYYMM. Each must be non-zero (error 09 "Active
month must not be blank !"), must form a valid calendar month (the 1st of the month is
built and must pass the date format check, else error 10 "Active month must be in YYYYMM
format."), and must be within the allowed year range (DAT506 check; the utility's error
message is displayed). The To month must be >= the From month (error 18 "Active Month To
must be >= Active Month From"). The From month defaults to the current month (system
date, YYYYMM part).
Source: SST231.RPG lines 107-189, 494-500; ERR texts 09, 10, 18.

### BR-011: Exactly One Consent Option May Be Marked
The two record selection options (row 11: CONSENT to receive marketing emails; row 12:
ALL records including NOT CONSENT) each accept 'X' or blank only (else error 04 "Please
use 'X' only"). At least one must be marked (else error 03 "At least one option must be
selected."), and both must not be marked (else error 19 "You CANNOT select BOTH options
!!"). The two flags are passed to the extraction job as separate parameters.
Source: SST231.RPG lines 191-215; SST231FM.DSPF lines 101-121; ERR texts 03, 04, 19.

### BR-012: Consent Semantics Per The Program Header (Applied By The Extraction Job)
Per the SST231 header comment: the Consent option extracts the marketing consent
records (file SSMAIL) with cumulative flags 1, 2, 5, 6; the Not-Consent option extracts
ALL SSMAIL records. The extracted data is the student name and email (self or
guardian's). The actual filter logic resides in the extraction job program SST232JQ,
which is not staged; the exact extraction behaviour is "Unable to determine from source
code."
Source: SST231.RPG header lines 5-10.

### BR-013: Only Students With Student End Date Zero Are In Scope (Screen Notice)
The screen carries the notice "Only select student end date = 0" (row 9), i.e. the
extraction is scoped to students whose student end date is zero (no end date). The
enforcement of this filter is in the extraction job (not staged): "Unable to determine
from source code." from the staged source.
Source: SST231FM.DSPF line 129.

### BR-014: The Duplicate-Student Flag Must Be Y Or N
The "Eliminates duplicate Student#" flag must be answered Y or N (else error 20 "For
Eliminates duplicate Rec pls select Y/N."). The flag is passed to the extraction job;
the de-duplication behaviour itself is in SST232JQ and is "Unable to determine from
source code."
Source: SST231.RPG lines 217-223; ERR text 20.

### BR-015: Run-At Date Rules
- Both run-at date and run-at time blank: the job is submitted immediately (no
  schedule).
- Run-at date blank while a time is entered: error 05 "Invalid Run at Date entered."
- Run-at date entered: it must be a valid DDMMYYYY date (century completion via DAT505,
  format check via IDATE, else error 05), within the allowed year range (DAT506; the
  utility's error message is displayed), and it must not be before the current system
  date (century/date comparison, error 06 "Run at Date cannot be before Current Date.").
Source: SST231.RPG lines 225-295; SST231CL.CLP lines 62-68; ERR texts 05, 06.

### BR-016: Run-At Time Rules
- Run-at time blank while a run-at date is entered: error 07 "Run at Time can only be 0
  if the Run at Date is blank."
- The time must be a valid HHMMSS: between 0 and 235959, minutes <= 59 and seconds
  <= 59 (else error 08 "Invalid Run at Time entered.").
- If the run-at date is today, the time must be later than the current system time
  (else error 08).
Source: SST231.RPG lines 296-335; ERR texts 07, 08.

### BR-017: Accept Writes The Single Selections To The Work Files And Returns ACCEPT
On Cmd 07 (Accept Selections):
- School scope: if the school field is not locked (single mode) and a school number was
  entered, one record is written to the school selection work file (school number, with
  the multi-store flag set to 'Y' for that record); if no number was entered the
  multi-store flag is 'N' (all). In multi mode the work file rows were already written
  by SST632 and are not rewritten.
- Course unit scope: if the course unit field is not locked (single mode) and a course
  unit was entered, one record is written to the course unit selection work file with
  the course unit number and the department / sub-department / class / sub-class
  selectors zeroed (meaning "all of that course unit"); if no course unit was entered
  the multi course unit flag is 'N' (all). In multi mode the rows were already written
  by SST633.
- The program then sets the cancel code to 'ACCEPT' and returns to the controller.
Source: SST231.RPG lines 338-343 (Cmd 07 handling) and 352-393 (WRTDTA).

### BR-018: The Controller Submits The Extraction Job To A System-Controlled Job Queue
On 'ACCEPT' the controller retrieves the job queue name from system control option 9322
via program MENU16 (the call returns a description, a status, a numeric value, an edit
code and an alphabetic value; the job queue is taken from the alphabetic value). The
controller then submits job SST232JQ with eight parameters (From month, To month,
multi-store flag, multi course unit flag, consent flag, not-consent flag, no-duplicate
flag, session work-file member name) to that job queue; if a run-at date was entered the
job is scheduled (SCDDATE/SCDTIME), otherwise it runs immediately. The controller then
calls MSGJOBQ with the job name to report the job queue status messages.
Source: SST231CL.CLP lines 51-77.

### BR-019: Return Cancels And Cleans Up Without Submitting
Cmd 01 (Return) sets the cancel code to 'CANCEL'. The controller then removes all file
overrides and zaps both work-file members; no job is submitted.
Source: SST231.RPG lines 67-70; SST231CL.CLP lines 45-47, 79-81.

## 9. User Stories

(Embedded in full from `SST231-User-Stories.md`.)

### US-001 | Have my access controlled for this module
As a **school administration user**, I want my access to this module controlled, so
that only authorised users can scope and submit email blast extractions.
Acceptance criteria:
- The staged entry path (controller CLP) contains no SGM580/GETUSR authorisation call;
  access is enforced by the calling menu and IBM i object authority.
- At program start the menu control record is chained (no failure handling is visible
  in the staged source).
- My per-user preference record is chained by my user ID; my internal user number is
  used for the school link check.
- A school I enter in single mode must have a user-school link record for me; otherwise
  the error "School code does not exist." is shown and I must re-enter.
- A school I enter in single mode must also pass the cross-school authorisation check
  (SGM527, called with my user number and the school code); otherwise the error "You
  are not authorised to access this school." is shown and I must re-enter.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary
selection work files, so that a previous or interrupted run can never mix its
selections into my extraction.
Acceptance criteria:
- The controller obtains a free work-file member name and adds members to the course
  unit and school selection work files, overriding both to that member.
- On cancel, all overrides are removed and both members are zapped.
- On accept, overrides are removed but the members are kept, and the member name is
  passed to the submitted extraction job so the job reads exactly my selections.

### US-003 | Define the school scope of the extraction
As a **school administration user**, I want to limit the extraction to my school(s), so
that the email blast data is produced only for the schools I intend.
Acceptance criteria:
- I can enter a single school number; the school name is displayed against it; the
  number must have a user-school link record for me and must pass the cross-school
  authorisation check (SGM527; error 16 otherwise).
- Cmd 02 opens the multi-school selection (SST632); when stores are selected the school
  field is locked and the label shows "Multi-selected".
- When nothing is selected, the label shows "(Blank = all authorised schools)" and the
  extraction is scoped to all authorised schools.

### US-004 | Define the course unit scope of the extraction
As a **school administration user**, I want to limit the extraction to specific course
units, so that I can target a single course or a group of courses.
Acceptance criteria:
- I can enter a single course unit code; its description is displayed; the code must
  exist and carry an existing course code (errors 02 / 17 otherwise).
- Cmd 04 opens the multi course unit selection (SST633); when course units are selected
  the course unit field is locked and the label shows "Multi-selected".
- When nothing is selected, the label shows "(Blank = all)" and the extraction is
  scoped to all course units.

### US-005 | Define the active month range
As a **school administration user**, I want to bound the extraction to an active month
range, so that only students active in that period are extracted.
Acceptance criteria:
- The Active Month From field defaults to the current month (YYYYMM).
- Both From and To are mandatory; each must be a valid YYYYMM month within the allowed
  year range (errors 09 / 10).
- To must be >= From (error 18).
- The screen reminds me that only students with student end date = 0 are selected.

### US-006 | Choose the consent option for the record selection
As a **school administration user**, I want to choose whether the extraction is limited
to students who consented to marketing emails, so that I comply with consent rules or
explicitly include everyone.
Acceptance criteria:
- Exactly one of the two options may be marked with 'X': "CONSENT to receive marketing
  emails" or "ALL records included NOT CONSENT to receive marketing emails".
- At least one option must be marked (error 03); both may not be marked (error 19);
  only 'X' or blank is accepted (error 04).
- Per the source header: the consent option extracts consent-file records with
  cumulative flags 1, 2, 5, 6; the not-consent option extracts all. The filtering itself
  happens in the extraction job, which is not staged ("Unable to determine from source
  code.").

### US-007 | Choose whether to eliminate duplicate students
As a **school administration user**, I want to choose whether duplicate student
numbers are eliminated in the extracted data, so that the same student is not emailed
more than once.
Acceptance criteria:
- The "Eliminates duplicate Student#" flag must be answered Y or N (error 20
  otherwise).
- The choice is passed to the extraction job; the de-duplication behaviour itself is
  "Unable to determine from source code." (job program not staged).

### US-008 | Run the extraction now or schedule it for later
As a **school administration user**, I want to either submit the extraction
immediately or schedule it for a later date/time, so that I can batch several
extractions or run them overnight.
Acceptance criteria:
- Leaving both run-at date and time blank submits the job immediately.
- A run-at date is validated: valid DDMMYYYY, within the allowed year range, and not
  before the current date (errors 05 / 06).
- A run-at time is validated: required when a date is entered (error 07), valid HHMMSS
  (error 08), and later than the current system time if the date is today (error 08).
- A scheduled run is submitted with the schedule date/time attached to the job.

### US-009 | Accept the selections and submit the extraction job
As a **school administration user**, I want one Accept action to hand over the whole
selection for extraction, so that submission is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept Selections) writes the single-mode school and course unit selections to
  the session work files (multi-mode selections were already written by the selection
  programs), and the program returns status 'ACCEPT'.
- The controller resolves the target job queue from system control option 9322 (via
  MENU16) and submits job SST232JQ with the month range, scope flags, consent options,
  no-duplicate flag and the session work-file member name.
- The extraction job program (SST232JQ) is not staged; its extraction behaviour is
  "Unable to determine from source code."

### US-010 | See the submitted job status message
As a **school administration user**, I want immediate feedback that the job was picked
up by the job queue, so that I know the extraction was queued.
Acceptance criteria:
- After the SBMJOB the controller calls MSGJOBQ with the job name (SST232JQ) and the
  job queue status messages are reported to me.

### US-011 | Cancel out without submitting any job
As a **school administration user**, I want to leave the module at any point without
submitting, so that a mistaken selection cannot be extracted.
Acceptance criteria:
- Cmd 01 (Return) ends the run with status 'CANCEL'; no job is submitted.
- The controller removes all file overrides and zaps both work-file members.

## 9A. Embedded ERD (Business View)

(Full content of `SST231-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| User Profile | QUSRPRF | User ID | Signed-in user identification (user ID read at program start) |
| Menu Preference | MENUPRF | User ID | Supplies the internal user number used for the school link key |
| Menu Control | MENUCTL | Control key 1 | Chained at entry (no failure handling visible) |
| User School Link | TBLSTR | Internal user number + school number | Gate for a single-entered school; carries the school name |
| Course Unit Lookup | SGMCCUL1 | Course unit code | Course unit existence, description, course unit number, course code |
| Course Master | SGMCCT | Course code | The selected course unit must carry an existing course |
| School Selection | WRKLC (CLP) / WRKDLC (RPG file spec), per-session member | School number | Selected school scope written for the extraction job |
| Course Unit Selection | WRKDPT, per-session member | Course unit number | Selected course unit scope written for the extraction job |
| System Control Option | resolved via MENU16 (option 9322; not staged) | Option code | Names the job queue the extraction job is submitted to |
| Marketing Consent Record | SSMAIL (not staged) | n/a | Downstream target of the extraction (header comment reference only) |
| School User Authorisation | SCHUAL (not staged) | n/a | No active access from SST231 (the CHAIN SCHUAL line is commented out); the cross-school check is performed by the active SGM527 call (SGM527 opens SCHUAL per its staged source) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD** (mermaid source below; rendered image to be created separately)

```mermaid
erDiagram
    USER_PROFILE ||--|| MENU_PREFERENCE : "profiled in"
    MENU_PREFERENCE ||--o{ USER_SCHOOL_LINK : "links to schools"
    USER_SCHOOL_LINK ||--o{ SCHOOL_SELECTION : "authorises rows"
    COURSE_UNIT_LOOKUP }o--|| COURSE_MASTER : "has course"
    COURSE_UNIT_LOOKUP ||--o{ COURSE_UNIT_SELECTION : "selected as"
    SYSTEM_CONTROL_OPTION ||--o| EXTRACTION_JOB : "routes to job queue"

    USER_PROFILE {
        string UserId
    }
    MENU_PREFERENCE {
        string UserId
        numeric InternalUserNumber
    }
    USER_SCHOOL_LINK {
        numeric InternalUserNumber
        numeric SchoolNumber
        string SchoolName
    }
    COURSE_UNIT_LOOKUP {
        string CourseUnitCode
        string CourseUnitDescription
        string CourseUnitNumber
        string CourseCode
    }
    COURSE_MASTER {
        string CourseCode
    }
    SCHOOL_SELECTION {
        numeric SchoolNumber
        string MultiStoreFlag
    }
    COURSE_UNIT_SELECTION {
        string CourseUnitNumber
        numeric Department
        numeric SubDepartment
        numeric Class
        numeric SubClass
    }
    SYSTEM_CONTROL_OPTION {
        string OptionCode9322
        string JobQueueName
    }
    EXTRACTION_JOB {
        string JobNameSST232JQ
        date RunAtDate
        time RunAtTime
    }
```

### 9A.3 Entity Definitions

Field meanings are derived from the program's usage (C-specs and F-specs); the DDS for
these files is not staged.

#### 9A.3.1 User Profile (QUSRPRF)

| Field | Type | Business meaning |
|---|---|---|
| USERID | Char 8 | Signed-in user ID (read from the user profile at program start); key into the menu preference record |

#### 9A.3.2 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| USERID | Char | User ID (key) |
| INUSR# | Numeric | Internal user number; first part of the school link key; zeroed for a user with no record |

#### 9A.3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key 1; chained at entry (no failure branch in the staged code) |

#### 9A.3.4 User School Link (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| INUSR# (internal user number) | Numeric | First key part: the user's internal number from the menu preference record |
| STRNUM (school number) | Numeric 3 | Second key part: the school; a link record must exist for a single-entered school |
| STRNAM (school name) | Char | School name displayed in the school label on screen |

#### 9A.3.5 Course Unit Lookup (SGMCCUL1)

| Field | Type | Business meaning |
|---|---|---|
| WGUSNM (course unit code) | Char 8 | Course unit code entered on screen (key) |
| SGUDSC (course unit description) | Char | Description displayed in the course unit label |
| SGUNUM (course unit number) | Char | Course unit number written to the selection work file |
| SGCNUM (course code) | Char | Course code that must exist in the course master |

#### 9A.3.6 Course Master (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM (course code) | Char | Course code (key); the selected course unit must resolve to a course here |

#### 9A.3.7 School Selection (WRKLC per CLP / WRKDLC per RPG file spec, per-session member)

| Field | Type | Business meaning |
|---|---|---|
| WSTORE (school number) | Numeric 3 | The selected school; the record is keyed on it |
| MTRNUM (multi-store flag) | Char 1 | 'Y' on a written single-selection record; 'N' (all) is returned to the job when no school is entered |

Note: the name discrepancy (WRKLC vs WRKDLC) is a Known Gap; the record layout above is
the layout as used in the staged code.

#### 9A.3.8 Course Unit Selection (WRKDPT, per-session member)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM (course unit number) | Char | Course unit number (key); written for a single-entered course unit |
| IDEPT (department) | Numeric | Department selector; zeroed for a single course unit (all departments) |
| ISDEPT (sub-department) | Numeric | Sub-department selector; zeroed (all) |
| ICLAS (class) | Numeric | Class selector; zeroed (all) |
| ISCLAS (sub-class) | Numeric | Sub-class selector; zeroed (all) |

#### 9A.3.9 System Control Option (via MENU16, option 9322)

| Field | Type | Business meaning |
|---|---|---|
| Option code 9322 | Char | System control option resolved by the controller |
| Job queue name (alphabetic value) | Char | Job queue to which the extraction job SST232JQ is submitted |

#### 9A.3.10 Marketing Consent Record (SSMAIL, not staged)

| Field | Type | Business meaning |
|---|---|---|
| Cumulative flag (CUMFLG per header) | n/a | Flags 1, 2, 5, 6 = consent; "all" = not-consent option. Referenced in the SST231 header comment only; actual layout and use are in SST232JQ (not staged) |

### 9A.4 Relationship Descriptions

- **USER_PROFILE -- MENU_PREFERENCE:** the signed-in user ID keys the per-user
  preference record; the record supplies the internal user number. A new user (no
  record) starts with a zeroed internal number.
- **MENU_PREFERENCE -- USER_SCHOOL_LINK:** the internal user number is the first part
  of the school link key; a user can have link records for several schools, and a
  single-entered school is usable only if the link record exists.
- **USER_SCHOOL_LINK -- SCHOOL_SELECTION:** a school written to the selection work file
  in single mode must correspond to a user-school link record for the signed-in user.
  In multi mode the rows are written by the multi-school selection program (SST632,
  not staged) under the same session override.
- **COURSE_UNIT_LOOKUP -- COURSE_MASTER:** each course unit lookup record carries a
  course code that must exist in the course master; otherwise the course unit cannot be
  used.
- **COURSE_UNIT_LOOKUP -- COURSE_UNIT_SELECTION:** a selected course unit produces one
  selection work-file record with the department / sub-department / class / sub-class
  selectors zeroed (meaning "all of that course unit"). In multi mode the rows are
  written by SST633 (not staged).
- **SYSTEM_CONTROL_OPTION -- EXTRACTION_JOB:** system control option 9322 names the job
  queue on which the controller submits the extraction job (immediately or with a
  schedule date/time).

### 9A.5 Key Design Notes

- The module is a selection front-end for a batch job. All master files are read-only;
  the only writes are the two selection work files (school selection, course unit
  selection).
- The per-session work-file member is the hand-off vehicle: its name is passed as a
  parameter to the submitted job, which reads the same selection records.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The school selection file name is inconsistent in the staged source (WRKLC in the
  controller and RPG C-specs, WRKDLC in the RPG file specification); the effective
  file cannot be confirmed from the staged source.
- SSMAIL and SCHUAL are not active file accesses of this module: SSMAIL appears only
  in a header comment (used by the extraction job), and the only CHAIN to SCHUAL in
  SST231 is commented out (lines 415-417); the cross-school check is performed by the
  active SGM527 call instead (see BR-008).

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Single-mode school number must have a user-school link record (keyed by internal user number + school number) | 01 |
| V02 | Single-mode course unit must exist and carry an existing course code | 02 / 17 |
| V03 | Active Month From not blank; valid YYYYMM month; within allowed year range | 09 / 10 |
| V04 | Active Month To not blank; valid YYYYMM month; within allowed year range | 09 / 10 |
| V05 | Active Month To >= Active Month From | 18 |
| V06 | Consent options accept 'X' or blank only | 04 |
| V07 | At least one consent option must be marked | 03 |
| V08 | Both consent options must not be marked | 19 |
| V09 | Eliminates duplicate Student# flag must be Y or N | 20 |
| V10 | Run at Date: blank date with non-blank time is invalid; entered date must be valid DDMMYYYY, within allowed year range, and not before the current date | 05 / 06 |
| V11 | Run at Time: required when a date is entered; must be valid HHMMSS; if the date is today the time must be later than the current system time | 07 / 08 |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Extraction selection request | Entry screen | School scope + course unit scope + month range + consent option + no-duplicate flag + schedule |
| School selection record | WRKLC / WRKDPT (session member) | One row per selected school (single mode) or multi-mode rows from SST632 |
| Course unit selection record | WRKDPT (session member) | One row per selected course unit (single mode, selectors zeroed) or multi-mode rows from SST633 |
| Extraction job | Job queue from option 9322 | SST232JQ running the actual extraction (not staged) |
| Session work-file member | MBRGET result | Hand-off identity passed to the job as a parameter |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Type | Access | Role |
|---|---|---|---|
| SST231FM | Display | Workstation | Single entry screen SCRN1 |
| TBLSTR | Disk | Input, keyed | User-school link chain (internal user number + school number); school name |
| MENUCTL | Disk | Input | Control record chained at entry (no failure branch) |
| MENUPRF | Disk | Input, keyed | Per-user preference; internal user number |
| SGMCCT | Disk | Input, keyed | Course master existence check for the selected course unit |
| SGMCCUL1 | Disk | Input, keyed | Course unit lookup: existence, description, course unit number, course code |
| WRKDPT | Disk | Update, keyed | Course unit selection work file (per-session member) |
| WRKLC / WRKDLC | Disk | Update, keyed | School selection work file (per-session member) -- name discrepancy, see Known Gaps |
| SCHUAL | Disk | (not accessed in active code; CHAIN line commented out) | Cross-school authorisation file (opened inside SGM527 per its staged source) |

### 12.2 ERD Diagram

See section 9A (Embedded ERD) for the full entity overview, diagram, definitions,
relationships and design notes.

## 13. Data Flow

1. User input (school, course unit, months, options, flags, schedule) is validated on
   each entry; invalid values produce the on-screen error and field protection.
2. Multi-selection commands (SST632 / SST633) write their rows directly into the
   overridden selection work files.
3. On Accept, SST231 appends the single-mode rows (school, course unit with zeroed
   selectors) and returns 'ACCEPT' plus the parameter values (month range, scope flags,
   consent flags, no-duplicate flag).
4. The controller converts the month parameters to character form, resolves the job
   queue (MENU16, option 9322), and submits job SST232JQ with the parameters plus the
   session member name, optionally with SCDDATE/SCDTIME.
5. The job (not staged) reads the selection work-file member and performs the
   extraction (SSMAIL consent filtering, end-date-zero filter, de-duplication, output)
   -- "Unable to determine from source code."
6. MSGJOBQ reports the job queue status messages to the operator; overrides are removed
   (members kept on accept, zapped on cancel).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen (24 rows x 80 columns, *DS3)

| Row | Content |
|---|---|
| 1 | 'SST231' (program label, white); command line area (CTLCTR) at column 20, reverse video; 'Date:' at column 65 with the system date (SCDATE, DD/MM/YYYY display format) at column 71 |
| 2 | 'Time:' at column 65 with the system time at column 71; TITLE at column 20 (40 chars, reverse video): "Active Student Name/Email Download" |
| 4 | 'School......:' label; school number entry (3 digits, zero decimals) at column 18; school name label (40 chars) at column 23 |
| 6 | 'Course Unit.:' label; course unit code entry (8 chars) at column 18; course unit description label (40 chars, yellow) at column 28 |
| 8 | 'Active Month From :' label; From month (6 digits) at column 24; 'To' at column 32; To month (6 digits) at column 36; '(YYYYMM)' at column 43 |
| 9 | 'Only select student end date = 0' (blue, column 24) |
| 10 | 'Select records....:' label |
| 11 | Consent option 1 entry ('X') at column 12; '- CONSENT to receive marketing emails' (green, column 15) |
| 12 | Consent option 2 entry ('X') at column 12; '- ALL records included NOT CONSENT to receive marketing emails' (green, column 15) |
| 15 | 'Eliminates duplicate Student#:' label; flag entry (Y/N) at column 34; '(Y/N)' at column 36 |
| 17 | 'Run at Date.......:' label; date entry (8 digits, DD/MM/YYYY display) at column 23; '(DD/MM/YYYY)' at column 35 |
| 19 | 'Run at Time.......:' label; time entry (6 digits, HH:MM:SS display) at column 23; '(HH:MM:SS)' at column 35 |
| 21 | Error line (60 chars, red) |
| 22 | Command line: 'Cmd 01 = Return' at column 2; 'Cmd 07 = Accept Selections' (pink) at column 54 |
| 23-24 | 'Cmd 02 = Multi School' (row 24); 'Cmd 04 = Multi Course Unit' (row 23, column 26) |

Field protection: fields are hidden (ND) / protected (PR) / reverse video (RI) on
error passes by the per-field indicators (school: on the school link error and the
single/multi switch; course unit: on the course unit errors; months: on the month
errors; options: on the option errors; run-at date/time: on the schedule errors). The
duplicate flag field is tied to indicator 29 in the display file, while its error sets
indicator 27 -- see Technical Observations.

## 15. Reports

This module produces no report directly. It is a selection screen that submits a batch
job; the output of the extraction job SST232JQ (format, file, destination) is "Unable to
determine from source code." (program not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST231CL | Free work-file member name | Not found (staged stub only) |
| ADDMBR | SST231CL | Add members to WRKDPT and WRKLC | Not found (staged stub only) |
| SST231 | SST231CL | Main selection program | Available (SCSRC, staged) |
| MENU16 | SST231CL | System control lookup (option 9322, job queue) | Not found |
| SST232JQ | SST231CL (SBMJOB) | Extraction job | Not found |
| MSGJOBQ | SST231CL | Job queue status report | Available (CTLSRC) |
| ZAPMBR | SST231CL | Zap work-file members (cancel path) | Not found (staged stub only) |
| SST632 | SST231 | Multi-school selection (Cmd 02) | Not found |
| SST633 | SST231 | Multi course unit selection (Cmd 04) | Not found |
| DATE10 | SST231 | Screen system date with century | Available (CTLSRC) |
| DAT507 | SST231 | Date format conversion | Available (CTLSRC) |
| SGM525 | SST231 | Date format validity check | Not found |
| DAT506 | SST231 | Date year-range check | Not found |
| DAT505 | SST231 | Century completion | Not found |
| IDATE | SST231 | Run-at date validity | Not found |
| DATCHG | SST231 | Date format conversion | Not found |
| DATGET | SST231 | System date | Not found |
| SGM527 | SST231 | Cross-school authorisation check (CHKSTR, single-entered school after the TBLSTR link check) | Available (staged subprogram listing) |

### 16.2 Display Files

| File | Formats | Role |
|---|---|---|
| SST231FM | SCRN1 | Single entry screen (see section 14) |

## 17. Error Handling

- All entry errors are shown on the red error line (row 21, 60 characters); the
  affected field(s) are field-protected (and in some cases hidden) for the re-entry
  pass, and the program returns to the entry loop (GOTO START pattern).
- The error text table is fixed in the program (20 texts); texts 11-15 (start/end
  time) are defined but not reachable in active code (legacy of the reused display
  file). Text 16 (cross-school authorisation) is reachable: it is raised by the active
  SGM527 result test in CHKSTR when the result flag is not 'Y'.
- The year-range check (DAT506) supplies its own error message text for the run-at
  date case, which is displayed verbatim.
- Controller-level errors (MBRGET/ADDMBR failures, SBMJOB rejection) are not handled in
  the staged source; the job queue status is surfaced afterwards via MSGJOBQ.
- Error handling inside the extraction job SST232JQ is "Unable to determine from source
  code."

## 18. Security

- No SGM580 / GETUSR authorisation call in the staged entry path (CLP or RPG). Access
  is enforced by the calling menu and IBM i object authority.
- In-program gates:
  - MENUCTL control record chained at entry (no failure branch -- decorative as staged);
  - MENUPRF per-user preference record (supplies the internal user number; a new user
    starts with a zeroed number);
  - TBLSTR user-school link chain: a single-entered school is usable only if the user
    has a link record for it (error 01 otherwise).
- SGM527 cross-school authorisation check (single-entered school): after the TBLSTR
  user-school link chain succeeds, SGM527 is called with the internal user number and
  the school code; a not-'Y' result raises error 16 ("You are not authorised to access
  this school.") and re-prompts (change ID 29022; the call and result test are active
  code). Anomaly: the SCHUAL chain preceding the call (lines 415-417) is commented
  out, so the call runs unconditionally; see BR-008.
- The submitted extraction job runs on the job queue named by system control option
  9322; job queue object authority applies to the batch run.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy** (rendered image to be created separately)

```
SST231CL (controller)
|-- MBRGET
|-- ADDMBR (WRKDPT)
|-- ADDMBR (WRKLC)
|-- SST231 (main)
|   |-- SST632 ........ Cmd 02 multi-school selection
|   |-- SST633 ........ Cmd 04 multi course unit selection
|   |-- DAT507 ........ date conversion (month build, system month)
|   |-- SGM525 ........ month format check
|   |-- DAT506 ........ year-range check (months, run-at date)
|   |-- DAT505 ........ run-at date century completion
|   |-- IDATE ......... run-at date validity
|   |-- DATCHG ........ date conversion (run-at date, system date)
|   |-- DATGET ........ system date
|   |-- DATE10 ........ screen system date
|   \-- SGM527 ........ cross-school authorisation check (CHKSTR, active)
|-- MENU16 ............ job queue lookup (option 9322)
|-- SBMJOB -> SST232JQ  (immediate or scheduled)
|-- MSGJOBQ ........... job queue status
\-- ZAPMBR x2 ......... cancel path cleanup
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency** (rendered image to be created separately)

```mermaid
flowchart LR
    M[Menu S627] --> C[SST231CL controller]
    C --> W1[WRKDPT course unit selection work file]
    C --> W2[WRKLC school selection work file]
    C --> S[SST231 selection program]
    S --> M1[MENUCTL]
    S --> M2[MENUPRF]
    S --> T1[TBLSTR user school link]
    S --> T2[SGMCCUL1 course unit lookup]
    S --> T3[SGMCCT course master]
    S --> G527[SGM527 cross-school authorisation check]
    S --> S632[SST632 multi school]
    S --> S633[SST633 multi course unit]
    S632 --> W2
    S633 --> W1
    S --> W1
    S --> W2
    C --> MU[MENU16 system control option 9322]
    MU --> JQ[Job queue from system control]
    C --> J[SST232JQ extraction job]
    JQ --> J
    W1 --> J
    W2 --> J
    J --> OUT[Extraction output: Unable to determine from source code.]
    C --> MJO[MSGJOBQ status report]
```

## 21. Logical Architecture

- **Interactive front-end + batch job:** the user-facing program (SST231) only builds
  and validates the selection; the heavy extraction runs as a separately submitted job
  (SST232JQ), optionally scheduled. This keeps the screen responsive and lets runs be
  deferred.
- **Work-file member hand-off:** the selection travels between the interactive program
  and the batch job through shared work-file members. The member name obtained by
  MBRGET is passed to the job as a parameter; the job must re-override the same files
  to that member. On cancel the members are zapped; on accept they are kept until the
  job has consumed them.
- **System-controlled job queue:** the target job queue is not hard-coded; it is
  resolved at run time from system control option 9322 via MENU16, allowing the batch
  queue to be changed without a program change.
- **Scope flags:** blank scopes mean "all" (all authorised schools / all course units);
  the Y/N scope flags tell the job whether to read the work files at all.

## 22. Diagram Index

| Figure | Description | Mermaid source |
|---|---|---|
| Figure 1 | Process Flow | section 5.2 |
| Figure 2 | Component Dependency | section 20 |
| Figure 3 | Call Hierarchy | section 19 (ASCII tree) |
| Figure 4 | ERD | section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity

- Single screen, single entry loop, four subroutines (WRTDTA, CHKSTR, CHKCRU, INIT);
  the controller is a straight-line CL program with one IF branch (cancel) and one
  IF/GOTO pair for scheduling.
- Validation is linear (no nested conditional trees); the dominant complexity is the
  run-at date/time block (century completion, format, range, not-in-past, future-if-
  today checks).

### 23.2 Notable Patterns

- **Work-file name discrepancy:** the controller and the RPG C-specs use the 5-character
  name WRKLC while the RPG file specification uses WRKDLC. As staged the program would
  not compile; this may be a genuine source defect or a transcription artifact of the
  staged listing. Flag for verification against the live system.
- **MENUPRF Z-ADD variants:** the found/not-found handling (two Z-ADD variants on the
  user preference record, file opened for input only) is not fully interpretable from
  the listing; the net effect assumed is that the internal user number is supplied from
  the per-user record and zeroed for new users.
- **Stale display file content:** the display file carry text is "Event performance
  reporting selection screen" and error texts 11-15 (start/end time) belong to the
  module the file was copied from (original creation 91/07/10 per the DDS header); the
  screen title is "Active Student Name/Email Download", which differs from the menu
  name "Extract Data For Email Blast".
- **Indicator sharing:** the invalid duplicate-flag error sets indicator 27 (shared
  with the first consent option field), while the display file ties the duplicate flag
  field's attributes to indicator 29; on that error the duplicate flag field is not
  field-protected on the re-entry pass.
- **GOTO-based flow:** the entry loop uses GOTO START for every validation failure and
  GOTO END for termination; no EGT / exit-control pattern.
- **Member name as job parameter:** the session work-file member name is passed to
  SST232JQ as a parameter rather than being re-derived; the job therefore depends on
  the member existing at run time (scheduled runs may be hours later).
- **CLP structure quirk:** the cancel check wraps GOTO END1 in an IF/THEN(DO)/ENDDO
  block (legal but unusual); the interactive branch is commented out (GOTO INTERACT).

### 23.3 Missing Documentation

- No DDS staged for TBLSTR, MENUPRF, MENUCTL, SGMCCT, SGMCCUL1, WRKDPT, or the school
  selection work file (WRKLC / WRKDLC); field meanings are derived from program usage.
- SST232JQ, SST632, SST633, MENU16, SGM525, DAT505, DAT506, DATGET, DATCHG, IDATE are
  not staged; their behaviour is documented from the call sites only.
- MBRGET, ADDMBR, ZAPMBR exist only as 3-line staged stubs.
- The business meaning of system control option 9322 (job queue for extraction jobs)
  is inferred from the call site; the option's definition is not staged.

### 23.4 Commented-out / removed code

- CHKSTR (SST231.RPG lines 415-428, change ID 29022): only lines 415-417 are commented
  out (column 7 = '*'): the CHAIN to the school user authorisation file SCHUAL keyed by
  user number + school code, its found-test, and the clearing of the SGM527 result
  flag. Lines 418-428 are active code (column 7 blank): the CALL SGM527 (user number,
  school code, result flag "Y-OK,N-Err"), the result test (result 'Y' clears the school
  error indicator), and the "not authorised" error branch (error text 16, re-prompt).
  The commented-out SCHUAL chain is anomalous: as staged, SGM527 is called
  unconditionally for every single-entered school that has a TBLSTR link record.
- SST231CL.CLP line 49: `/* GOTO INTERACT */` -- the interactive run branch is
  commented out; the job is always submitted via SBMJOB.
- SST231FM.DSPF: the carry text "Event performance reporting selection screen" and
  error texts 11-15 are residual content from the source module (not removed code, but
  noted per the no-silent-ignore rule).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Use | Staged |
|---|---|---|---|
| SST231FM | Display | Entry screen SCRN1 | Yes |
| TBLSTR | Disk | User-school link chain; school name | No (DDS not staged) |
| MENUCTL | Disk | Control record chain at entry | No (DDS not staged) |
| MENUPRF | Disk | Per-user preference; internal user number | No (DDS not staged) |
| SGMCCT | Disk | Course master existence check | No (DDS not staged) |
| SGMCCUL1 | Disk | Course unit lookup | No (DDS not staged) |
| WRKDPT | Disk | Course unit selection work file | No (DDS not staged) |
| WRKLC / WRKDLC | Disk | School selection work file (name discrepancy) | No (DDS not staged) |
| SCHUAL | Disk | Cross-school authorisation; not accessed by SST231 in active code (chain commented out; accessed inside SGM527) | No (DDS not staged) |
| SSMAIL | Disk | Marketing consent (header comment only; used by SST232JQ) | No |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SST231CL | Controller (this module) | Available (SCSRC, staged) |
| SST231 | Main selection program (this module) | Available (SCSRC, staged) |
| MENUCTL | Menu control (control record) | Available (CTLSRC) |
| MENUPRF | Menu preference (per-user record) | Available |
| TBLSTR | School master / user-school link file access | Available |
| MSGJOBQ | Job queue status report | Available (CTLSRC) |
| DATE10 | Screen system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SGM527 | Cross-school authorisation check (called from CHKSTR, active) | Available (staged subprogram listing) |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add work-file members | Not found (staged stub only) |
| ZAPMBR | Zap work-file members | Not found (staged stub only) |
| SST232JQ | Extraction job | Not found |
| MENU16 | System control lookup (option 9322) | Not found |
| SST632 | Multi-school selection | Not found |
| SST633 | Multi course unit selection | Not found |
| SGM525 | Date format validity check | Not found |
| DAT506 | Date year-range check | Not found |
| DAT505 | Century completion | Not found |
| IDATE | Date validity check | Not found |
| DATCHG | Date format conversion | Not found |
| DATGET | System date | Not found |

### A.3 Display Files

| File | Staged | Formats |
|---|---|---|
| SST231FM | Yes | SCRN1 |

### A.4 Printer Files

None referenced.

### A.5 Summary

- Staged source files: 3 (CLP, RPG, DSPF).
- Programs called (by the module, including SST231 itself): 18 distinct -- 5 available
  (SST231, MSGJOBQ, DATE10, DAT507, SGM527), 3 not found (staged stub only: MBRGET,
  ADDMBR, ZAPMBR), 10 not found (SST232JQ, MENU16, SST632, SST633, SGM525, DAT506,
  DAT505, IDATE, DATCHG, DATGET).
- Database files referenced: 10 (1 staged display file; 7 active disk files; 1 file
  referenced only in commented-out code (SCHUAL); 1 header-comment reference
  (SSMAIL)).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| SST231CL.CLP | 01_SOURCE_FILE/SST231CL_Extract_Data_For_Email_Blast/ | 83 |
| SST231.RPG | 01_SOURCE_FILE/SST231CL_Extract_Data_For_Email_Blast/ | 529 |
| SST231FM.DSPF | 01_SOURCE_FILE/SST231CL_Extract_Data_For_Email_Blast/ | 130 |

Full listings are retained in the staged folder above; this document records the
behavioural analysis of those files.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard (00_PROMPTS/BUSINESS_VIEW_PROMPT.md); generated from staged source for module S627 |

## Appendix D: Program Call Matrix

### D.1 SST231CL (controller)

| # | Command | Target | Parameters |
|---|---|---|---|
| 1 | CALL | MBRGET | &MBR1 (returned member name) |
| 2 | CALL | ADDMBR | 'WRKDPT' &MBR1 |
| 3 | CALL | ADDMBR | 'WRKLC' &MBR1 |
| 4 | OVRDBF | WRKLC | MBR(&MBR1) |
| 5 | OVRDBF | WRKDPT | MBR(&MBR1) |
| 6 | CALL | SST231 | &MSTR &MCRSEU &FRYM &TOYM &XRUNDT &XRUNTM &CANCOD &OPT1 &OPT2 &NODUP |
| 7 | CALL | MENU16 | &CTLQS(9322) &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL |
| 8 | SBMJOB | CALL SST232JQ | &FRYMC &TOYMC &MSTR &MCRSEU &OPT1 &OPT2 &NODUP &MBR1; JOB(SST232JQ) JOBQ(&RUNQ) [SCDDATE/SCDTIME when scheduled] |
| 9 | CALL | MSGJOBQ | 'SST232JQ' |
| 10 | CALL | ZAPMBR | 'WRKLC  ' &MBR1 (cancel path) |
| 11 | CALL | ZAPMBR | 'WRKDPT  ' &MBR1 (cancel path) |
| 12 | DLTOVR | *ALL | (both paths) |

### D.2 SST231 (main program)

| # | Call | Target | Parameters | Trigger |
|---|---|---|---|---|
| 1 | CHAIN | MENUCTL | key 1 | program start |
| 2 | CHAIN | MENUPRF | USERID | program start |
| 3 | CALL | DATGET | -> QDATE | INIT |
| 4 | CALL | DATCHG | QDATE SYS -> XDATE YMD + XCENT | INIT |
| 5 | CALL | DATE10 | -> SCDATE | INIT |
| 6 | CALL | DAT507 | SCDATE DMY -> SYSDAT YMD; month date YMD/DMY conversions | INIT / month validation |
| 7 | CALL | SST632 | *BLANK -> MTRNUM | Cmd 02 |
| 8 | CALL | SST633 | *BLANKS -> MCRSEU | Cmd 04 |
| 9 | CHAIN | TBLSTR | INUSR# + STRNUM | CHKSTR (single mode, school entered) |
| 10 | CHAIN | SGMCCUL1 | WGUSNM | CHKCRU (single mode, code entered) |
| 11 | CHAIN | SGMCCT | SGCNUM | CHKCRU (after CU found) |
| 12 | CALL | SGM525 | month date -> ERRFDT | month validation (From and To) |
| 13 | CALL | DAT506 | month date -> ERRFDT/ERROR; run-at date -> XERROR/ERRMSG | month validation / run-at date |
| 14 | CALL | DAT505 | run-at date -> WRUNDT (century completed) | run-at date validation |
| 15 | CALL | IDATE | run-at date -> ERRYN | run-at date validation |
| 16 | CALL | DATCHG | run-at date SYS -> SCHDAT YMD + SCHCEN | run-at date validation |
| 17 | WRITE | WRKLC / WRKDPT | selection records | Cmd 07 (WRTDTA) |
| 18 | CALL | SGM527 | INUSR# (user number), STRNUM (school code), OUTCDA (result flag, Y-OK/N-Err) | CHKSTR (single mode, after TBLSTR link found) |
