# SPM830 -- Course UI To CI Adjustment Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files
| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.x and Section 9A |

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
SPM830 / SPM830CL implements the selection and request-handling for the Course UI To CI
Adjustment Listing (menu S659). The user selects a report month, one or both report variants
(details by school, base and course unit, or summary by school and item month), and a school
scope (a single authorised school, all authorised schools, or a multi-selection). The RPG
validates the inputs, records the school selection in a temporary work file, and returns control
to the CL controller, which submits the report as a background job to a system-configured job
queue (immediately, or at a user-supplied run-at date/time) and posts a status message.

The report data itself is produced by the batch job program SPM831JQ, which is not staged for this
module; the exact report layout and calculations are Unable to determine from source code.

### 1.1 Source Files Analyzed
| File | Role | Lines |
|---|---|---|
| SPM830CL.CLP | Controller: creates work-file member, calls SPM830, submits report job, cleanup | 74 |
| SPM830.RPG | Selection screen logic and validation | 391 |
| SPM830FM.DSPF | Selection display file (record format SCR1) | 103 |

### 1.2 Scope
In scope: the selection screen, all input validation, the school-scope selection (single / all /
multi), the work-file hand-off, and the controller's job submission and cleanup. Out of scope
(Unable to determine from source code): the internal behaviour of the report job program
SPM831JQ and the exact report contents.

## 2. Program Overview

### 2.1 SPM830CL.CLP (Controller)
The controller:
1. Calls MBRGET to obtain a temporary member name, ADDMBR to add a member to the WRKDLC work file,
   and OVRDBF to override WRKDLC to that member.
2. Calls SPM830 passing the report month, two report flags, the multi-select flag, run-at date,
   run-at time, and a cancel/accept code that SPM830 returns.
3. If the returned code is 'KA' (cancel), it jumps to cleanup.
4. Otherwise it reads system option 8228 via MENU16 to obtain the target job-queue name, converts
   the report month to a character value, and submits the report job SPM831JQ:
   - if a run-at date was supplied, the job is scheduled with SCDDATE/SCDTIME (job name UI_CI);
   - otherwise the job is submitted immediately (job name UICI).
5. Calls MSGJOBQ with the label 'UICI_Rpt' to post a status message about the submitted job.
6. In cleanup (END1/END), calls ZAPMBR to delete the temporary work-file member and DLTOVR *ALL to
   release overrides, then ends.

The controller performs NO dedicated sign-on authority program call.

### 2.2 SPM830.RPG (Selection screen)
Opens the display file SPM830FM, opens and looks up the menu control, the user's menu preference
(to obtain the internal user number), and the user-school access file (*SCHUAL). It initialises
the screen (INIT) and loops EXFMT on record format SCR1. It handles three commands (Return,
Multi School, Accept Selections), validates the school scope, report month, report selection and
run-at date/time, and on accept writes the school selection to the WRKDLC work file and returns an
'OK' code.

Subroutines: INIT (initialise and compute the system month), WRTDTA (write selection to work
file), CHKSTR (validate a named school exists and the user is authorised for it).

### 2.3 SPM830FM.DSPF (Display file)
Defines the selection screen SCR1: a title ("UI Adj To CI Listings"), a school field (with
write-protect and display attributes driven by indicators), a report month field, two report
option fields, and optional run-at date and time fields. Screen command text: Cmd 01 = Return,
Cmd 02 = Multi School, Cmd 07 = Accept Selections. The display file carries a generic DDS TEXT
("Event performance reporting selection screen") that does not describe this module (see
Technical Observations).

## 3. Functional Specification

### 3.1 Start-up (INIT)
- Look up the menu control record, then look up the user's menu preference record (by user ID) to
  obtain the internal user number; if no record exists, use zero.
- Initialise the school number to zero, the school name to the "(Blank = all authorised schools)"
  label, and the multi-select flag to 'N'.
- Retrieve the current system date, convert it to a year-month value, and store it as the system
  month used for the "not in the future" report-month check.

### 3.2 Selection screen (SCR1) loop
- Clear the error message and reset error indicators each cycle.
- Cmd 01 (Return): set the cancel code to 'KA' and exit.
- Cmd 02 (Multi School): call the multi-school selector (SST632). If one or more schools were
  selected, mark the multi-select flag 'Y', lock the school field (write-protect), and display
  "Multi-selected". Otherwise set the flag to 'N' and display the all-schools label.
- If not in multi-select mode, validate the named school (subsection 3.3).
- Validate the report month (subsection 3.4), the report selection (subsection 3.5), and the
  run-at date/time (subsection 3.6). Any failure sets an error message and redisplay the screen.
- Cmd 07 (Accept Selections): write the selection to the work file (subsection 3.7), set the
  accept code to 'OK', and exit.

### 3.3 School validation (CHKSTR)
- If the school field is blank (zero): display the all-authorised-schools label.
- Otherwise chain the school table (TBLSTR) by the entered school code. If the school is not
  found, set the "School selected does not exist" error and redisplay.
- If the school is found, display the school name and call the school-authority program (SGM527)
  with the internal user number and the school code. If the result is not 'Y' (not OK), set the
  "You are not authorised to access this school" error and redisplay. An earlier direct chain of
  the user-school access file (*SCHUAL) in this routine is disabled; SGM527 performs the check.

### 3.4 Report-month validation
- Report month must not be blank (zero).
- Convert the report month to a first-of-month date and check it is a valid calendar month (via
  the month-validity program) and within the permitted year range (via the year-range program).
- The report month must not be greater than the current system month.

### 3.5 Report-selection validation
- At least one of the two report option fields must be marked 'X'; otherwise an error is set.

### 3.6 Run-at date/time validation
- If both the run-at date and run-at time are blank (zero), skip to the accept path.
- If a run-at date is present:
  - check the date structure (structure program) and validity (validity program);
  - check the year range (year-range program);
  - convert the date to century + YMD and reject it if it is before the current date (earlier
    century, or same century with an earlier YMD date).
- If a run-at time is present:
  - it must be non-zero (a date was supplied);
  - it must be within 00:00:00 to 23:59:59 with valid minute and second components;
  - if the run-at date is today, the run-at time must be later than the current system time.

### 3.7 Writing the selection (WRTDTA)
- If not in multi-select mode and a specific school is entered: set the flag 'Y' and write that
  school to the WRKDLC work file.
- If not in multi-select mode and the school is blank: set the flag 'N' (all authorised schools).
- (In multi-select mode the schools were already written to the work file by SST632.)

## 4. Logical Application Structure
- Controller layer: SPM830CL (CL) -- session setup (work-file member), job submission, cleanup.
- Presentation/selection layer: SPM830 (RPG) + SPM830FM (display file) -- input capture and
  validation.
- Shared services: MBRGET/ADDMBR/ZAPMBR (work-file member management), MENU16 (option value),
  MSGJOBQ (status message), SST632 (multi-school selector), SGM527 (school authority), SGM525 /
  DAT505 / DAT506 / IDATE / DATCHG / DATGET / DATE10 (date checks and conversions), DAT507
  (date format conversion).
- Report layer: SPM831JQ (batch job) -- not staged; generates the listing.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
The user opens the selection screen. The screen loads the user's internal number and the system
month, then waits for input. The user can cancel (Return), open the multi-school selector
(Multi School), or, after entering a valid report month, report option(s) and an optional school
and run-at schedule, press Accept Selections. Every input cycle re-validates the school scope,
report month, report selection and run-at schedule; on success the selection is written to the
work file and 'OK' is returned to the controller. The controller reads the job-queue option,
submits the report job (immediately or scheduled), posts a status message, then removes the
work-file member and releases overrides.

### 5.2 Process Flow Diagram
> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User opens S659 selection screen] --> B[Load user menu preference, get internal user number]
    B --> C[Show selection screen SCR1]
    C --> D{User key}
    D -->|Cmd 01 Return| E[Set cancel code, clean up, end]
    D -->|Cmd 02 Multi School| F[Run multi-school selector]
    F --> G{Schools selected}
    G -->|Yes| H[Mark multi-selected, lock school field]
    G -->|No| I[Set all-authorised-schools flag]
    H --> J[Validate inputs]
    I --> J
    D -->|Edit then Accept| J
    J --> K{Valid}
    K -->|No| C
    K -->|Yes| L[Write selected school(s) to work file]
    L --> M[Return OK to controller]
    M --> N{Cancel}
    N -->|Yes| E
    N -->|No| O[Fetch job queue from system option]
    O --> P{Run at date given}
    P -->|Yes| Q[Schedule report job at date and time]
    P -->|No| R[Submit report job immediately]
    Q --> S[Post job status message]
    R --> S
    S --> T[Remove work file, release overrides, end]
```

## 6. Decision Logic
- Multi-select mode vs single/all: determined by the multi-school selector result. Multi-select
  writes the school field to write-protect and shows "Multi-selected".
- Named school exists? (TBLSTR chain) -- no: "does not exist".
- User authorised for named school? (SGM527) -- no: "not authorised".
- Report month: blank? invalid month? after system month? -- each rejected.
- Report selection: none selected? -- rejected.
- Run-at date/time: both blank -> skip; otherwise date valid + not before today; time valid +
  (today -> after current time).
- Accept (Cmd 07) only reached when all validations pass; then write work file and return 'OK'.

## 7. State Transitions
The selection screen has a simple repeat-until-accept or cancel state model:
- IDLE (screen shown) -- Return --> CANCELLED.
- IDLE -- edit + Accept (all valid) --> SUBMITTED (work file written, 'OK' returned).
- IDLE -- edit + Accept (invalid) --> IDLE (error shown).
- IDLE -- Multi School --> IDLE (school scope updated).
The controller transitions: AWAITING_SELECTION --> CANCEL (cleanup) or JOB_SUBMITTED (cleanup).

## 8. Business Rules
# Course UI To CI Adjustment Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document
This wiki describes, in business terms, the selection and validation rules that govern the
Course UI To CI Adjustment Listing module. The module lets an authorised user pick which
school(s), which report month and which report variant to produce, and then schedules the
report to run. The actual report rows produced by the batch job are generated by a separate
reporting program that is not part of the staged source for this module; where that behaviour
cannot be traced from source, this wiki states it explicitly rather than guessing.

Primary program: SPM830 (selection screen RPG). Controller: SPM830CL (CL). Menu: S659 --
Course UI To CI Adjustment Listing.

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

## 1. System Overview
This module is a report-request (list generation) facility. A user on the selection screen
specifies the reporting scope (school(s) and report month) and which of two report variants to
produce: a detail listing by school, base and course unit, or a summary by school and item
month. The screen validates the inputs, records the school selection into a temporary work
file, and returns control to the controller. The controller then submits the report as a
background job to a system-configured job queue.

The module has two logical parts:
- Selection and validation (this module's RPG and its controller).
- Report generation (a batch job program, SPM831JQ) -- not staged for this module; its exact
  output layout and calculations are Unable to determine from source code.

## 2. How to Access This Module
- Menu: S659 -- Course UI To CI Adjustment Listing.
- The menu launches the controller program SPM830CL, which in turn opens the selection
  screen (SPM830).
- Access to the menu itself is controlled by the calling menu and by IBM i object authority.
  There is no dedicated sign-on authority program (such as SGM580 or GETUSR) in the controller
  program. School-level access is checked in the RPG (see Section 9).

## 3. User Stories
See the `SPM830-User-Stories.md` document for full stories with acceptance criteria.
- US-001: Select a report month for the adjustment listing
- US-002: Choose which report variant to produce
- US-003: Restrict the report to a single authorised school
- US-004: Run the report for all authorised schools
- US-005: Multi-select more than one school
- US-006: Schedule the report to run at a future date and time
- US-007: Cancel the request cleanly

## 4. Business Rules

### BR-001: A report month is mandatory
The report month must be entered. If it is left blank (zero), the screen rejects the input and
prompts for a value.
Source: SPM830.RPG lines 84-88 (WREPYM IFEQ *ZERO -> error 09).

### BR-002: Report month must be a valid YYYYMM value
The report month must be a valid year-month in YYYYMM form. The screen converts the value to a
first-of-month date and checks that it is a valid calendar month and falls within the permitted
year range. An invalid value is rejected.
Source: SPM830.RPG lines 89-121 (DAT507 conversion; SGM525 validity check -> error 10; DAT506
year-range check).

### BR-003: Report month cannot be in the future
The report month must be less than or equal to the current system month. A month after the
current month is rejected.
Source: SPM830.RPG lines 122-127 (WREPYM IFGT WSYSYM -> error 11); WSYSYM derived in INIT
(lines 370-371).

### BR-004: At least one report must be selected
The user must tick at least one of the two report options (details by school, base and course
unit, or summary by school and item month). If neither is marked, the screen rejects the input.
Source: SPM830.RPG lines 129-134 (WREP1/WREP2 both not 'X' -> error 03).

### BR-005: A blank school means all authorised schools
If no school is entered (blank / zero), the report is requested for all schools the user is
authorised for. The screen labels this case "(Blank = all authorised schools)" and passes an
all-schools flag to the report job.
Source: SPM830.RPG WRTDTA (lines 273-275: WTRNUM IFEQ 0 -> MTRNUM 'N'); DSPF DSC 02.

### BR-006: A named school must exist
If a specific school number is entered, the screen verifies that the school exists in the
school table (TBLSTR). If it does not, the screen rejects the input with a "school does not
exist" message.
Source: SPM830.RPG CHKSTR (lines 304-316: CHAIN TBLSTR, not-found -> error 01).

### BR-007: The user must be authorised for the named school
If a specific school number is entered, the screen checks that the current user is authorised
to access that school. If not, the screen rejects the input with an "not authorised to access
this school" message. This check is performed by the shared school-authority program (SGM527),
which uses the user's internal user number and the school code. A direct chain of the
user-school access file (*SCHUAL) that appears earlier in the same routine is disabled
(superseded by the SGM527 call).
Source: SPM830.RPG CHKSTR (lines 318-331: CALL SGM527, result not 'Y' -> error 02).

### BR-008: Multi-select writes the chosen schools to the work file
When the user uses the multi-school option and selects one or more schools, the screen records
those schools in the temporary work file and passes a multi-select flag to the report job. The
school field is displayed as read-only ("Multi-selected") in this case.
Source: SPM830.RPG lines 63-77 (Cmd 02 CALL SST632; MTRNUM 'Y' -> SETON 22 write-protect);
WRTDTA (lines 263-271).

### BR-009: The internal user number is taken from the user's menu preference
At start-up the screen looks up the current user's menu preference record to obtain the user's
internal user number. If no preference record exists, the internal user number is treated as
zero. This number is used by the school-authority check.
Source: SPM830.RPG lines 44-46 (CHAIN MENUPRF; N97 -> INUSR# = MENUSR, else INUSR# = 0).

### BR-010: Run at Date and Run at Time are optional but jointly validated
The Run at Date and Run at Time fields are optional. If both are left blank, the job is run
immediately and the validation of these fields is skipped. If only one of them is supplied,
the input is rejected.
Source: SPM830.RPG lines 139-144 (both zero -> SKIP).

### BR-011: Run at Date must be a valid date not before the current date
When a Run at Date is supplied, it must be a valid calendar date (structure and year-range
checked) and it must not be earlier than the current date. A date before the current date is
rejected.
Source: SPM830.RPG lines 148-204 (DAT505 structure, IDATE validity -> error 05; DAT506
year-range; century/date comparison -> error 06).

### BR-012: Run at Time must be a valid time and, for today, a future time
When a Run at Time is supplied (a Run at Date is required), the time must be non-zero, within
the valid range (00:00:00 to 23:59:59), with valid minute and second components. If the Run at
Date is today, the Run at Time must be later than the current system time; otherwise it is
rejected.
Source: SPM830.RPG lines 206-243 (zero -> error 07; out-of-range/minute/second -> error 08;
same-date-time check vs system time -> error 08).

### BR-013: The report is submitted as a background job
After the selections are accepted, the controller submits the report as a background job to a
job queue whose name is taken from a system option. If a Run at Date/Time was supplied the job
is scheduled; otherwise it is submitted for immediate execution. A status message is posted to
the submitting job.
Source: SPM830CL.CLP lines 48-70 (MENU16 option 8228 -> job queue; SBMJOB SPM831JQ;
MSGJOBQ 'UICI_Rpt').

### BR-014: Cancellation cleans up the temporary work file
If the user cancels (Return), the controller deletes the temporary work-file member that was
created for the session and releases the file overrides before ending.
Source: SPM830CL.CLP lines 40-42 (CANCOD 'KA' -> END1); lines 72-73 (ZAPMBR, DLTOVR *ALL).

## 5. Process Flow
> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User opens S659 selection screen] --> B[Load user menu preference, get internal user number]
    B --> C[Show selection screen SCR1]
    C --> D{User key}
    D -->|Cmd 01 Return| E[Set cancel code, clean up, end]
    D -->|Cmd 02 Multi School| F[Run multi-school selector]
    F --> G{Schools selected}
    G -->|Yes| H[Mark multi-selected, lock school field]
    G -->|No| I[Set all-authorised-schools flag]
    H --> J[Validate inputs]
    I --> J
    D -->|Edit then Accept| J
    J --> K{Valid}
    K -->|No| C
    K -->|Yes| L[Write selected school(s) to work file]
    L --> M[Return OK to controller]
    M --> N{Cancel}
    N -->|Yes| E
    N -->|No| O[Fetch job queue from system option]
    O --> P{Run at date given}
    P -->|Yes| Q[Schedule report job at date and time]
    P -->|No| R[Submit report job immediately]
    Q --> S[Post job status message]
    R --> S
    S --> T[Remove work file, release overrides, end]
```

## 6. Validation Rules
- Report month not blank (BR-001).
- Report month is a valid YYYYMM calendar month within the permitted year range (BR-002).
- Report month is not after the current system month (BR-003).
- At least one report option selected (BR-004).
- Named school exists (BR-006) and user is authorised for it (BR-007).
- Run at Date / Run at Time both blank or both present (BR-010).
- Run at Date valid and not before current date (BR-011).
- Run at Time valid; for today, must be after the current time (BR-012).

All failing validations set a screen error message and redisplay the selection screen for
correction; no partial job is submitted on a failed validation.

## 7. Data Entities
- School / Store (physical: TBLSTR) -- master of school/store codes and names.
- User School Access (physical: *SCHUAL) -- which internal user number may access which school;
  opened directly by SPM830 and used by the authority check.
- Menu Preference (physical: MENUPRF) -- per-user menu preferences; holds the internal user number.
- Menu Control (physical: MENUCTL) -- menu control / context lookup.
- Sales Team / Staff (physical: MKTSLP) -- sales team / staff records used for chain-authority
  access checks (used by SGM527).
- Report Selection Work File (physical: WRKDLC) -- temporary multi-member work file holding the
  school selection for the report job.

## 8. External Interfaces

### Programs Called by This Module
| Program | Purpose | Staging / Availability |
|---|---|---|
| SPM831JQ | Report/batch job that generates the UI-to-CI adjustment listing | Not found |
| SST632 | Multi-school selection screen (writes choices to WRKDLC) | Available |
| SGM527 | School access-authority check (user + school) | Available |
| SGM525 | Valid calendar month check | Available |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT506 | Date year-range check | Available |
| DAT505 | Date structure check | Available |
| IDATE | Date validity check | Available |
| DATGET | Get current system date | Not found (staged as 3-line stub) |
| DATCHG | Date format conversion (SYS to YMD) | Not found (staged as 3-line stub) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| MENU16 | Retrieve system option value (job queue) | Available |
| MBRGET | Get a temporary member name | Available |
| ADDMBR | Add a member to the WRKDLC work file | Available |
| ZAPMBR | Delete the temporary work-file member | Available |
| MSGJOBQ | Post a message about the submitted job | Available (CTLSRC) |

### Database Files Used
| File | Purpose | Staging / Availability |
|---|---|---|
| SPM830FM | Selection display file (SCR1) | Available (staged in module) |
| TBLSTR | School/store master | Available |
| *SCHUAL | User-school access authority | Available (file definition SCHUAL.pf staged) |
| MENUPRF | Menu preference (internal user number) | Available (CTLSRC) |
| MENUCTL | Menu control context | Available (CTLSRC) |
| MKTSLP | Sales team / staff (used by SGM527) | Not found (file definition not staged) |
| TBLSTX | Store lookup used by SGM527 for chain authority | Not found (file definition not staged) |
| WRKDLC | Temporary selection work file | Available (IBM i system work file) |

## 9. Security and Authorization
- The controller program (SPM830CL) performs NO dedicated sign-on authority call (no SGM580,
  GETUSR, or SGM527 at the controller level).
- The module is reached through the calling menu, so entry is governed by menu access and IBM i
  object authority.
- In the RPG, the internal user number is retrieved from the user's menu preference record
  (BR-009).
- For a named single school, the RPG calls SGM527 to confirm the user is authorised to access
  that school before the request is accepted (BR-007). The multi-school selector (SST632)
  performs its own school-authority check against the user's authorised schools.
- Because there is no controller-level authority program, this is a deviation from the
  SGM580/GETUSR pattern used by many other modules; it is documented as an observed design
  choice, not a defect.

## 10. Error Messages
| # | Message (as on screen) | Trigger |
|---|---|---|
| 01 | School selected does not exist. | Named school not found in school table |
| 02 | You are not authorised to access this school. | SGM527 returns not-OK for named school |
| 03 | At least one report must be selected. | Neither report option ticked |
| 04 | Please use 'X' only | (reserved; not set in current path) |
| 05 | Invalid Run at Date entered. | Run at Date fails structure / validity check |
| 06 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date given but time blank |
| 08 | Invalid Run at Time entered. | Time out of range / invalid / not in the future for today |
| 09 | Report month must not be blank ! | Report month left blank |
| 10 | Report month must be in YYYYMM format. | Report month not a valid calendar month |
| 11 | Report month must be <= system month. | Report month after current month |

## 11. Known Gaps and Business Risks
- The report job program SPM831JQ is not staged. The exact columns, grouping, calculations and
  print layout of the UI-to-CI adjustment listing are Unable to determine from source code.
- DATGET and DATCHG are staged only as 3-line placeholder stubs, so their internal behaviour is
  Unable to determine from source code; their intended effect (system-date retrieval and date
  conversion) is inferred from the call context and the surrounding code.
- The MKTSLP and TBLSTX physical file definitions are not staged; their exact fields are
  Unable to determine from source code beyond what SGM527 references.
- The screen error label 04 ("Please use 'X' only") is defined in the display file text but is
  not set on any traceable branch of the current code path.
- The disabled block in WRTDTA (lines 277-292) shows an earlier all-schools loop that
  enumerated the user's authorised schools and wrote each to the work file; it has been replaced
  by a single all-schools flag (BR-005). See the Functional Specification for the disabled code.
- The direct chain of the user-school access file (*SCHUAL) that appears in CHKSTR (line 324) is
  disabled; the current authority check is the SGM527 call. See the Functional Specification.

## 12. Considerations for Modernisation
- The selection screen and the report job are loosely coupled through a temporary multi-member
  work file (WRKDLC) and a small set of parameters. This could be replaced by an explicit
  request object or a database selection record, removing the work-file override/cleanup
  choreography (MBRGET/ADDMBR/OVRDBF/ZAPMBR).
- The school-authority logic (SGM527, plus TBLSTR/*SCHUAL/MKTSLP lookups) could be centralised
  into a single, reusable authorisation service.
- The run-at-date/time scheduling could move to a standard job-queue scheduling facility rather
  than manual SBMJOB with SCDDATE/SCDTIME.
- The controller-level lack of an explicit authority call could be standardised for consistent
  audit of who launched a report request.

## 9. User Stories
# Course UI To CI Adjustment Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document
This document lists the business user stories for the Course UI To CI Adjustment Listing module.
The module is a report-request facility: the user selects the reporting scope and report variant,
and the system validates the request and schedules the report to run as a background job.

## Metadata
| Item | Value |
|---|---|
| Module | S659 -- Course UI To CI Adjustment Listing |
| Primary Program | SPM830 (selection screen RPG) |
| Controller | SPM830CL (CL) |
| Menu | S659 -- Course UI To CI Adjustment Listing |
| Access Level | Enforced by the calling menu + IBM i object authority; school-level access checked in-RPG via SGM527 |
| Source Files | SPM830CL.CLP, SPM830.RPG, SPM830FM.DSPF |

## Story Map Overview
| Epic | Stories |
|---|---|
| Epic 1: Define the reporting scope | US-001, US-002 |
| Epic 2: Choose the school scope | US-003, US-004, US-005 |
| Epic 3: Schedule and control the run | US-006, US-007 |

## How to Access This Module
Select menu S659 -- Course UI To CI Adjustment Listing. The selection screen (SCR1) opens with
the title "UI Adj To CI Listings". The user enters the report month, selects the report option(s),
optionally a school (or uses the multi-school selector), and optionally a run-at date/time, then
presses Accept Selections.

## Epic 1: Define the reporting scope

### US-001 | Select a report month for the adjustment listing
As a school administration user,
I want to specify the report month (in YYYYMM form) for the UI-to-CI adjustment listing,
So that I can review the course unearned-income to course-income adjustments for a specific month.

Acceptance Criteria:
- The report month field is mandatory; a blank value is rejected with a "Report month must not
  be blank" message.
- A value that is not a valid YYYYMM calendar month is rejected with a "must be in YYYYMM
  format" message.
- A month later than the current system month is rejected with a "must be <= system month"
  message.

### US-002 | Choose which report variant to produce
As a school administration user,
I want to select either the detail report (by school, base and course unit) or the summary report
(by school and item month),
So that I can get the level of detail I need.

Acceptance Criteria:
- Two report options are presented: "1. Details by School, Base, Course - Unit" and
  "2. Summary By School, Item Month".
- At least one option must be selected; if neither is selected the input is rejected with an
  "At least one report must be selected" message.
- Both options may be selected together.

## Epic 2: Choose the school scope

### US-003 | Restrict the report to a single authorised school
As a school administration user,
I want to enter a specific school number,
So that the report covers only that school.

Acceptance Criteria:
- If a school number that does not exist is entered, the input is rejected with a "School
  selected does not exist" message.
- If a valid school number is entered but the user is not authorised to access it, the input is
  rejected with a "You are not authorised to access this school" message.
- The accepted school is recorded for the report job.

### US-004 | Run the report for all authorised schools
As a school administration user,
I want to leave the school field blank,
So that the report covers all schools I am authorised for.

Acceptance Criteria:
- A blank school field displays "(Blank = all authorised schools)".
- An all-schools flag is passed to the report job in this case.

### US-005 | Multi-select more than one school
As a school administration user,
I want to use the multi-school selector to pick more than one school,
So that one report can cover several schools.

Acceptance Criteria:
- The "Multi School" command (Cmd 02) opens the multi-school selector.
- When one or more schools are selected, the school field shows "Multi-selected" and is locked
  (not editable).
- The chosen schools are written to the temporary selection work file for the report job.
- The multi-school selector only presents schools the user is authorised for.

## Epic 3: Schedule and control the run

### US-006 | Schedule the report to run at a future date and time
As a school administration user,
I want to optionally enter a run-at date and time,
So that the report can be produced at a convenient (e.g. off-peak) time.

Acceptance Criteria:
- If both run-at date and time are left blank, the job is run immediately.
- A supplied run-at date must be a valid date not before the current date, else it is rejected.
- A supplied run-at time must be valid (00:00:00 to 23:59:59); if the date is today, the time
  must be later than the current system time.
- A run-at date without a time is rejected.
- The controller submits the report job with the schedule (or immediately) to the system
  job queue and posts a status message.

### US-007 | Cancel the request cleanly
As a school administration user,
I want to cancel my request,
So that no report job is created.

Acceptance Criteria:
- Pressing Return (Cmd 01) cancels the request.
- On cancel, the temporary selection work-file member is removed and file overrides are
  released; no report job is submitted.

## Known Gaps and Business Risks
- The report job program (SPM831JQ) is not staged; the exact output of the adjustment listing is
  Unable to determine from source code.
- DATGET and DATCHG are staged only as placeholder stubs, so their internal behaviour is Unable
  to determine from source code (their intended effect is inferred from call context).
- The MKTSLP and TBLSTX file definitions are not staged; their exact fields are Unable to
  determine from source code.

## Considerations for Modernisation
- Replace the temporary work-file selection mechanism with an explicit selection object or
  database record.
- Centralise school-authority checks into one reusable service.
- Standardise controller-level authority checking for consistent audit of report requests.

## 9A. Embedded ERD (Business View)
# Course UI To CI Adjustment Listing
## Entity Relationship Diagram (Business View)
> **Module:** Course UI To CI Adjustment Listing (SPM830CL / SPM830)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, *SCHUAL, MENUPRF, MENUCTL, MKTSLP, TBLSTX, WRKDLC, SPM830FM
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

## 1. Entity Overview
| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School | TBLSTR | School code | Master of school/store codes and names; a named school is validated to exist |
| User School Access | *SCHUAL | User number + school code | Authorisation of which user may access which school; opened directly by SPM830 |
| Menu Preference | MENUPRF | User ID | Supplies the internal user number used for the authority check |
| Menu Control | MENUCTL | (menu context) | Menu control context looked up at start-up |
| Sales Team / Staff | MKTSLP | User number | Sales team / staff records used for chain-authority access checks (via SGM527) |
| Store Lookup | TBLSTX | (lookup) | Store lookup used by SGM527 for chain-authority checks |
| Report Selection | WRKDLC | (work-file member) | Temporary work file holding the school selection for the report job |

## 2. ERD Diagrams

### Figure 4 -- ERD (Business View)
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ USER_SCHOOL_ACCESS : "authorises"
    USER ||--o{ USER_SCHOOL_ACCESS : "granted access to"
    USER ||--o| MENU_PREFERENCE : "has"
    USER ||--o{ SALES_TEAM_STAFF : "is on"
    SCHOOL ||--o{ REPORT_SELECTION : "selected in"

    SCHOOL {
        string SchoolCode PK
        string SchoolName
    }
    USER {
        string UserId PK
        int InternalUserNumber
    }
    USER_SCHOOL_ACCESS {
        int UserNumber FK
        string SchoolCode FK
    }
    MENU_PREFERENCE {
        string UserId FK
        int InternalUserNumber
    }
    SALES_TEAM_STAFF {
        int UserNumber FK
        string StaffType
        string Territory
    }
    REPORT_SELECTION {
        string SchoolCode
        string StoreKey
    }
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)
Master of school/store codes and names. A named school entered on the selection screen is
chained against this table to confirm it exists.
| Field | Type | Business meaning |
|---|---|---|
| School code (STRNUM) | numeric | Identifier of the school/store |
| School name (STRNAM) | character | Display name of the school/store |

### 3.2 User School Access (*SCHUAL)
Records which internal user number is authorised to access which school, with an access level and
a default flag. This file is opened directly by SPM830 and is also used by the school-authority
program (SGM527) and the multi-school selector (SST632).
| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | numeric | Internal user number |
| School code (STRNUM) | numeric | School the user may access |
| Access level (SCHALN) | character | User access level for the school |
| Default flag (SCHDFS) | character | Default-flag indicator |

### 3.3 Menu Preference (MENUPRF)
Per-user menu preference record, keyed by user ID. Used to obtain the user's internal user
number at start-up.
| Field | Type | Business meaning |
|---|---|---|
| User ID (USERID) | character | IBM i user ID |
| Internal user number (MENUSR) | numeric | Internal user number used for authority checks |

### 3.4 Menu Control (MENUCTL)
Menu control / context file, opened and looked up at start-up to establish the current menu
context.
| Field | Type | Business meaning |
|---|---|---|
| (menu context fields) | n/a | Establishes the current menu/user context |

### 3.5 Sales Team / Staff (MKTSLP)
Sales team / staff file used by the school-authority program (SGM527) for chain-authority access
checks (e.g. a sales team member accessing schools in their territory).
| Field | Type | Business meaning |
|---|---|---|
| User number | numeric | Internal user number of the staff member |
| Staff type (MKSTYP) | character | Type of staff/authority (e.g. chain type) |
| Territory (MKTTEM) | character | Territory/region the staff member is assigned to |

### 3.6 Store Lookup (TBLSTX)
Store lookup file used by SGM527 for chain-authority access checks. The file definition is not
staged; the exact fields are Unable to determine from source code.
| Field | Type | Business meaning |
|---|---|---|
| (store lookup fields) | n/a | Store-level lookup used by the authority check |

### 3.7 Report Selection (WRKDLC)
Temporary multi-member work file. The selected school(s) are written here and passed to the
report job. The member is created per session and removed at the end.
| Field | Type | Business meaning |
|---|---|---|
| Store key (WSTORE) | numeric | Key of the selection record |
| School code (STRNUM) | numeric | School selected for the report |

## 4. Relationship Descriptions
- A School is authorised for one or more users through User School Access records.
- A User is granted access to zero or more Schools (one User School Access row each).
- A User has an optional Menu Preference record that supplies the internal user number.
- A User may appear on zero or more Sales Team / Staff records, which the authority check uses
  for chain-authority access.
- A School may appear zero or more times in the Report Selection work file (one row per selected
  school for a multi-select request).

## 5. Key Design Notes
- The module does not read the UI-to-CI transaction tables directly in the staged source; the
  selection screen only captures and validates the request scope. The report job program
  (SPM831JQ, not staged) performs the actual data extraction.
- Authorisation is data-driven: the user's internal number (from Menu Preference) plus the school
  code are checked by SGM527, which consults User School Access and, for chain authority, the
  Sales Team / Staff and Store Lookup files. SPM830 itself opens the User School Access file
  (*SCHUAL) directly, although the current code path delegates the check to SGM527.
- The school selection is carried to the report job via the temporary WRKDLC work file rather than
  through program parameters alone; a flag distinguishes single-school, multi-school and
  all-authorised-schools requests.

## 6. Known Gaps and Migration Notes
- The exact fields of MKTSLP and TBLSTX are Unable to determine from source code (file
  definitions not staged); the fields shown are inferred from how SGM527 references them.
- The report transaction entities (unearned-income and course-income records) are not
  represented because the report job program is not staged.
- Migration: the temporary work file could be replaced by a database selection record; the
  authority lookups (User School Access / Sales Team Staff) could be unified into one service.

## Diagram File Index
| Figure | File | Location in this doc |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 |

## Version History
| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S659 |

## 10. Validation Rules
Consolidated list (see Business Rules in Section 8):
- Report month not blank (BR-001).
- Report month is a valid YYYYMM calendar month within the permitted year range (BR-002).
- Report month is not after the current system month (BR-003).
- At least one report option selected (BR-004).
- Named school exists (BR-006); user is authorised for it (BR-007).
- Run at Date / Run at Time both blank or both present (BR-010).
- Run at Date valid and not before the current date (BR-011).
- Run at Time valid; for today, later than the current time (BR-012).
All failures set a screen error message and redisplay the selection screen; no job is submitted.

## 11. Business Objects
- Report Request (transient): report month, report variant flags, school scope (single / all /
  multi), run-at date, run-at time, accept/cancel code.
- School Scope Selection (transient, written to WRKDLC): store key + school code per selected
  school.
- Report Job (submitted): job name (UI_CI or UICI), target job queue, optional schedule
  date/time.

## 12. Database Analysis

### 12.1 TBLSTR (School master)
Read-only in this module. Chained by the entered school code to confirm the named school exists
and to obtain its display name.

### 12.2 *SCHUAL (User School Access)
Opened directly by SPM830 (F-spec) and referenced by the authority program (SGM527) and the
multi-school selector (SST632). The current code path delegates the check to SGM527; an earlier
direct chain in CHKSTR is disabled.

### 12.3 MENUPRF (Menu Preference)
Chained by user ID to obtain the internal user number.

### 12.4 MENUCTL (Menu Control)
Opened and looked up at start-up for menu context.

### 12.5 MKTSLP (Sales Team / Staff)
Referenced by SGM527 for chain-authority access checks; not read directly by SPM830.

### 12.6 TBLSTX (Store Lookup)
Referenced by SGM527 for chain-authority access checks; not read directly by SPM830. File
definition not staged.

### 12.7 WRKDLC (Report Selection work file)
A temporary multi-member work file. The controller creates a member per session (ADDMBR), the
screen (and SST632) write the selected school(s), and the member is removed at the end (ZAPMBR).

### 12.x ERD Diagram
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ USER_SCHOOL_ACCESS : "authorises"
    USER ||--o{ USER_SCHOOL_ACCESS : "granted access to"
    USER ||--o| MENU_PREFERENCE : "has"
    USER ||--o{ SALES_TEAM_STAFF : "is on"
    SCHOOL ||--o{ REPORT_SELECTION : "selected in"

    SCHOOL {
        string SchoolCode PK
        string SchoolName
    }
    USER {
        string UserId PK
        int InternalUserNumber
    }
    USER_SCHOOL_ACCESS {
        int UserNumber FK
        string SchoolCode FK
    }
    MENU_PREFERENCE {
        string UserId FK
        int InternalUserNumber
    }
    SALES_TEAM_STAFF {
        int UserNumber FK
        string StaffType
        string Territory
    }
    REPORT_SELECTION {
        string SchoolCode
        string StoreKey
    }
```

## 13. Data Flow
- Input: user enters report month, report option(s), school (or multi-select), run-at date/time
  on the SCR1 screen.
- Control: SPM830 validates and returns the report month, report flags, multi-select flag,
  run-at date/time, and the accept/cancel code to SPM830CL.
- Work file: the selected school(s) are written to the WRKDLC work-file member created by the
  controller.
- Output: SPM830CL submits SPM831JQ (report job) to the configured job queue (immediately or
  scheduled) and posts a status message via MSGJOBQ.

## 14. User Interface Analysis
Record format SCR1 (display file SPM830FM):
- Title: "UI Adj To CI Listings"; a control area shows "SPM830".
- Date/Time: current date/time display (system date and time).
- School: school number entry field with a display label. The label is "(Blank = all authorised
  schools)" for blank, "Multi-selected" (locked) for multi-select, or the resolved school name
  for a valid single school.
- Report Month (YYYYMM): mandatory numeric entry.
- Report(s) Include: two option fields -- "1. Details by School, Base, Course - Unit" and
  "2. Summary By School, Item Month".
- Run at Date (DD/MM/YYYY): optional numeric entry.
- Run at Time (HH:MM:SS): optional numeric entry.
- Command text: Cmd 01 = Return, Cmd 02 = Multi School, Cmd 07 = Accept Selections.
- Error line: displays the validation error message on a failed cycle.

## 15. Reports
The report produced by this module is the Course UI-to-CI Adjustment Listing, generated by the
background job program SPM831JQ (two variants: details by school, base and course unit, and
summary by school and item month). SPM831JQ is not staged for this module; the exact report
layout, columns and calculations are Unable to determine from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs
| Called program | Called by | Purpose | Staging |
|---|---|---|---|
| MBRGET | SPM830CL | Get temporary member name | Available |
| ADDMBR | SPM830CL | Add member to WRKDLC | Available |
| SPM830 | SPM830CL | Selection screen | Available (this module) |
| MENU16 | SPM830CL | Retrieve job-queue option (8228) | Available |
| SPM831JQ | SPM830CL (SBMJOB) | Report job | Not found |
| MSGJOBQ | SPM830CL | Post job status message | Available (CTLSRC) |
| ZAPMBR | SPM830CL | Delete temp work-file member | Available |
| SST632 | SPM830 (Cmd 02) | Multi-school selector | Available |
| SGM527 | SPM830 (CHKSTR) | School access-authority check | Available |
| SGM525 | SPM830 | Valid calendar month check | Available |
| DAT507 | SPM830 | Date format conversion | Available (CTLSRC) |
| DAT506 | SPM830 | Date year-range check | Available |
| DAT505 | SPM830 | Date structure check | Available |
| IDATE | SPM830 | Date validity check | Available |
| DATCHG | SPM830 | Date format conversion (SYS to YMD) | Not found (stub) |
| DATGET | SPM830 | Get current system date | Not found (stub) |
| DATE10 | SPM830 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files
| File | Record format | Used by |
|---|---|---|
| SPM830FM | SCR1 | SPM830 (selection screen) |

## 17. Error Handling
- All input validation failures set a screen error message (ERROR field, up to 60 chars) and
  redisplay the selection screen for correction; the request is not submitted.
- Error text is stored in the DSPF data-space area (ERR 1 13 60) and selected by index (ERR,n).
- On cancel (Cmd 01), no job is submitted; the controller performs work-file cleanup.
- The report job's own runtime errors are handled by SPM831JQ, which is not staged; its error
  handling is Unable to determine from source code.

## 18. Security
- No dedicated sign-on authority program is called in the controller (no SGM580, GETUSR, or
  SGM527 at the CLP level).
- Module entry is governed by the calling menu and IBM i object authority.
- The internal user number is obtained from the user's menu preference record (MENUPRF).
- A named single school is checked for existence (TBLSTR) and for authorisation (SGM527) before
  the request is accepted.
- The multi-school selector (SST632) only presents and accepts schools the user is authorised
  for.
- This pattern (in-RPG school authority, no controller authority program) is a deviation from
  the SGM580/GETUSR pattern used by many modules and is documented as observed.

## 19. Program Call Hierarchy
> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S659] --> CL[SPM830CL controller]
    CL --> MG[MBRGET]
    CL --> AM[ADDMBR]
    CL --> RPG[SPM830 selection]
    RPG --> SS[SST632 multi-school selector]
    RPG --> AUTH[SGM527 school authority]
    RPG --> D525[SGM525 month validity]
    RPG --> D507[DAT507 date convert]
    RPG --> D506[DAT506 year range]
    RPG --> D505[DAT505 structure]
    RPG --> ID[IDATE validity]
    RPG --> DC[DATCHG convert]
    RPG --> DG[DATGET system date]
    RPG --> D10[DATE10 screen date]
    CL --> M16[MENU16 job queue option]
    CL --> JQ[SPM831JQ report job SBMJOB]
    CL --> MJQ[MSGJOBQ status message]
    CL --> ZM[ZAPMBR cleanup]
```

| Level | Program | Role |
|---|---|---|
| 0 | SPM830CL | Controller |
| 1 | SPM830 | Selection screen |
| 1 | SPM831JQ | Report job (submitted) |
| 1 | MBRGET / ADDMBR / ZAPMBR / MENU16 / MSGJOBQ | Shared utilities |
| 2 | SST632 | Multi-school selector |
| 2 | SGM527 / SGM525 / DAT505 / DAT506 / DAT507 / IDATE / DATCHG / DATGET / DATE10 | Validation / conversion |

## 20. Component Dependency Diagram
> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SPM830CL] --> RPG[SPM830]
    CL --> WF[WRKDLC work file]
    RPG --> DSPF[SPM830FM display]
    RPG --> TBL[TBLSTR]
    RPG --> MPRF[MENUPRF]
    RPG --> MCTL[MENUCTL]
    RPG --> SCHU[*SCHUAL]
    RPG --> AUTH[SGM527]
    AUTH --> SCHU
    AUTH --> MSLP[MKTSLP]
    AUTH --> TBLX[TBLSTX]
    RPG --> SS[SST632]
    SS --> TBL
    SS --> SCHU
    SS --> WF
    CL --> JQ[SPM831JQ]
```

## 21. Logical Architecture
- Presentation: SCR1 display screen (SPM830FM) driven by the SPM830 RPG.
- Application: SPM830 performs scope capture and validation; SPM830CL performs session setup,
  job submission and cleanup.
- Authorisation: data-driven school access via SGM527 (*SCHUAL, MKTSLP, TBLSTX) plus TBLSTR
  existence check.
- Integration: report generation delegated to the SPM831JQ batch job on a configured job queue.

## 22. Diagram Index
| Figure | Purpose | Mermaid location |
|---|---|---|
| Figure 1 -- Process Flow | End-to-end selection-to-submission flow | Section 5.2 |
| Figure 2 -- Component Dependency | Component/file dependency graph | Section 20 |
| Figure 3 -- Call Hierarchy | Program call tree | Section 19 |
| Figure 4 -- ERD | Entity relationship (business view) | Section 12.x and Section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
SPM830 is a medium-complexity selection program with several interdependent validation blocks
(report month, report selection, run-at date, run-at time) and three subroutines (INIT, WRTDTA,
CHKSTR). The heavy use of named indicators and change markers in columns 1-5 makes the active vs
commented code boundary non-obvious.

### 23.2 Notable Patterns
- Columns 1-5 are used as CHANGE MARKERS (e.g. 'tlh--', '07046', '|', '12012'). Per the
  project's fixed-format rule, a line is commented out ONLY when column 7 is '-' or '*'. Lines
  such as 273 ('tlh--C WTRNUM IFEQ 0'), 274 ('07046C MOVE N MTRNUM'), and 305-307, 319-323,
  328-331 (prefixed '|') have column 7 = space and are ACTIVE code. The genuinely commented-out
  blocks are those with column 7 = '*'.
- The internal user number is fetched from MENUPRF (not from a sign-on authority program), and
  school access is enforced in-RPG via SGM527.
- The school selection is carried to the report job through the WRKDLC work file plus a
  multi-select flag.

### 23.3 Missing Documentation
- SPM831JQ (report job) is not staged; its specification, report layout and error handling are
  Unable to determine from source code.
- DATGET and DATCHG are 3-line stubs; their internal behaviour is Unable to determine from
  source code.
- MKTSLP and TBLSTX file definitions are not staged; exact fields are Unable to determine from
  source code.
- The display file SPM830FM carries a generic DDS TEXT ("Event performance reporting selection
  screen") that does not describe this module; it is a copy-paste artifact and is not used as the
  displayed title.

### 23.4 Commented-out / removed code
- WRTDTA lines 277-292 (column 7 = '*'): an earlier all-schools loop that SETLL/READ TBLSTR and
  chained *SCHUAL to enumerate the user's authorised schools and wrote each to WRKDLC. It has been
  replaced by the single "all-schools flag" logic (BR-005, lines 273-275). The 'tlh--' marker on
  line 273 shows this refactor.
- CHKSTR line 324 (column 7 = '*'): an earlier direct chain of *SCHUAL for the authorisation
  check, replaced by the SGM527 call (lines 319-323, active).

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| SPM830FM | Available (staged in module) |
| TBLSTR | Available |
| *SCHUAL | Available (file definition SCHUAL.pf staged) |
| MENUPRF | Available (CTLSRC) |
| MENUCTL | Available (CTLSRC) |
| MKTSLP | Not found (file definition not staged; referenced by SGM527) |
| TBLSTX | Not found (file definition not staged; referenced by SGM527) |
| WRKDLC | Available (IBM i system work file) |

### A.2 Programs
| Program | Availability |
|---|---|
| SPM830CL | Available (staged in module) |
| SPM830 | Available (staged in module) |
| SPM831JQ | Not found |
| SST632 | Available |
| SGM527 | Available |
| SGM525 | Available |
| DAT505 | Available |
| DAT506 | Available |
| DAT507 | Available (CTLSRC) |
| IDATE | Available |
| DATGET | Not found (3-line stub) |
| DATCHG | Not found (3-line stub) |
| DATE10 | Available (CTLSRC) |
| MENU16 | Available |
| MBRGET | Available |
| ADDMBR | Available |
| ZAPMBR | Available |
| MSGJOBQ | Available (CTLSRC) |

### A.3 Display Files
| File | Availability |
|---|---|
| SPM830FM | Available (staged in module) |

### A.4 Printer Files
| File | Availability |
|---|---|
| (none in staged source) | n/a |
| SPM831JQ print output | Not found (report job not staged) |

### A.5 Summary
- In-module staged source: SPM830CL, SPM830, SPM830FM.
- Available shared/callee programs: SST632, SGM527, SGM525, DAT505, DAT506, DAT507, IDATE, DATE10,
  MENU16, MBRGET, ADDMBR, ZAPMBR, MSGJOBQ.
- Available files: TBLSTR, *SCHUAL.
- Not found: SPM831JQ (report job), DATGET (stub), DATCHG (stub), MKTSLP (file def), TBLSTX
  (file def).

## Appendix B: Source Code Listing
### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| SPM830CL.CLP | 74 | 01_SOURCE_FILE\SPM830CL_Course_UI_To_CI_Adjustment_Listing\SPM830CL.CLP |
| SPM830.RPG | 391 | 01_SOURCE_FILE\SPM830CL_Course_UI_To_CI_Adjustment_Listing\SPM830.RPG |
| SPM830FM.DSPF | 103 | 01_SOURCE_FILE\SPM830CL_Course_UI_To_CI_Adjustment_Listing\SPM830FM.DSPF |

Full text is in the staged source folder. This module's RPG column-7 audit: 0 lines have '-' in
column 7 (no '-' comment markers); commented-out code is marked with '*' in column 7.

## Appendix C: Prompt Version History
| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch, sections 9-11; shared standard S401-S450 sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM830CL.CLP
| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Get temp member name | _SUBPROGRAMS\MBRGET.rpg (Available) |
| ADDMBR | Add WRKDLC member | _SUBPROGRAMS\ADDMBR.clp (Available) |
| SPM830 | Selection screen | module (Available) |
| MENU16 | Job-queue option value | SST930 folder (Available) |
| SPM831JQ (SBMJOB) | Report job | Not staged (Not found) |
| MSGJOBQ | Post status message | _SUBPROGRAMS (Available, CTLSRC) |
| ZAPMBR | Delete temp work-file member | _SUBPROGRAMS\ZAPMBR.clp (Available) |

### D.2 SPM830.RPG
| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selector (Cmd 02) | _SUBPROGRAMS\SST632.rpg (Available) |
| SGM527 | School access-authority check (CHKSTR) | _SUBPROGRAMS\SGM527.rpg (Available) |
| SGM525 | Valid calendar month check | _SUBPROGRAMS\SGM525.rpg (Available) |
| DAT507 | Date format conversion | _SUBPROGRAMS (Available, CTLSRC) |
| DAT506 | Date year-range check | _SUBPROGRAMS\DAT506.rpg (Available) |
| DAT505 | Date structure check | _SUBPROGRAMS\DAT505.rpg (Available) |
| IDATE | Date validity check | _SUBPROGRAMS\IDATE.rpg (Available) |
| DATCHG | Date conversion (SYS to YMD) | _SUBPROGRAMS\DATCHG.rpg (Not found -- stub) |
| DATGET | Get system date | _SUBPROGRAMS\DATGET.clp (Not found -- stub) |
| DATE10 | Screen date with century | _SUBPROGRAMS (Available, CTLSRC) |
