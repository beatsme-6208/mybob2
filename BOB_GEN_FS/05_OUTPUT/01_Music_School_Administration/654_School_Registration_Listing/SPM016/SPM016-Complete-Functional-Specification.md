# SPM016 -- School Registration Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this document |
|--------|-----------|--------|------------------------------------------|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component graph | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 12.1 (and section 9A) |

No images are rendered by this build; each figure is provided as a mermaid source block plus a
placeholder note.

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded verbatim)
9. User Stories (embedded verbatim)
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

### 1.1 Source Files Analyzed

The specification is built only from staged source (no live AS/400 access):

| File | Lines | Role |
|------|-------|------|
| SPM016CL.CLP | 75 | Controller: scratch work-file setup, run selection, submit report job |
| SPM016.RPG | 391 | Interactive selection, validation, and work-file write |
| SPM016FM.DSPF | 104 | Selection screen (record format SCRN1) |
| Staged helper sources | various | SST632, SGM527, SGM525, DAT505, DAT506, DAT507, DATE10, IDATE, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ; file definitions TBLSTR, MENUPRF, MENUCTL, SCHUAL, WRKDLC |

### 1.2 Scope

In scope: the controller, the selection program, the selection screen, all validation rules,
the school access-authority check, the work-file population, and the submission/scheduling of
the report job. Out of scope (not staged): the batch report job SPM017JQ (its extraction and
page layout) and the full definitions of TBLSTX and MKTSLP. Where behaviour cannot be traced
from staged source it is stated as "Unable to determine from source code."

The module is a selection-and-scheduling front end for a background report job. It collects a
report month, one or two report layouts, a school scope (single, multi, or all authorised) and
an optional run-at date/time, validates them, records the selected school(s) in a scratch work
file, and submits the report job SPM017JQ to the user's assigned job queue (immediately or at
the scheduled date/time).

---

## 2. Program Overview

### 2.1 SPM016CL.CLP (controller)

The controller runs as a PGM. It:
- declares the parameter variables (report YM, two report flags, school-selection flag, run-at
  date/time, cancel/accept code) and work-file member/job variables;
- generates a scratch member name (MBRGET), adds it to the work file (ADDMBR) and overrides the
  work file to that member (OVRDBF);
- calls SPM016 with the parameter list, which returns the cancel/accept code;
- if the code is CANCEL, removes the scratch member (ZAPMBR) and ends;
- otherwise reads the user's report job queue from a menu option (option value 8228) via MENU16;
- if a run-at date was supplied, submits SPM017JQ scheduled at that date and time; otherwise
  submits SPM017JQ immediately;
- posts a job-queue submission notification (MSGJOBQ) and ends, releasing all file overrides
  (DLTOVR *ALL).

### 2.2 SPM016.RPG (selection and validation)

The main selection program. It:
- opens/chains the menu control file and looks up the signed-on user in the user menu
  preference file to obtain the internal user number (zero if not found);
- runs the INIT subprocedure (system date, system month, century, screen date);
- displays the selection screen (SCRN1) in a loop;
- handles command keys: Cmd 01 (Return) cancels; Cmd 02 (Multi School) calls SST632;
- on each input validates the school (CHKSTR subprocedure, including the SGM527 access check),
  the report month, the report flags, and the run-at date/time;
- on a valid Enter/Accept runs the WRTDTA subprocedure (writes the selected school to the work
  file) and returns ACCEPT;
- returns to the caller with the cancel/accept code.

### 2.3 SPM016FM.DSPF (selection screen)

A single display file, one record format SCRN1. It shows the title, the current system date,
the school field (with three description states: blank = all, blank = all authorised schools,
multi-selected), the year/month field, the two report-layout options (mark with X), and the
optional run-at date and time fields, plus an error line and command-key labels (Cmd 01
Return, Cmd 02 Multi School, Cmd 04 Multi Course Unit, Cmd 07 Accept Selections). The screen is
printable and uses several display-attribute (colour/highlight) states driven by indicators.

---

## 3. Functional Specification

### 3.1 Start-up (controller)

The controller creates a session scratch member in the work file and overrides the work file to
that member, so that whatever the selection writes goes to a private member. It then runs the
selection program.

### 3.2 User identification (SPM016)

The program chains the menu control file (for system/menu context) and chains the user menu
preference file by the signed-on user ID. If the user is found, the internal user number is
captured; if not found, the internal user number is set to zero. This internal user number is
the key for the later access-authority check.

### 3.3 Selection screen (SCRN1)

The user enters the report month (year/month), marks one or two report layouts with the letter
X, optionally enters a specific school number (or uses Cmd 02 for multi-school), and optionally
enters a run-at date and time. Cmd 01 cancels; Enter (or the accept key) confirms. The screen
shows the current system date for reference and an error line for validation messages.

### 3.4 School selection

- **Blank:** means all authorised schools; the school name line shows the "all authorised
  schools" description.
- **Specific school:** the school number is checked against the school master (must exist) and
  then through the school access-authority check (the user must be authorised for that school).
  On success the school name is shown; on failure the relevant error is shown and the screen
  returns for correction.
- **Multi-school (Cmd 02):** the SST632 helper is invoked; it lets the user tick schools and
  stores them in the work file. If a selection is made, the field shows "Multi-selected" and is
  locked and the school-selection flag is "Y"; otherwise it reverts to the "all authorised"
  description and the flag is "N".

### 3.5 Report month selection

The year/month is mandatory and must be a valid month (YYYYMM), within the valid year range, and
not later than the current system month.

### 3.6 Report layout selection

The two report flags each accept only "X"; at least one must be marked. Report 1 is "Details By
School, Student #"; report 2 is "Summary By School".

### 3.7 Run-at date and time

Both are optional. If either is present, the date must be a valid, non-past date, the time must
be a valid time of day, the time can only be zero when the date is blank, and for a same-day
date the time must not be in the past. If both are blank, the job runs immediately.

### 3.8 Confirmation and submission

On a valid confirm, the selected school is written to the work-file session member and the
program returns ACCEPT. The controller then submits the report job (immediately or scheduled),
posts the job-queue notification, and cleans up. On Return the program returns CANCEL and the
controller removes the scratch member.

---

## 4. Logical Application Structure

- **Controller layer (SPM016CL):** session work-file setup/teardown, job-queue resolution,
  report-job submission and scheduling, notification.
- **Presentation + validation layer (SPM016 / SPM016FM):** interactive selection, all input
  validation, school access-authority check, work-file write.
- **Service layer (staged helpers):** SST632 (multi-school selection), SGM527 (school access
  authority), SGM525/DAT505/DAT506/DAT507/DATE10/IDATE/DATCHG/DATGET (date utilities),
  MBRGET/ADDMBR/ZAPMBR (work-file member utilities), MENU16 (menu option read), MSGJOBQ
  (notification).
- **Data layer:** TBLSTR, MENUPRF, MENUCTL, SCHUAL, MKTSLP, TBLSTX (read), WRKDLC (scratch
  write).
- **Batch layer (not staged):** SPM017JQ (report generation and layout).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller prepares a scratch work-file member and runs the selection program. The program
identifies the signed-on user, then presents the selection screen in a loop. Each screen input
is first checked for command keys: Return cancels immediately; Multi School invokes the
multi-school helper. The remaining input (or a confirm) drives validation of the school (exists
and authorised), the report month (present, valid, within range, not in the future), the report
flags (at least one, X only), and the run-at date/time (valid and non-past where present). If
any validation fails, the screen is redisplayed with the message and the loop continues. When
all validations pass and the user confirms, the selected school is written to the work file and
ACCEPT is returned. The controller then resolves the user's report job queue and submits the
report job either at the scheduled date/time or immediately, posts a notification, and releases
the work-file member.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SPM016CL starts] --> B[Create scratch work-file member]
    B --> C[Run SPM016 selection screen]
    C --> D{Key pressed}
    D -->|Cmd 01 Return| E[Status = CANCEL]
    E --> F[Remove scratch member, end]
    D -->|Cmd 02 Multi School| G[Call SST632 multi-select]
    G --> H{Schools chosen}
    H -->|Yes| I[Show Multi-selected, lock field]
    H -->|No| J[Blank = all authorised schools]
    D -->|Enter / Accept| K[Run all validations]
    I --> K
    J --> K
    K --> L{Report month valid}
    L -->|No, show error| C
    L -->|Yes| M{At least one report X}
    M -->|No, show error| C
    M -->|Yes| N{Run-at date and time valid}
    N -->|No, show error| C
    N -->|Yes| O[Write selected school to work file]
    O --> P[Status = ACCEPT]
    P --> Q{Run-at date and time given}
    Q -->|Yes| R[Schedule SPM017JQ at that date and time]
    Q -->|No| S[Submit SPM017JQ immediately]
    R --> T[MSGJOBQ notification, end]
    S --> T
```

---

## 6. Decision Logic

The decision logic is a sequence of guarded validations, each of which on failure displays a
specific message and returns the user to the selection screen (no partial submission):

1. **Command key:** Return -> CANCEL + end; Multi School -> SST632; else continue.
2. **School (CHKSTR):** zero/blank -> all-authorised description; otherwise chain the school
   master (not found -> ERR,1); if found, run the SGM527 access check (not OK -> ERR,2).
3. **Report month:** blank -> ERR,9; not a valid month -> ERR,10; outside year range -> (year
   range message); later than system month -> ERR,11.
4. **Report flags:** neither flag "X" -> ERR,3; invalid marking -> ERR,4 ("Please use 'X' only").
5. **Run-at date:** both date and time zero -> skip; else invalid date -> ERR,5; earlier than
   today -> ERR,6.
6. **Run-at time:** zero with a date present -> ERR,7; invalid time -> ERR,8; same-day time in
   the past -> ERR,8.
7. **Confirm (Enter/Accept):** all valid -> write work file, return ACCEPT.

A command-key press (Return/Multi School) bypasses the confirm step (the screen loops back
without submitting).

---

## 7. State Transitions

The selection screen has one working state with these transitions:

- **New / corrected input -> Validating:** every input triggers the validation sequence.
- **Validating -> Screen (error):** any failed check returns to the screen with a message.
- **Validating -> Confirmed:** all checks pass and the user confirms; the work file is written
  and ACCEPT is returned.
- **Screen -> Cancelled:** Return is pressed; CANCEL is returned.
- **Controller: Setup -> Running:** scratch member created, SPM016 running.
- **Controller: Running -> Submitted:** ACCEPT, job submitted (immediately or scheduled),
  notification posted.
- **Controller: Running -> Cancelled:** CANCEL, scratch member removed.

---

## 8. Business Rules

The following is the complete Business Rules Wiki for this module, embedded verbatim.

# School Registration Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes, in plain business language, how the **School
Registration Listing** module works, the rules that govern it, the data it relies on,
and its external dependencies. It is the business-view companion to the User Stories
(`SPM016-User-Stories.md`) and the Entity Relationship Diagram (`SPM016-ERD.md`), and it
is embedded verbatim as section 8 of the Functional Specification.

The module lets a school administration user select a report month, one or two report
layouts, an optional school (or all authorised schools), and an optional "run at" date and
time, and then submit a batch report job that produces the School Registration Listing.

> **Module:** School Registration Listing (SPM016CL controller / SPM016 selection)
> **S No:** S654
> **Source of truth:** staged source in `01_SOURCE_FILE\SPM016CL_School_Registration_Listing\`
> (SPM016.RPG, SPM016CL.CLP, SPM016FM.DSPF). No live AS/400 access was used.

---

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

The School Registration Listing module is a **selection-plus-batch-print** function. It does
not print a report directly. Instead, an interactive selection screen (program SPM016,
driven by the CLP wrapper SPM016CL) collects:

- the **report month** (year and month, in YYYYMM form);
- the **report layouts** to produce -- "Details By School, Student #" and/or
  "Summary By School";
- the **school** to report on -- a single school, a multi-selection of schools, or blank
  meaning "all authorised schools";
- an optional **run at date** and **run at time**, so the report can be deferred to a later
  moment.

When the user confirms the selection, the controller submits a batch job (program
SPM017JQ) to the user's assigned report job queue. That batch job is what actually extracts
the data and lays out the pages of the listing. The selection screen's job is to validate the
input and to pass the validated selections (plus a work file holding the chosen school(s))
to the batch job.

In short, the module is a **front-end selector and scheduler** for a background report job.

---

## 2. How to Access This Module

- **Menu:** the module is reached from the menu option labelled **School Registration
  Listing** (S No S654).
- **Controller program:** the menu calls the controller program **SPM016CL**.
- **Selection program:** the controller runs the interactive selection program **SPM016**
  (display file SPM016FM, record format SCRN1).
- **Batch job:** after a confirmed selection, the controller submits the report job
  **SPM017JQ** to a job queue.

The controller sets up a session scratch work file before the screen opens, and cleans it up
if the user cancels (see BR-012).

---

## 3. User Stories

The full stories (roles, acceptance criteria) are in `SPM016-User-Stories.md`. Summary:

- **US-001** Select a report month for the listing
- **US-002** Choose one or both report layouts
- **US-003** Scope the listing to a school, several schools, or all authorised schools
- **US-004** Schedule the report for a later date and time
- **US-005** Have the system validate the selection before submission
- **US-006** Be prevented from reporting on a school the user is not authorised for
- **US-007** Submit the selection so the report runs as a background job
- **US-008** Cancel without leaving any stray data behind

---

## 4. Business Rules

### BR-001: Entry is a two-stage controller + selection program
The module is entered through the CLP controller SPM016CL, which first prepares a
session scratch work file (a member of the work file) and then runs the interactive
selection program SPM016. The controller passes the report month, the two report flags,
the school-selection flag, the run-at date, the run-at time, and a cancel/accept status
into SPM016, and reads the status back.
Source: SPM016CL.CLP lines 32-42 (MBRGET / ADDMBR / OVRDBF / CALL SPM016).

### BR-002: The report month is mandatory
The report month (year/month) must not be blank. If it is blank the screen returns the user
to the selection with the error "Report month must not be blank!".
Source: SPM016.RPG line 81 (WREPYM IFEQ *ZERO -> ERR,9, back to screen).

### BR-003: The report month must be a valid month in YYYYMM form
The entered report month is converted from a month/day value and checked that it is a valid
calendar date (a real DDMMYYYY). If it is not valid, the screen returns the user with the
error "Report month must be in YYYYMM format".
Source: SPM016.RPG lines 86-108 (build DMY date, call DAT507 to normalise, call SGM525 to
validate; on failure ERR,10).

### BR-004: The report month must be within the valid year range and not in the future
After normalising the report month, the system checks it against the valid year range and
rejects it if it is not. The report month must also not be later than the current system
month; if it is, the screen returns the error "Report month must be <= system month".
Source: SPM016.RPG lines 110-124 (DAT506 year-range check; WREPYM IFGT WSYSYM -> ERR,11).

### BR-005: At least one report layout must be selected, using the letter X only
The two report layout flags (report 1 "Details By School, Student #", report 2 "Summary By
School") each accept only the letter "X" to mean "include". At least one of the two must be
selected; if neither is selected the screen returns the error "At least one report must be
selected". Selecting a value other than "X" produces the "Please use 'X' only" handling.
Source: SPM016.RPG lines 127-135 (WREP1 IFNE 'X' ANDNE WREP2 'X' -> ERR,3; DSPF SPM016FM
lines 60-74 label the two reports and the "(X)" marker).

### BR-006: The school is optional; blank means all authorised schools
The school entry is optional. If left blank the listing covers "all authorised schools"
(the screen description changes to "(Blank = all authorised schools)"). This is the default
shown when the user does not pick a specific or multi-selected school.
Source: SPM016FM.DSPF lines 77-78 (DSC 01/02 text); SPM016.RPG lines 66-74 and 305-307
(WTRNUM = 0 path).

### BR-007: A specific school must exist in the school master
When a specific school number is entered, it is checked against the school master file. If
no such school exists, the screen returns the error "School selected does not exist." and the
school name is blanked.
Source: SPM016.RPG CHKSTR subroutine, lines 299-313 (CHAIN TBLSTR; if not found ERR,1).

### BR-008: A specific school must be one the user is authorised to access
When a specific school number is entered, after confirming the school exists, the system
calls the school access-authority check (SGM527) with the user's internal user number and
the school code. If the check returns not-OK, the screen returns the error "You are not
authorised to access this school." and processing stops (the selection is not submitted).
This is the module's primary data-access control.
Source: SPM016.RPG lines 318-331 (MOVEL OUTCDA; CALL SGM527 with INUSR# and WTRNUM;
OUTCDA IFNE 'Y' -> ERR,2, SETON 21, GOTO START). Column 7 is blank on these lines (the
`|`/`--`/`12012` marks in columns 1-5 are change markers), so this call is active code.

### BR-009: Multi-school selection is delegated to a helper and shown as locked
Command key Cmd 02 ("Multi School") calls the multi-select helper SST632, which lets the user
tick one or many schools and stores them in the work file. If the helper reports that a
selection was made, the screen sets the school field to "Multi-selected", locks it (write
protect), and marks the school-selection flag "Y". If no selection was made, the flag is
reset to "N" and the blank = all description is shown.
Source: SPM016.RPG lines 58-75 (*INKB Cmd02 -> CALL SST632; MTRNUM IFEQ 'Y' path);
SST632.RPG header lines 7-8 (stores selected schools in WRKDLC, multi-member).

### BR-010: The run-at date is optional and, if entered, must be a valid, non-past date
The "Run at Date" (DD/MM/YYYY) is optional. If a run-at date is entered, it must be a valid
date (otherwise "Invalid Run at Date entered.") and it must not be earlier than the current
system date (otherwise "Run at Date cannot be before Current Date."). If both the run-at date
and run-at time are zero/blank the date/time validation is skipped entirely.
Source: SPM016.RPG lines 140-205 (skip when both zero; DAT505 / IDATE validity -> ERR,5;
DATCHG to YMD; compare against system date -> ERR,6).

### BR-011: The run-at time is optional and, if entered, must be a valid, non-past time
The "Run at Time" (HH:MM:SS) is optional but must be a valid time. It can only be zero if the
run-at date is blank (otherwise "Run at Time can only be 0 if the Run at Date is blank.").
It must be a valid time of day -- valid hours, minutes and seconds (otherwise "Invalid Run at
Time entered."). If the run-at date is today, the run-at time must not be earlier than the
current system time.
Source: SPM016.RPG lines 209-244 (WRUNTM IFEQ 0 -> ERR,7; range check -> ERR,8; split into
minutes/seconds -> ERR,8; same-day QTIME comparison -> ERR,8).

### BR-012: Confirming the selection writes the chosen school to the session work file
When the user confirms (Enter / Accept), the selected school is written to the session
work file (a member of the work file, keyed by the school/store number). This work file is
what the batch job later reads to know which school(s) to include. When a specific single
school is chosen the flag is "Y"; when nothing specific is chosen the flag is "N" (all
authorised schools). Multi-selected schools are written by the SST632 helper, not by this
step.
Source: SPM016.RPG WRTDTA subroutine, lines 262-295 (MOVE WTRNUM to WSTORE; WRITE RWRKDLC);
SPM016CL.CLP lines 34, 58-70 (OVRDBF WRKDLC member; pass &MBR1 to SPM017JQ).

### BR-013: A confirmed selection sets ACCEPT; a Return key sets CANCEL
Confirming a valid selection sets the returned status to "ACCEPT". Pressing Cmd 01 (Return)
at any point sets the status to "CANCEL". The controller inspects this status to decide
whether to run the batch job or to clean up.
Source: SPM016.RPG lines 53-55 (Cmd01 -> 'CANCEL'), 250-251 (WRTDTA -> 'ACCEPT');
SPM016CL.CLP lines 40-42 (IF &CANCOD = 'CANCEL' -> END1).

### BR-014: On cancel the scratch work-file member is removed
If the selection ends in CANCEL, the controller removes (zaps) the session scratch work-file
member that was created at start-up, so no stray member is left behind. On a completed run
the member is released by the end-of-job file-override cleanup.
Source: SPM016CL.CLP line 73 (ZAPMBR WRKDLC &MBR1 on END1), line 74 (DLTOVR *ALL).

### BR-015: The report job is submitted to the user's assigned job queue
After a successful selection, the controller reads the user's assigned report job queue from
a menu option (option value 8228) and submits the report job SPM017JQ to that queue. A
message job-queue notification (MSGJOBQ) is then raised to inform the user that the report
job has been submitted.
Source: SPM016CL.CLP lines 48-52 (CHGVAR 8228; CALL MENU16 to get &CTLQAL job queue),
lines 62-63 and 70 (CALL MSGJOBQ 'SPM017JQ').

### BR-016: A run-at date and time defers the batch job
If a valid run-at date and time were supplied, the controller schedules the batch job SPM017JQ
to start at that date and time. If no run-at date/time was supplied, the job is submitted
immediately to the job queue. The report month, report flags, school-selection flag and work-
file member are passed to the job as its parameters.
Source: SPM016CL.CLP lines 55-71 (IF &XRUNDT = 0 -> immediate SBMJOB; else SBMJOB with
SCDDATE/SCDTIME; both submit CALL SPM017JQ with &REPYMC, &REP1, &REP2, &MTRNUM, &MBR1).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SPM016CL starts] --> B[Create scratch work-file member]
    B --> C[Run SPM016 selection screen]
    C --> D{Key pressed}
    D -->|Cmd 01 Return| E[Status = CANCEL]
    E --> F[Remove scratch member, end]
    D -->|Cmd 02 Multi School| G[Call SST632 multi-select]
    G --> H{Schools chosen}
    H -->|Yes| I[Show Multi-selected, lock field]
    H -->|No| J[Blank = all authorised schools]
    D -->|Enter / Accept| K[Run all validations]
    I --> K
    J --> K
    K --> L{Report month valid}
    L -->|No, show error| C
    L -->|Yes| M{At least one report X}
    M -->|No, show error| C
    M -->|Yes| N{Run-at date and time valid}
    N -->|No, show error| C
    N -->|Yes| O[Write selected school to work file]
    O --> P[Status = ACCEPT]
    P --> Q{Run-at date and time given}
    Q -->|Yes| R[Schedule SPM017JQ at that date and time]
    Q -->|No| S[Submit SPM017JQ immediately]
    R --> T[MSGJOBQ notification, end]
    S --> T
```

---

## 6. Validation Rules

All validation is performed by SPM016 after each screen input. On any failure the screen is
re-displayed with the relevant message and the user can correct and re-submit.

| # | Field | Rule | Error shown |
|---|-------|------|-------------|
| 1 | Report month | Must not be blank | Report month must not be blank! |
| 2 | Report month | Must be a valid calendar month (YYYYMM) | Report month must be in YYYYMM format. |
| 3 | Report month | Must be within the valid year range | (returned via the year-range check message) |
| 4 | Report month | Must not be later than the current system month | Report month must be <= system month. |
| 5 | Report flags | At least one of the two reports selected | At least one report must be selected. |
| 6 | Report flags | Only the letter X is accepted | Please use 'X' only |
| 7 | School | A specific school must exist in the school master | School selected does not exist. |
| 8 | School | A specific school must be authorised for the user | You are not authorised to access this school. |
| 9 | Run-at date | Must be a valid date (if entered) | Invalid Run at Date entered. |
| 10 | Run-at date | Must not be before the current date | Run at Date cannot be before Current Date. |
| 11 | Run-at time | Can only be 0 when the run-at date is blank | Run at Time can only be 0 if the Run at Date is blank. |
| 12 | Run-at time | Must be a valid time of day (HH:MM:SS) | Invalid Run at Time entered. |
| 13 | Run-at time | If the date is today, must not be in the past | Invalid Run at Time entered. |

The screen also displays the current system date (with century) for the user's reference.

---

## 7. Data Entities

Business names, with the physical file name in parentheses:

- **School Master** (TBLSTR) -- the list of schools; used to confirm a school exists and to
  look up its name.
- **School Store Extended** (TBLSTX) -- extended school/store attributes; used by the access
  authority check.
- **User Menu Preference** (MENUPRF) -- maps a login user to an internal user number; used to
  identify the signed-on user.
- **Menu Control** (MENUCTL) -- menu/program registration; opened at start.
- **Sales Team / Staff** (MKTSLP) -- sales team and staff records; used by the access
  authority check to derive the schools a user may access.
- **School Access Authority** (SCHUAL) -- the user-to-school access authorisations; the
  primary source for the school access check.
- **Session Work File** (WRKDLC) -- a scratch work file (multi-member) that carries the
  selected school(s) to the report job.
- **Report Job Output** (SPM017JQ report) -- the generated listing. The batch job itself is
  not staged, so its exact output layout is: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---------|---------|--------------|
| SPM016CL | Controller: work-file setup, run SPM016, submit report job | Available (this module) |
| SPM016 | Interactive selection and validation | Available (this module) |
| SST632 | Multi-school selection helper (writes schools to the work file) | Available (staged subprogram) |
| SGM527 | School access-authority check (user + school) | Available (staged subprogram) |
| SGM525 | Validate that a value is a valid calendar date | Available (staged subprogram) |
| DAT505 | Convert a date to system format | Available (staged subprogram) |
| DAT506 | Validate a date is within the valid year range | Available (staged subprogram) |
| DAT507 | Convert a date between formats (DMY/YMD) | Available (staged subprogram) |
| DATE10 | Retrieve the current system date with century | Available (staged subprogram) |
| IDATE | Validate a date value | Available (staged subprogram) |
| DATCHG | Change a date between formats (SYS to YMD) | Not found (3-line stub) |
| DATGET | Retrieve the system date | Not found (4-line stub) |
| MBRGET | Generate a member name for the scratch work file | Available (staged subprogram) |
| ADDMBR | Add the scratch member to the work file | Available (staged subprogram) |
| ZAPMBR | Remove the scratch member on cancel | Available (staged subprogram) |
| MENU16 | Read a menu option value (the report job queue) | Available (staged, SST930 folder) |
| MSGJOBQ | Post a job-queue submission notification | Available (staged subprogram) |
| SPM017JQ | The batch report job that produces the listing | Not found (batch JQ) |

### Database Files Used

| File | Role | Availability |
|------|------|--------------|
| TBLSTR | School master (validate school, look up name) | Available (staged) |
| TBLSTX | School store extended (access check) | Referenced by SGM527/SST632; definition not staged here |
| MENUPRF | User to internal-user-number map | Available (staged) |
| MENUCTL | Menu control | Available (staged) |
| SCHUAL | School access authority (user + school) | Available (staged) |
| MKTSLP | Sales team / staff (access check) | Referenced by SGM527; definition not staged here |
| WRKDLC | Session scratch work file (selected school(s)) | Available (staged) |

---

## 9. Security and Authorization

- **Entry gate:** the controller SPM016CL performs **no SGM580 or GETUSR program-level
  authority call**. Access to the module itself is enforced by the calling menu and by IBM i
  object authority. This is flagged as a deviation from the common SGM580 entry pattern used
  by many sibling modules.
- **Menu / user registration:** at start, SPM016 chains the menu control file (MENUCTL) and
  looks up the signed-on user in the user menu preference file (MENUPRF) by user ID to obtain
  the user's internal user number. If the user is not found there, the internal user number
  is set to zero.
- **School data access:** the meaningful data control is the **school access-authority check
  (SGM527)** performed inside SPM016 whenever a specific school is entered, and inside SST632
  for multi-selection. SGM527 returns OK only if the user is authorised for that school (via
  the school access authority file, or via the sales team / staff chain). A user who is not
  authorised for a specific school is blocked with "You are not authorised to access this
  school."
- **Internal user number:** if the user has no user menu preference record, the internal user
  number is zero; SGM527 treats a zero user number as not-authorised, so a specific school
  would be rejected for such a user (blank = all mode is not subject to the per-school check
  in SPM016).

---

## 10. Error Messages

Messages shown on the selection screen (from the DSPF/RPG message table):

| No | Message |
|----|---------|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Report month must not be blank! |
| 10 | Report month must be in YYYYMM format. |
| 11 | Report month must be <= system month. |

Screen descriptions:
- (Blank = all) / (Blank = all authorised schools) / Multi-selected -- for the school field.

---

## 11. Known Gaps and Business Risks

- **SPM017JQ (the batch report job) is not staged.** The exact contents, selection logic and
  page layout of the generated School Registration Listing are therefore: Unable to determine
  from source code. The front-end selection, validation and submission logic is fully
  documented; only the background report generator is out of scope.
- **DATCHG and DATGET are only staged as stubs** (3-4 line placeholders). They are called by
  SPM016 for date conversion and system-date retrieval. Their exact behaviour is: Unable to
  determine from source code. The surrounding logic (which format each converts) is documented
  from the call parameters.
- **TBLSTX and MKTSLP file definitions are not staged in this module folder.** They are
  referenced by SGM527 and SST632 for the access-authority check; their field definitions
  are: Unable to determine from source code.
- **Command key Cmd 04 (Multi Course Unit)** is defined on the selection screen (DSPF) but has
  no corresponding handling branch in SPM016; its behaviour is: Unable to determine from
  source code. It appears to be a leftover or reserved key.
- **The multi-select path (SST632) handles its own school-authority logic.** SPM016 trusts
  SST632's "selected / not selected" return for multi-school mode and does not re-check each
  selected school individually in SPM016.
- **Work file reuse:** the session work file (WRKDLC) is shared with other functions; its
  content beyond the selected school number (e.g. department and charge fields) is not
  populated by this module.

---

## 12. Considerations for Modernisation

- The selection screen is a single fixed-format DSPF record with many indicator-driven
  states; it would map cleanly to a modern form with server-side validation.
- The report-month, run-at date and run-at time validations rely on several small date
  subroutines (DAT505, DAT506, DAT507, DATE10, IDATE, DATCHG, DATGET, SGM525); consolidating
  these into one date-validation service would remove duplication and the stub dependencies.
- The two-stage controller (work-file scratch member + batch job) is a natural fit for a
  request/response pattern with a job scheduler; the current job-queue option (8228) and
  schedule-at date/time behaviour would carry over as a scheduling option.
- The school access-authority check (SGM527) is the single source of truth for which schools
  a user may see; keeping it as one well-documented service and applying it consistently
  (including in multi-select) is the key security property to preserve.


---

## 9. User Stories

The following is the complete User Stories for this module, embedded verbatim.

# School Registration Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user-facing stories for the **School Registration Listing**
module (S No S654) in plain business language. Each story names a role, states the need and
its benefit, and lists testable acceptance criteria that are traceable to the staged source
(SPM016CL.CLP, SPM016.RPG, SPM016FM.DSPF and the staged helper programs). Roles are written
in business terms, not program names.

---

## Metadata

| Item | Value |
|------|-------|
| Module | School Registration Listing (S654) |
| Primary program | SPM016 |
| Controller | SPM016CL |
| Menu | School Registration Listing |
| Access level | School administration user; per-school data access enforced by the school access-authority check |
| Source files | SPM016CL.CLP, SPM016.RPG, SPM016FM.DSPF; staged helpers SST632, SGM527, SGM525, DAT505, DAT506, DAT507, DATE10, IDATE, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ |

---

## Story Map Overview

| Epic | Stories |
|------|---------|
| Epic 1: Choose the report parameters | US-001, US-002, US-003 |
| Epic 2: Schedule the report | US-004 |
| Epic 3: Get reliable, validated selections | US-005, US-006 |
| Epic 4: Submit and clean up | US-007, US-008 |

---

## How to Access This Module

A school administration user opens the **School Registration Listing** option from the menu.
The selection screen opens showing the current system date, a school field, a year/month
field, the two report-layout options, and the optional run-at date and time fields.

---

## Epic 1: Choose the report parameters

### US-001 | Select a report month for the listing
**As a** school administration user,
**I want to** choose the year and month the listing should cover,
**so that** I get the registration listing for exactly the period I need.

Acceptance criteria:
- I can enter the year and month in YYYYMM form.
- If I leave it blank, I am told "Report month must not be blank!" and can re-enter.
- If I enter a value that is not a real month, I am told "Report month must be in YYYYMM
  format." and can re-enter.
- If I enter a month later than the current system month, I am told "Report month must be <=
  system month." and cannot proceed past that error.

### US-002 | Choose one or both report layouts
**As a** school administration user,
**I want to** choose which report layout(s) to produce,
**so that** I can get a detailed listing, a summary, or both.

Acceptance criteria:
- I can mark "1. Details By School, Student #" and/or "2. Summary By School" with the letter X.
- If I do not mark at least one report, I am told "At least one report must be selected."
- Only the letter X is accepted to mark a report; any other marking is rejected with
  "Please use 'X' only".

### US-003 | Scope the listing to a school, several schools, or all authorised schools
**As a** school administration user,
**I want to** limit the listing to a particular school, a set of schools, or all of my
authorised schools,
**so that** the listing matches the scope I am working in.

Acceptance criteria:
- I can leave the school field blank to mean "all authorised schools".
- I can enter a specific school number; if it does not exist I am told "School selected does
  not exist." and the name field is blanked.
- I can press Cmd 02 to open the multi-school helper, tick one or many schools, and return;
  the school field then shows "Multi-selected" and is locked.
- If the multi-select helper returns no selection, the field reverts to the "all authorised
  schools" description.

## Epic 2: Schedule the report

### US-004 | Schedule the report for a later date and time
**As a** school administration user,
**I want to** optionally set a "run at" date and time,
**so that** the report can be generated later (for example off-peak) instead of right now.

Acceptance criteria:
- I can leave both run-at date and time blank; the report is then submitted immediately.
- If I enter a run-at date, it must be a valid date; otherwise "Invalid Run at Date entered."
- If I enter a run-at date earlier than today, I am told "Run at Date cannot be before
  Current Date."
- If I enter a run-at time, it must be a valid time; otherwise "Invalid Run at Time entered."
- A run-at time of 0 is only allowed when the run-at date is blank; otherwise I am told
  "Run at Time can only be 0 if the Run at Date is blank."
- If the run-at date is today, the run-at time must not be in the past.
- When a valid run-at date and time are given, the report job is scheduled to start at that
  date and time.

## Epic 3: Get reliable, validated selections

### US-005 | Have the system validate the selection before submission
**As a** school administration user,
**I want to** the selection to be validated before it is sent to the report job,
**so that** an invalid selection never runs as a background job.

Acceptance criteria:
- The report month, report flags, school and run-at date/time are all validated together.
- On any validation failure, the screen stays open with the relevant message and I can
  correct and re-submit; nothing is submitted until every check passes.

### US-006 | Be prevented from reporting on a school the user is not authorised for
**As a** school administration user,
**I want to** be blocked from selecting a school I have no authority over,
**so that** I can only produce listings for schools I am allowed to see.

Acceptance criteria:
- When I enter a specific school, the system checks my access authority for that school.
- If I am not authorised, I am told "You are not authorised to access this school." and the
  selection is not submitted.
- The same access-authority check applies when I pick schools through the multi-school helper.

## Epic 4: Submit and clean up

### US-007 | Submit the selection so the report runs as a background job
**As a** school administration user,
**I want to** confirm my selection and have the report generated as a background job,
**so that** I am not kept waiting at the screen while the report is produced.

Acceptance criteria:
- On confirming a valid selection, my chosen school(s) are recorded for the report job.
- The report job is submitted to my assigned report job queue.
- If I scheduled a run-at date/time, the job is scheduled for that time; otherwise it runs
  immediately.
- I receive a notification that the report job has been submitted.

### US-008 | Cancel without leaving any stray data behind
**As a** school administration user,
**I want to** be able to cancel the selection,
**so that** I leave the module without starting a report or leaving temporary data behind.

Acceptance criteria:
- Pressing Cmd 01 (Return) cancels the selection and closes the screen.
- On cancel, the temporary session work file created at start is removed.
- No report job is submitted when I cancel.

---

## Known Gaps and Business Risks

- The actual report generator (SPM017JQ) is not staged, so the exact listing contents and
  page layout are: Unable to determine from source code. The stories above cover the
  selection, validation, scheduling and submission that the staged source does document.
- Two date helper programs (DATCHG, DATGET) are only staged as stubs; their exact behaviour
  is: Unable to determine from source code. The validations they support are documented from
  the call parameters.
- The multi-select helper (SST632) performs its own per-school access checks; SPM016 trusts
  the helper's selection result in multi-school mode.

---

## Considerations for Modernisation

- The single screen with many indicator-driven states and several small date subroutines is a
  good candidate for a modern validated form with one consolidated date-validation service.
- The two-stage "record the selection, then submit a scheduled background job" pattern maps
  directly to a request/job-scheduler design, preserving the run-at date/time option.
- Centralising the school access-authority check (applied in both single and multi-select
  paths) keeps the per-school data access control consistent across the module.


---

## 9A. Embedded ERD (Business View)

The following is the complete Entity Relationship Diagram (Business View) for this module, embedded verbatim.

# School Registration Listing
## Entity Relationship Diagram (Business View)
> **Module:** School Registration Listing (SPM016CL / SPM016)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, TBLSTX, MENUPRF, MENUCTL, SCHUAL, MKTSLP, WRKDLC
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|-----------------|---------------|-----|---------------------|
| School | TBLSTR | Store Number | Confirms a selected school exists; provides the school name |
| School Store Extended | TBLSTX | Store Number | Extended school attributes used by the access-authority check |
| User Menu Preference | MENUPRF | Login user | Maps the signed-on login to an internal user number and per-user defaults |
| Menu Control | MENUCTL | (system/menu key) | System/menu control record opened at start |
| School Access Authority | SCHUAL | User number + Store number | The user-to-school access authorisations (user access level control) |
| Sales Team / Staff | MKTSLP | User number | Sales team / staff records used to derive the schools a user may access |
| Session Work File | WRKDLC | Store number + Department | Scratch multi-member file carrying the selected school(s) to the report job |

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_ACCESS_AUTHORITY }o--|| SCHOOL : "restricts access to"
    USER_MENU_PREFERENCE ||--o{ SCHOOL_ACCESS_AUTHORITY : "provides user number"
    SALES_STAFF ||--o{ SCHOOL_ACCESS_AUTHORITY : "derives authority for"
    SCHOOL ||--o{ SCHOOL_STORE_EXTENDED : "extends"
    SCHOOL ||--o{ SESSION_WORK_FILE : "selected in"

    SCHOOL {
        int StoreNumber PK
        string SchoolName
        string ShortName
        int RegionNumber
    }
    SCHOOL_ACCESS_AUTHORITY {
        int UserNumber PK
        int StoreNumber PK
        int AccessLevel
        string DefaultFlag
    }
    USER_MENU_PREFERENCE {
        string LoginUser PK
        int UserNumber
        string DefaultMenu
        string OverrideJobQueue
    }
    SCHOOL_STORE_EXTENDED {
        int StoreNumber PK
        string ExtendedFlag
    }
    SALES_STAFF {
        int UserNumber
        string TeamType
    }
    SESSION_WORK_FILE {
        int StoreNumber PK
        int Department PK
        decimal TotalCharges
    }
    MENU_CONTROL {
        string SystemName
        string ScreenName
    }
```

---

## 3. Entity Definitions

### 3.1 School (TBLSTR)
The school master. SPM016 chains this file by the entered school number to confirm the
school exists and to display its name.

| Field | Type | Business meaning |
|-------|------|------------------|
| STRNUM | 3S 0 (numeric) | Store / school number (key) |
| STRNAM | 30A | School / store name |
| STSHRT | 8A | Short name |
| REGNUM | 3 0 | Region number |
| (others) | - | Many further store attributes (address, phone, tax, POS, etc.); not used by this module |

### 3.2 School Store Extended (TBLSTX)
Extended school/store attributes referenced by the access-authority check (SGM527) and the
multi-select helper (SST632).

| Field | Type | Business meaning |
|-------|------|------------------|
| (store key) | - | Keyed on the school/store number |
| STBSCI | 1A | An extended school indicator referenced by SGM527 when testing chain authority |

Note: the full TBLSTX definition is not staged in this module folder; fields beyond those
referenced by the access check are: Unable to determine from source code.

### 3.3 User Menu Preference (MENUPRF)
Maps a signed-on login to per-user menu preferences and an internal user number. SPM016 chains
this file by the login user to obtain the internal user number used for the access check.

| Field | Type | Business meaning |
|-------|------|------------------|
| MENPRF | 10A | Login user (key) |
| MENUSR | 5 0 | Internal user number |
| MENDEF | 6A | Default menu |
| MENJBD | 10A | Default job description |
| MENPRQ | 10A | Override output queue |
| MENUJQ | 10A | User's override job queue |
| MENCMP | 3S 0 | Default G/L company |

### 3.4 Menu Control (MENUCTL)
System/menu control record. Opened and chained at start; supplies system/menu naming.

| Field | Type | Business meaning |
|-------|------|------------------|
| CTLNAM | 40A | System name |
| CTLCTR | 40A | System name (centered) |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name |
| CTLUS1..CTLUS5 | 10A each | Fast-path user entries |

### 3.5 School Access Authority (SCHUAL)
The user access level control: which internal user may access which school, at what level.
This is the primary source for the school access check.

| Field | Type | Business meaning |
|-------|------|------------------|
| SCHNUM | 5 0 | User number (internal) (key, part 1) |
| STRNUM | 3 0 | Store / school number (key, part 2) |
| SCHALN | 1 0 | User access level |
| SCHDFS | 1A | Default flag |

### 3.6 Sales Team / Staff (MKTSLP)
Sales team / staff records used by the access-authority check to derive, from the user's team
membership, the schools the user may access.

| Field | Type | Business meaning |
|-------|------|------------------|
| (user key) | - | Keyed on the internal user number |
| MKSTYP | 1A | Team / authority type (e.g. Chain) referenced by SGM527 |

Note: the full MKTSLP definition is not staged in this module folder; fields beyond those
referenced by SGM527 are: Unable to determine from source code.

### 3.7 Session Work File (WRKDLC)
A scratch, multi-member work file that carries the selected school(s) to the report job.
SPM016 (single school) and SST632 (multi-school) write the chosen school number(s); the
controller creates a session member for it and the report job reads it.

| Field | Type | Business meaning |
|-------|------|------------------|
| WSTORE | 3 0 | Store / school number (key, part 1) |
| WDEPT | 3 0 | Department number (key, part 2) |
| WCHARG | 9 2 | Total charges |
| WCAMTD | 9 2 | Type D charges |
| WCAMTT | 9 2 | Type T charges |
| WCAMTO | 9 2 | Type O charges |

---

## 4. Relationship Descriptions

- **School Access Authority -> School (many-to-one):** each access-authority record names a
  school (store number). It restricts which school a given user may access.
- **User Menu Preference -> School Access Authority (one-to-many):** a login maps to one
  internal user number, which may have many school access-authority rows. The internal user
  number looked up from the user menu preference is the key used in the access check.
- **Sales Team / Staff -> School Access Authority (one-to-many, derived):** the access check
  also derives a user's permitted schools from the user's sales team / staff membership. This
  relationship is expressed by the SGM527 logic rather than a direct key reference.
- **School -> School Store Extended (one-to-many):** a school has extended attributes.
- **School -> Session Work File (one-to-many):** the session work file records the school(s)
  selected for a report run; each selected school is stored by its store number.

---

## 5. Key Design Notes

- The module is data-read-only with respect to the master files: it reads TBLSTR, MENUPRF,
  MENUCTL, and (via SGM527/SST632) SCHUAL, MKTSLP and TBLSTX, and writes only the scratch
  WRKDLC session member. No master file is updated by this module.
- The chain of trust for data access is: login user -> internal user number (MENUPRF) ->
  school access (SCHUAL and/or sales team MKTSLP via SGM527). A specific school is only
  accepted if this chain authorises it.
- The session work file is a multi-member file; a fresh member is created per session so
  concurrent selections do not overwrite each other.
- The report job (SPM017JQ) is the consumer of the work file plus the selection parameters;
  it is not part of this ERD because it is not staged.

---

## 6. Known Gaps and Migration Notes

- **SPM017JQ** (the report job) is not staged, so the report output entity/tables it reads or
  writes are: Unable to determine from source code.
- **TBLSTX** and **MKTSLP** full definitions are not staged in this module folder; only the
  fields referenced by the access check are described above. The remainder is: Unable to
  determine from source code.
- On migration, the per-school access-authority model (SCHUAL + sales-team derivation) should
  be preserved as a single authoritative check applied in both single-school and multi-school
  paths.

---

## Diagram File Index

| Figure | File name | Status |
|--------|-----------|--------|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2 above) |

---

## Version History

| Version | Date | Note |
|---------|------|------|
| 2.0 | December 2026 | Business View v2 ERD for S654 School Registration Listing, built from staged source (SPM016CL/SPM016/SPM016FM + staged helper files) |


---

## 10. Validation Rules

(Repeated here for the FS; the authoritative, sourced list is in the embedded Business Rules
Wiki, section 6.)

| # | Field | Rule | Message |
|---|-------|------|---------|
| 1 | Report month | Must not be blank | Report month must not be blank! |
| 2 | Report month | Must be a valid calendar month | Report month must be in YYYYMM format. |
| 3 | Report month | Must be within the valid year range | (year-range message) |
| 4 | Report month | Must not be later than the current system month | Report month must be <= system month. |
| 5 | Report flags | At least one report selected | At least one report must be selected. |
| 6 | Report flags | Only the letter X accepted | Please use 'X' only |
| 7 | School | Specific school must exist in the school master | School selected does not exist. |
| 8 | School | Specific school must be authorised for the user | You are not authorised to access this school. |
| 9 | Run-at date | Must be a valid date (if entered) | Invalid Run at Date entered. |
| 10 | Run-at date | Must not be before the current date | Run at Date cannot be before Current Date. |
| 11 | Run-at time | Can only be 0 when the run-at date is blank | Run at Time can only be 0 if the Run at Date is blank. |
| 12 | Run-at time | Must be a valid time of day | Invalid Run at Time entered. |
| 13 | Run-at time | If the date is today, must not be in the past | Invalid Run at Time entered. |

---

## 11. Business Objects

| Business object | Backing file(s) | Notes |
|-----------------|-----------------|-------|
| School | TBLSTR | Read: existence and name |
| User profile | MENUPRF | Read: login to internal user number and defaults |
| Menu control | MENUCTL | Read: system/menu context at start |
| School access authority | SCHUAL | Read (via SGM527): user-to-school access |
| Sales team / staff | MKTSLP | Read (via SGM527): team-derived access |
| School store extended | TBLSTX | Read (via SGM527/SST632): extended attributes |
| Selection work file | WRKDLC | Write: selected school(s) to the report job |

---

## 12. Database Analysis

The module reads TBLSTR, MENUPRF, MENUCTL and (through SGM527/SST632) SCHUAL, MKTSLP and
TBLSTX, and writes the scratch WRKDLC member. No master file is updated.

### 12.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_ACCESS_AUTHORITY }o--|| SCHOOL : "restricts access to"
    USER_MENU_PREFERENCE ||--o{ SCHOOL_ACCESS_AUTHORITY : "provides user number"
    SALES_STAFF ||--o{ SCHOOL_ACCESS_AUTHORITY : "derives authority for"
    SCHOOL ||--o{ SCHOOL_STORE_EXTENDED : "extends"
    SCHOOL ||--o{ SESSION_WORK_FILE : "selected in"

    SCHOOL {
        int StoreNumber PK
        string SchoolName
        string ShortName
        int RegionNumber
    }
    SCHOOL_ACCESS_AUTHORITY {
        int UserNumber PK
        int StoreNumber PK
        int AccessLevel
        string DefaultFlag
    }
    USER_MENU_PREFERENCE {
        string LoginUser PK
        int UserNumber
        string DefaultMenu
        string OverrideJobQueue
    }
    SCHOOL_STORE_EXTENDED {
        int StoreNumber PK
        string ExtendedFlag
    }
    SALES_STAFF {
        int UserNumber
        string TeamType
    }
    SESSION_WORK_FILE {
        int StoreNumber PK
        int Department PK
        decimal TotalCharges
    }
    MENU_CONTROL {
        string SystemName
        string ScreenName
    }
```

### 12.2 TBLSTR (School)
Read by SPM016 (chain by store number) to confirm the school exists and to display its name.
Key: STRNUM. Notable fields: STRNAM (name), STSHRT (short name), REGNUM (region number); many
further store attributes are not used by this module.

### 12.3 MENUPRF (User Menu Preference)
Read by SPM016 (chain by login user) to obtain the internal user number. Key: MENPRF. Fields:
MENUSR (internal user number), MENDEF (default menu), MENJBD (default job description), MENPRQ
(override outq), MENUJQ (override jobq), MENCMP (default G/L company).

### 12.4 MENUCTL (Menu Control)
Read by SPM016 (opened and chained at start) for system/menu context. Fields: CTLNAM, CTLCTR,
CTLSHT, CTLSCR, CTLUS1..CTLUS5.

### 12.5 SCHUAL (School Access Authority)
Read via SGM527 (chain by internal user number + store number) for the access check. Fields:
SCHNUM (user number), STRNUM (store number), SCHALN (access level), SCHDFS (default flag).

### 12.6 MKTSLP (Sales Team / Staff) and TBLSTX (School Store Extended)
Read via SGM527 / SST632 for team-derived access and extended school attributes. Their full
definitions are not staged in this module folder; fields beyond those referenced by the access
check are: Unable to determine from source code.

### 12.7 WRKDLC (Session Work File)
Written by SPM016 (single school) and SST632 (multi-school) to record the selected school(s)
for the report job. Key: WSTORE + WDEPT. Fields: WSTORE (store number), WDEPT (department),
WCHARG (total charges), WCAMTD/WCAMTT/WCAMTO (type D/T/O charges). A session member is created
and overridden by the controller for the run.

---

## 13. Data Flow

1. Controller generates a work-file member name (MBRGET) and overrides the work file to it.
2. Selection screen input (month, reports, school, run-at) is validated by SPM016.
3. The school access check (SGM527) reads SCHUAL and MKTSLP (and TBLSTX) keyed on the internal
   user number and school.
4. On confirm, SPM016 writes the selected school number to the work-file session member.
5. The controller passes the report month, report flags, school-selection flag, run-at
   date/time and the member name to the report job SPM017JQ.
6. SPM017JQ (not staged) reads the work-file member and the parameters to extract and lay out
   the listing. Its detailed data flow is: Unable to determine from source code.

---

## 14. User Interface Analysis

Screen: SPM016FM / SCRN1 (printable). Fields, in business language:

| Field | Business meaning | Type |
|-------|------------------|------|
| Title | Screen title (School Registration Listing) | output |
| Current system date | Today's date, shown for reference (with century) | output |
| Current time | The time, shown for reference | output |
| School | School number to report on (blank = all authorised; Cmd 02 = multi) | input |
| School name / description | Name of the selected school, or the state description (all / all authorised / multi-selected) | output |
| Year / Month | Report month (YYYYMM) | input |
| Report 1: Details By School, Student # | Mark X to include this layout | input |
| Report 2: Summary By School | Mark X to include this layout | input |
| Run at Date | Optional DD/MM/YYYY to defer the report | input |
| Run at Time | Optional HH:MM:SS to defer the report | input |
| Error line | Validation / error message | output |
| Command keys | Cmd 01 Return; Cmd 02 Multi School; Cmd 04 Multi Course Unit; Cmd 07 Accept Selections | - |

Notes: Cmd 04 (Multi Course Unit) is defined on the screen but has no handling branch in
SPM016 (see Technical Observations). The accept is triggered by the keyboard-entry / accept
action after validation.

---

## 15. Reports

The module does not produce the report itself; it selects parameters and submits the report job
SPM017JQ. The two selectable layouts are "Details By School, Student #" and "Summary By
School". The exact contents, selection logic and page layout of the generated listing are:
Unable to determine from source code (SPM017JQ not staged).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Target | Called by | Purpose | Availability |
|--------|-----------|---------|--------------|
| MBRGET | SPM016CL | Generate scratch member name | Available (staged) |
| ADDMBR | SPM016CL | Add scratch member to work file | Available (staged) |
| SPM016 | SPM016CL | Run selection | Available (this module) |
| MENU16 | SPM016CL | Read the report job queue option (8228) | Available (staged, SST930 folder) |
| SPM017JQ | SPM016CL | Submit the report job | Not found (batch JQ) |
| MSGJOBQ | SPM016CL | Post job-queue submission notification | Available (staged) |
| ZAPMBR | SPM016CL | Remove scratch member on cancel | Available (staged) |
| SST632 | SPM016 | Multi-school selection helper | Available (staged) |
| SGM527 | SPM016 | School access-authority check | Available (staged) |
| SGM525 | SPM016 | Validate a value is a valid calendar date | Available (staged) |
| DAT505 | SPM016 | Convert date to system format | Available (staged) |
| DAT506 | SPM016 | Validate date within valid year range | Available (staged) |
| DAT507 | SPM016 | Convert date between formats | Available (staged) |
| DATE10 | SPM016 | Retrieve system date with century | Available (staged) |
| IDATE | SPM016 | Validate a date value | Available (staged) |
| DATCHG | SPM016 | Change date between formats (SYS to YMD) | Not found (stub) |
| DATGET | SPM016 | Retrieve the system date | Not found (stub) |

### 16.2 Display Files

| File | Record format | Used by |
|------|---------------|---------|
| SPM016FM | SCRN1 | SPM016 (selection screen) |

---

## 17. Error Handling

All user-facing errors are validation messages displayed on the selection screen (see section
10) and cause the screen to be redisplayed for correction; none terminate the job. Program
error handling beyond the validation messages is not evident in the staged source; the program
relies on standard RPG error/exception handling. The controller's cancel path removes the
scratch member to avoid leaving temporary data.

---

## 18. Security

- The controller performs no SGM580/GETUSR program-level authority gate; module entry access is
  enforced by the calling menu and IBM i object authority (a deviation from the common SGM580
  entry pattern).
- At start the program registers against the menu control file and resolves the signed-on user
  via the user menu preference file to an internal user number.
- Data access is controlled per-school by the school access-authority check (SGM527), applied
  when a specific school is selected in SPM016 and within SST632 for multi-selection. A user
  not authorised for a specific school is blocked ("You are not authorised to access this
  school."). A user with no user menu preference record has an internal user number of zero and
  would fail the per-school check.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S654 School Registration Listing] --> CLP[SPM016CL controller]
    CLP --> MG[MBRGET]
    CLP --> AM[ADDMBR]
    CLP --> S16[SPM016 selection]
    CLP --> M16[MENU16]
    CLP --> JQ[SPM017JQ batch report job]
    CLP --> MQ[MSGJOBQ]
    CLP --> ZM[ZAPMBR]
    S16 --> SST632[SST632 multi-select]
    S16 --> S527[SGM527 access check]
    S16 --> S525[SGM525]
    S16 --> D505[DAT505]
    S16 --> D506[DAT506]
    S16 --> D507[DAT507]
    S16 --> D10[DATE10]
    S16 --> IDATE[IDATE]
    S16 --> DCHG[DATCHG]
    S16 --> DGET[DATGET]
    SST632 --> S527
```

Hierarchy table:

| Level | Component | Calls |
|-------|-----------|-------|
| 0 | Menu S654 | SPM016CL |
| 1 | SPM016CL | MBRGET, ADDMBR, SPM016, MENU16, SPM017JQ, MSGJOBQ, ZAPMBR |
| 2 | SPM016 | SST632, SGM527, SGM525, DAT505, DAT506, DAT507, DATE10, IDATE, DATCHG, DATGET |
| 3 | SST632 | SGM527 (and its own menu/user lookups) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM016CL controller] --> S16[SPM016 selection]
    CLP --> WF[WRKDLC work file]
    CLP --> JQ[SPM017JQ report job]
    S16 --> SCR[SPM016FM screen]
    S16 --> AUTH[SGM527 access check]
    S16 --> MS[SST632 multi-select]
    S16 --> DTU[date utilities]
    S16 --> TBLSTR[TBLSTR school master]
    S16 --> MENUPRF[MENUPRF user profile]
    S16 --> MENUCTL[MENUCTL menu control]
    S16 --> WF
    MS --> TBLSTR
    MS --> TBLSTX[TBLSTX extended]
    MS --> SCHUAL[SCHUAL access authority]
    MS --> WF
    AUTH --> SCHUAL
    AUTH --> MKTSLP[MKTSLP sales/staff]
    AUTH --> TBLSTX
```

---

## 21. Logical Architecture

The module follows a classic three-tier OPM layout: a thin CL controller (session work-file
management, job-queue resolution, batch submission and notification), an interactive RPG
selection/validation layer bound to a single display file, and a set of small staged service
programs (selection helper, access check, date utilities, work-file member utilities, menu
option read, notification). The heavy processing (extraction and reporting) is deferred to a
batch job (SPM017JQ) that consumes the scratch work file and the selection parameters. This
separation keeps the interactive session short and moves the long-running work to a scheduled
job queue.

---

## 22. Diagram Index

| Figure | Title | Section |
|--------|-------|---------|
| fig1 | Process Flow | 5.2 |
| fig2 | Component Dependency | 20 |
| fig3 | Call Hierarchy | 19 |
| fig4 | ERD | 12.1 and 9A |

All figures are supplied as mermaid source with placeholder notes; images are to be rendered
separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

SPM016 is a single ~391-line selection program with one screen, two subprocedures (CHKSTR,
WRTDTA) and an INIT subprocedure. The validation block is long but linear; the CLP is a
~75-line linear controller. Complexity is moderate and driven mainly by the volume of date
validation.

### 23.2 Notable Patterns

- Two-stage selection + batch submission, with a per-session scratch work-file member
  (MBRGET/ADDMBR/OVRDBF at start, ZAPMBR/DLTOVR at end).
- Per-school data access via a dedicated access-authority service (SGM527) shared with the
  multi-select helper.
- Job-queue resolution from a menu option value (8228) rather than a hard-coded queue.
- Optional deferred execution via run-at date/time (scheduled SBMJOB).

### 23.3 Missing Documentation

- SPM017JQ (report job) is not staged; its selection and layout logic is undocumented here.
- TBLSTX and MKTSLP full file definitions are not staged; only the fields referenced by the
  access check are described.
- The menu option value 8228 (report job queue) is referenced by number only; its definition is
  in the menu option table (not staged).

### 23.4 Commented-out / removed code

Applying the fixed-format rule strictly (a line is a comment only when column 7 is '-' or '*'):

- SPM016.RPG lines 324-327 (the older direct CHAIN SCHUAL access test inside CHKSTR) have
  column 7 = '*' and are commented out; they were replaced by the active SGM527 call.
- SPM016.RPG lines 278-293 (a store-enumeration loop that would write all stores to the work
  file when the school is blank) have column 7 = '*' and are commented out; the current code
  writes only the single selected school (blank = all is handled downstream).
- The SGM527 authorization block at lines 318-331 has column 7 = blank (the `|`, `--` and
  `12012` marks in columns 1-5 are change markers, not comment markers). It is therefore ACTIVE
  code and is the live school access-authority check; it is documented as such, not as disabled.
- SPM016.RPG line 274 (`WTRNUM IFEQ 0 -> MOVE 'N' MTRNUM`) has column 7 = blank and is active.
- There are 108 comment lines (column 7 = '*') and 0 lines with '-' in column 7 in SPM016.RPG.
- SPM016CL.CLP line 44 (`GOTO INTERACT`) is a CL comment (CL `/* */` style, not the RPG
  column-7 rule) and is inactive.
- Command key Cmd 04 (Multi Course Unit) is defined on the screen but has no handling branch in
  SPM016; its purpose is: Unable to determine from source code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|------|------|--------------|
| TBLSTR | School master | Available (staged) |
| MENUPRF | User menu preference | Available (staged) |
| MENUCTL | Menu control | Available (staged) |
| SCHUAL | School access authority | Available (staged) |
| WRKDLC | Session scratch work file | Available (staged) |
| TBLSTX | School store extended | Referenced (SGM527/SST632); full definition not staged here -- Not found in this module |
| MKTSLP | Sales team / staff | Referenced (SGM527); full definition not staged here -- Not found in this module |

### A.2 Programs

| Program | Purpose | Availability |
|---------|---------|--------------|
| SPM016CL | Controller | Available (this module) |
| SPM016 | Selection | Available (this module) |
| SST632 | Multi-school selection helper | Available (staged subprogram) |
| SGM527 | School access-authority check | Available (staged subprogram) |
| SGM525 | Date-format validation | Available (staged subprogram) |
| DAT505 | Date to system format | Available (staged subprogram) |
| DAT506 | Year-range validation | Available (staged subprogram) |
| DAT507 | Date format conversion | Available (staged subprogram) |
| DATE10 | System date with century | Available (staged subprogram) |
| IDATE | Date validation | Available (staged subprogram) |
| MBRGET | Scratch member name | Available (staged subprogram) |
| ADDMBR | Add scratch member | Available (staged subprogram) |
| ZAPMBR | Remove scratch member | Available (staged subprogram) |
| MENU16 | Read menu option value | Available (staged, SST930 folder) |
| MSGJOBQ | Job-queue notification | Available (staged subprogram) |
| SPM017JQ | Batch report job | Not found (batch JQ) |
| DATCHG | Date format change | Not found (staged as stub) |
| DATGET | Retrieve system date | Not found (staged as stub) |

### A.3 Display Files

| File | Availability |
|------|--------------|
| SPM016FM | Available (this module) |

### A.4 Printer Files

None referenced by the staged selection program; the report job (not staged) is the expected
consumer of any printer file. No printer file is identifiable from staged source.

### A.5 Summary

- Staged and available: SPM016CL, SPM016, SPM016FM, SST632, SGM527, SGM525, DAT505, DAT506,
  DAT507, DATE10, IDATE, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, TBLSTR, MENUPRF, MENUCTL,
  SCHUAL, WRKDLC.
- Not found: SPM017JQ (report job), DATCHG (stub), DATGET (stub), TBLSTX (full definition),
  MKTSLP (full definition).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|------|-------|-------------|
| SPM016CL.CLP | 75 | 01_SOURCE_FILE\SPM016CL_School_Registration_Listing\SPM016CL.CLP |
| SPM016.RPG | 391 | 01_SOURCE_FILE\SPM016CL_School_Registration_Listing\SPM016.RPG |
| SPM016FM.DSPF | 104 | 01_SOURCE_FILE\SPM016CL_School_Registration_Listing\SPM016FM.DSPF |

Full text is in the staged source folder. Helper program and file-definition sources are in
`01_SOURCE_FILE\_SUBPROGRAMS\` and, for MENU16, the SST930 folder (see Appendix A for
availability).

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---------|------|------|
| 2.0 | December 2026 | Built to the Business View v2 standard for S654 School Registration Listing from staged source (SPM016CL/SPM016/SPM016FM + staged helper programs and file definitions). No live AS/400 access. |

---

## Appendix D: Program Call Matrix

### SPM016CL.CLP

| Target | Purpose | Where staged |
|--------|---------|--------------|
| MBRGET | Generate scratch work-file member name | _SUBPROGRAMS\MBRGET.rpg |
| ADDMBR | Add the scratch member to the work file | _SUBPROGRAMS\ADDMBR.clp |
| SPM016 | Run the interactive selection | this module |
| MENU16 | Read the report job queue option (8228) | SST930 folder |
| SPM017JQ | Submit the report job (immediate or scheduled) | Not found |
| MSGJOBQ | Post the job-queue submission notification | _SUBPROGRAMS\MSGJOBQ |
| ZAPMBR | Remove the scratch member on cancel | _SUBPROGRAMS\ZAPMBR.clp |

### SPM016.RPG

| Target | Purpose | Where staged |
|--------|---------|--------------|
| SST632 | Multi-school selection helper | _SUBPROGRAMS\SST632.rpg |
| SGM527 | School access-authority check (user + school) | _SUBPROGRAMS\SGM527.rpg |
| SGM525 | Validate a value is a valid calendar date | _SUBPROGRAMS\SGM525.rpg |
| DAT505 | Convert a date to system format | _SUBPROGRAMS\DAT505.rpg |
| DAT506 | Validate a date is within the valid year range | _SUBPROGRAMS\DAT506.rpg |
| DAT507 | Convert a date between formats | _SUBPROGRAMS\DAT507.rpg |
| DATE10 | Retrieve the system date with century | _SUBPROGRAMS\DATE10.rpg |
| IDATE | Validate a date value | _SUBPROGRAMS\IDATE.rpg |
| DATCHG | Change a date between formats (SYS to YMD) | _SUBPROGRAMS\DATCHG.rpg (stub) |
| DATGET | Retrieve the system date | _SUBPROGRAMS\DATGET.clp (stub) |
