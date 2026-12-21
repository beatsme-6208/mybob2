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
