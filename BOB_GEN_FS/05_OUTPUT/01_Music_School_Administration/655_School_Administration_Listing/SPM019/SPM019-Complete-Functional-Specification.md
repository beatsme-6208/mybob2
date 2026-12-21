# SPM019 -- School Administration Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**

Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this document |
|---|---|---|---|
| Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A (Figure 4) and Section 12.3 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded Business Rules Wiki)
9. User Stories (embedded)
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

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM019CL.CLP | 75 | CL controller: work file member lifecycle, interactive call of SPM019, batch job submission (SPM020JQ) |
| SPM019.RPG | 391 | Selection program: selection screen, validation, work file write |
| SPM019FM.DSPF | 104 | Selection display file (record SCRN1) |

Staged path: 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\

### 1.2 Scope

This module collects and validates the parameters for two school administration fee
listings -- "1. Details By School, Student #" and "2. Summary By School" -- and submits the
batch report job SPM020JQ on a job queue. The batch report program SPM020JQ is NOT staged;
its behaviour (report contents, layout, scope enforcement) is Unable to determine from
source code and is out of scope for this specification.

## 2. Program Overview

### 2.1 SPM019CL (CL controller, 75 lines)

Variables: cancel/accept code (&CANCOD), report marks (&REP1, &REP2), scope flag
(&MTRNUM), work file member name (&MBR1), report year-month (&REPYM / &REPYMC), run-at
date/time (&XRUNDT / &XRUNTM), job queue variables (&RUNQ, &CTLQS and option fields).

Sequence:

1. CALL MBRGET -- obtain the next available work file member name.
2. CALL ADDMBR -- add that member to WRKDLC.
3. OVRDBF WRKDLC to the new member.
4. CALL SPM019 with (&REPYM, &REP1, &REP2, &MTRNUM, &XRUNDT, &XRUNTM, &CANCOD).
5. If &CANCOD = 'CANCEL  ': GOTO END1 (ZAPMBR the member, then END).
6. CHGVAR &CTLQS = 8228; CALL MENU16 -- look up the job queue alias for option 8228.
7. CHGVAR &RUNQ = the alias; CHGVAR &REPYMC = &REPYM.
8. If &XRUNDT = 0 (no run-at date): label SCREEN1 -- SBMJOB CALL PGM(SPM020JQ) with
   (&REPYMC, &REP1, &REP2, &MTRNUM, &MBR1) as job SPM020JQ on job queue &RUNQ; CALL
   MSGJOBQ 'SPM020JQ  '; GOTO END.
9. Otherwise: SBMJOB the same command with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) (6-digit
   YYMMDD from the run-at date); CALL MSGJOBQ; GOTO END.
10. END1: CALL ZAPMBR 'WRKDLC  ' &MBR1 (cancel path only).
11. END: DLTOVR FILE(*ALL); ENDPGM.

Note: line 44 "/* GOTO INTERACT */" is an inert CL comment.

### 2.2 SPM019 (RPG selection program, 391 lines)

File specifications (as staged; column 7 audit applied):

| File | Access | Note |
|---|---|---|
| SPM019FM | WORKSTN (CF) | Selection screen |
| MENUCTL | IF, UC | Menu title/descriptions |
| TBLSTR | IF, K | School master |
| MENUPRF | IF, K | User menu preference |
| SCHUAL | -- | File spec PRESENT BUT DISABLED: line 14 is "12012F*SCHUAL" with column 7 = * (comment). The 12012 change replaced direct SCHUAL access with the SGM527 call |
| WRKDLC | UF, K, A | Selection work file (updated, temporary member) |

I-spec block (lines 21-27): defines the user ID extraction area (USERID) and the
date-conversion data structure (TEMDAT full 8-digit date, TEMMM 6-digit year-month overlay,
TEMDD day-of-month overlay) used to turn the 6-digit report month into a full date for
validation.

Entry parameters: report year-month (6), report mark 1 (1), report mark 2 (1), scope flag
(1), run-at date (6), run-at time, cancel/accept code (8).

Subroutines: INIT (system date/time and system year-month setup), CHKSTR (school existence
and authorisation check), WRTDTA (work file writer). Mainline: START tag with an EXFMT
SCRN1 keep-loop.

### 2.3 SPM019FM (display file, 104 lines)

One record format SCRN1: KEEP, MSGLOC(24), BLINK. Fields are documented in section 14.

## 3. Functional Specification

### 3.1 Selection screen (SCRN1)

The user sees the title "School Administration Listing", the current system date and time,
a school number field with a school name display, a year/month field, two report marks
("1. Details By School, Student #", "2. Summary By School"), a run-at date field
(DD/MM/YYYY) and a run-at time field (HH:MM:SS), and an error message line. Command keys:
Cmd 01 Return, Cmd 02 Multi School, Cmd 04 Multi Course Unit (displayed; no handler in the
staged program), Cmd 07 Accept Selections.

On each EXFMT cycle the program blanks the error line, runs the validation chain in order
(school, report month, report marks, run date/time), and loops. Only Cmd 07 exits the
loop.

### 3.2 Multi-school selection (Cmd 02, SST632)

Cmd 02 calls SST632, which lists schools from the school master filtered by an active
status record (TBLSTX) and by the SGM527 authorisation check; listed schools are
preselected. Accepting writes the chosen schools to the work file (WRKDLC store field) and
returns the "any selection" flag. Back in SPM019: if a selection exists, the school number
field is write-protected, set to blank, and the name display shows "Multi-selected"
(scope flag Y); otherwise the scope flag is N and the name display shows "(Blank = all
authorised schools)". While multi-select mode is active, the single-school check (CHKSTR)
is skipped.

### 3.3 School check (CHKSTR)

When the school number is blank, the name display is set to "(Blank = all authorised
schools)". Otherwise the school number is chained in TBLSTR: not found -> error text 01
("School selected does not exist.") and the school field is highlighted; found -> the
school name is displayed, then SGM527 is called with the user and the school (change 12012,
active code); if SGM527 does not return 'Y', error text 02 ("You are not authorised to
access this school.") is shown and the field highlighted.

### 3.4 Work file writer (WRTDTA)

On acceptance, if not in multi-select mode: a non-blank school number is written to the
work file (store field) if not already present, and the scope flag is set to Y; a blank
school number sets the scope flag to N (no work file records -- all authorised schools).
In multi-select mode the work file already holds the SST632 selection. The scope flag,
report month and report marks are returned to the controller as parameters.

### 3.5 Controller job submission

See section 2.1 steps 5-11. The controller asks MENU16 (option 8228) for the job queue
alias, submits SPM020JQ immediately or scheduled (SCDDATE/SCDTIME), posts the confirmation
via MSGJOBQ, and releases all database overrides. On cancel the work file member is
removed; on accept it is kept for the batch job.

## 4. Logical Application Structure

- Controller layer (SPM019CL): temporary work file lifecycle (MBRGET/ADDMBR/ZAPMBR),
  interactive call, job queue lookup (MENU16), batch submission (SBMJOB), confirmation
  (MSGJOBQ).
- Selection layer (SPM019): screen, validation chain, school checks (TBLSTR, SGM527),
  work file writer.
- Sub-screens/services: SST632 (multi-school selection, which itself calls SGM527), SGM525
  (date validity), DAT505/IDATE/DAT506/DATCHG (run date validation), DATGET/DATE10/DAT507
  (system date and report month conversion).
- Batch layer: SPM020JQ (not staged) reads the work file member and produces the listing.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu calls SPM019CL. The controller obtains a free work file member name (MBRGET),
adds the member to WRKDLC (ADDMBR), overrides the file to that member (OVRDBF), and calls
SPM019 interactively. SPM019 loads the menu title (MENUCTL), ensures the user's preference
record exists (MENUPRF), initialises the system date values (INIT), and opens the keep
screen SCRN1.

In the screen loop the user can press Cmd 01 (cancel: the program returns with the cancel
code), Cmd 02 (multi-school selection via SST632), or enter/modify fields. After every
EXFMT the validation chain runs: school existence and authorisation (unless in
multi-select mode), report month (non-blank, valid calendar month, allowed year range, not
later than the system month), report marks (at least one X), and run date/time (skip if
both blank; otherwise valid date, not in the past, mandatory valid time, and if the date is
today the time must be in the future). Any failure shows the matching error message and
re-displays the screen.

When the user presses Cmd 07 (Accept), the program writes the school scope to the work
file, sets the scope flag, returns with the accept code and the selected parameters, and
the controller either submits the batch job SPM020JQ now or schedules it at the given
date/time on the job queue from option 8228, posts the confirmation message, releases all
overrides and ends. On cancel the controller first removes the work file member.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S655 School Administration Listing] --> B[Controller allocates temporary work file member]
  B --> C[Selection screen SPM019]
  C --> D{User action}
  D -->|Cmd 01 Return| E[Cancel: remove work file member, release overrides]
  E --> Z1[End - no report submitted]
  D -->|Cmd 02 Multi School| F[SST632 multi school selection on authorised active schools]
  F --> C
  D -->|Single school entered| G{School exists and user authorised}
  G -->|No| H[Error message shown on screen]
  H --> C
  G -->|Yes| C
  C --> I{Report month, report marks, run date and time all valid}
  I -->|No| H
  I -->|Yes| J{Cmd 07 Accept Selections}
  J -->|No, re-enter| C
  J -->|Yes| K[Write school scope to work file, set scope flag]
  K --> L[Ask option table 8228 for job queue alias]
  L --> M{Run date supplied}
  M -->|No| N[Submit batch job SPM020JQ now]
  M -->|Yes| O[Schedule batch job SPM020JQ at the given date and time]
  N --> P[MSGJOBQ posts job confirmation to user]
  O --> P
  P --> Z2[End - overrides released]
```

## 6. Decision Logic

| # | Decision | Condition | Outcome |
|---|---|---|---|
| 1 | Cancel | Cmd 01 pressed | Cancel code CANCEL returned; controller removes work file member and ends without submitting |
| 2 | Multi-select mode | Cmd 02 pressed and SST632 returns any-selection Y | School number blanked and write-protected; name display "Multi-selected"; scope flag Y |
| 3 | Multi-select no choice | Cmd 02 pressed and SST632 returns N | Scope flag N; name display "(Blank = all authorised schools)" |
| 4 | Skip school check | Multi-select mode active | CHKSTR not executed |
| 5 | Blank school | School number zero in CHKSTR | Name display "(Blank = all authorised schools)" |
| 6 | School exists | Chain TBLSTR by school number | Not found: error text 01, field highlighted; found: school name displayed |
| 7 | School authorised | SGM527 (user, school) returns Y | Not Y: error text 02, field highlighted |
| 8 | Month present | Report year-month not zero | Zero: error text 09 |
| 9 | Month valid | First day of the month is a valid calendar date (SGM525) | Invalid: error text 10 |
| 10 | Year range | DAT506 year range check | Fail: message supplied by DAT506 |
| 11 | Month not future | Report year-month not greater than system year-month | Greater: error text 11 |
| 12 | Report selected | At least one report mark is X | Neither: error text 03, both report fields highlighted |
| 13 | Schedule skip | Run date zero AND run time zero | Validation skipped, immediate run |
| 14 | Time with date | Run date zero but time not zero | Error text 07 |
| 15 | Date valid | IDATE validates the run date | Invalid: error text 05 |
| 16 | Run date year | DAT506 year range on run date | Fail: utility message shown |
| 17 | Date not past | Century and date not before the current date | Past: error text 06 |
| 18 | Time mandatory | Run time zero while a date is given | Error text 07 |
| 19 | Time range | Time not below zero and not above 23:59:59; minutes and seconds not above 59 | Out of range: error text 08 |
| 20 | Time not past today | When run date equals today, run time not earlier than system time | Earlier: error text 08 |
| 21 | Accept | Cmd 07 pressed with all validation passed | WRTDTA writes scope, accept code returned |
| 22 | Work file write | Not multi-select mode | School non-blank: scope flag Y, school stored in work file; school blank: scope flag N |
| 23 | Controller cancel | Cancel code CANCEL | ZAPMBR member, DLTOVR *ALL, end |
| 24 | Immediate submit | Run date zero | SBMJOB now on queue from option 8228 |
| 25 | Scheduled submit | Run date non-zero | SBMJOB with SCDDATE/SCDTIME |

## 7. State Transitions

The module maintains no persistent business state other than:

- The user's MENUPRF record (created if missing at start-up).
- The temporary WRKDLC member (created at controller start; deleted on cancel; kept on
  accept for the batch job).

Session states:

| State | Trigger | Next state |
|---|---|---|
| STARTUP | Controller allocates work file member, SPM019 initialises | SCREEN |
| SCREEN | Validation failure | SCREEN (error shown, values kept) |
| SCREEN | Cmd 01 | CANCELLED (member removed, no job) |
| SCREEN | Cmd 02 | MULTI-SELECT (SST632), back to SCREEN |
| SCREEN | Cmd 07 with valid input | ACCEPTED (scope written to work file) |
| ACCEPTED | Controller submits job now | SUBMITTED (job on queue) |
| ACCEPTED | Controller schedules job | SCHEDULED (job at date/time) |
| SUBMITTED / SCHEDULED | MSGJOBQ posted, overrides released | COMPLETE |
| CANCELLED | Overrides released | COMPLETE |

## 8. Business Rules

# School Administration Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**

Version 2.0 | December 2026

---

## About This Document

Business rules wiki for the School Administration Listing module (S No S655, called program
SPM019CL, inner program SPM019). Written to the Business View v2 standard: plain business
language in prose; program names, field names and indicator numbers appear only in tables
and source-evidence lines. Every rule carries a one-line source reference. Where the staged
source cannot prove a behaviour, this document states exactly: "Unable to determine from
source code."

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

The School Administration Listing module lets a school administration user request two
management listings of school administration fees:

1. "1. Details By School, Student #" -- a detailed listing.
2. "2. Summary By School" -- a school-level summary listing.

The user works at a single selection screen (the display file describes it as the "Event
performance reporting selection screen"). The user selects the report month (YYYYMM), marks
one or both reports with the letter X, chooses the school scope (blank for all authorised
schools, one specific school, or a multi-selection of schools), and optionally schedules the
run for a future date and time.

The selection program (SPM019) only collects and validates parameters. On acceptance, the
controller (SPM019CL) submits the actual report work as a batch job (SPM020JQ) on a job
queue and posts a confirmation message to the user. The report is therefore produced
asynchronously, after the user has left the screen.

## 2. How to Access This Module

From the menu system, select S No S655 "School Administration Listing". The menu calls the
controller SPM019CL, which opens the SPM019 selection screen. The screen title displayed is
"School Administration Listing".

Access control: the controller performs NO authentication program call (no SGM580, no
GETUSR). Access is enforced by the calling menu and IBM i object authority, plus an
in-program school-level authorisation check (see section 9). This is flagged as a deviation
from the SGM580 pattern used by most listing modules.

## 3. User Stories

Short index (full stories in SPM019-User-Stories.md):

1. US-655-001 -- Select the report month
2. US-655-002 -- Select the reports to include
3. US-655-003 -- Choose the school scope
4. US-655-004 -- Multi-select schools
5. US-655-005 -- Get immediate validation feedback
6. US-655-006 -- Run the listing immediately
7. US-655-007 -- Schedule the listing for a future date and time
8. US-655-008 -- Cancel without running

## 4. Business Rules

### BR-001: The report month is mandatory and must be a valid, non-future month

The report month must be entered as a 6-digit year-month value. The program builds the first
day of that month and validates it as a real calendar date (rejecting for example a month 13),
checks it against the allowed year range, and rejects any month later than the current system
month. Future report months are therefore not allowed.

Source: SPM019.RPG lines 81-124 (report-month checks; DAT507 conversion; SGM525 date validity;
DAT506 year range; WREPYM IFGT WSYSYM).

### BR-002: At least one report must be selected; both may be

Each desired report is marked with the letter X. If neither report is marked, the selection is
rejected with an error. Marking both reports is accepted, and both marks are passed to the
batch job. The two reports are "1. Details By School, Student #" and "2. Summary By School".

Source: SPM019.RPG lines 127-135 (both report marks must not be other than X); SPM019FM.DSPF
lines 60-75 (report labels).

### BR-003: A blank school means all authorised schools

If no school number is entered, the listing covers all schools the user is authorised for.
The screen displays "(Blank = all authorised schools)" in the school name area, and the
batch job is told (via the scope flag) to run for all authorised schools.

Source: SPM019FM.DSPF line 377 (description string 02); SPM019.RPG lines 305-307 and 274-276
(blank school sets the scope flag to N).

### BR-004: An entered school must exist

A single entered school number must exist in the school master table; otherwise the error
"School selected does not exist." is shown and the school name display is not populated.

Source: SPM019.RPG lines 308-313 (chain on TBLSTR, error text 01); error table line 381.

### BR-005: The user must be authorised for an entered school

For a single entered school, the program calls the school access authority check (SGM527)
with the user and the school. If the check does not return OK, the error "You are not
authorised to access this school." is shown. The authority check itself grants access when a
direct user-to-school authorisation record exists, or via the user's chain authority in the
sales team/staff file where the school is flagged active.

Source: SPM019.RPG lines 318-331 (change 12012: active SGM527 call, error text 02);
SGM527.rpg lines 44-148 (SCHUAL direct grant; MKTSLP chain authority with TBLSTX active flag).

### BR-006: Multi-school selection is restricted to authorised, active schools

The multi-school selection program (SST632) lists schools from the school master, keeps only
schools that have a status record with an active indicator, and shows only schools for which
the authority check (SGM527) returns OK. Listed schools are preselected. The user's choices
are written to the selection work file that the batch report reads; returning without a
selection clears any previous selection.

Source: SST632.rpg lines 109-144 (list build with TBLSTX active check and SGM527 authority),
lines 212-231 (write selection to work file), lines 59-63 (return clears work file);
SPM019.RPG lines 61-75 (multi-select mode handling).

### BR-007: The school scope is handed to the batch job as a flag plus a work file

On acceptance, the school scope is captured three ways: a single entered school is stored in
the selection work file and the scope flag is Y; a blank school writes no work file records
and the scope flag is N (all authorised schools); a multi-selection already holds the chosen
schools in the work file and the scope flag is Y. The batch job receives the scope flag, the
report month, both report marks, and the work file member name.

Source: SPM019.RPG lines 262-295 (WRTDTA work file writer); SPM019CL.CLP lines 36-38 (call
parameters), lines 58-70 (job submission parameters).

### BR-008: Run date and time are optional; both blank means run immediately

If both the run-at date and run-at time are blank, the job is submitted to the job queue at
once. If a date is given, the time is mandatory (a time of zero together with a date is an
error). The date must be a valid calendar date that is not earlier than today; when the date
is today, the time must be later than the current system time.

Source: SPM019.RPG lines 140-244 (run date/time validation chain); SPM019CL.CLP lines 55-70
(immediate submit versus SCDDATE/SCDTIME scheduled submit).

### BR-009: The report runs as a batch job on a selected job queue

The controller asks the system option table (MENU16, option 8228) for the job queue alias to
use, submits the report program SPM020JQ as a job of the same name to that queue, and then
posts a job queue confirmation message (MSGJOBQ) to the user.

Source: SPM019CL.CLP lines 48-71.

### BR-010: Cancelling cleans up the temporary work file

Before the screen opens, the controller allocates a temporary work file member (name from
MBRGET, member added by ADDMBR, file overridden to that member). If the user returns
(cancels), the member is removed (ZAPMBR) and all database overrides are released; no job is
submitted. On acceptance the member is intentionally left in place because the batch job
needs to read the selected schools from it.

Source: SPM019CL.CLP lines 32-34 (allocation), lines 40-42 (cancel path), lines 64-74
(accept path skips member removal).

### BR-011: A user preference record must exist

At start-up the program looks up the user's record in the user menu preference file
(MENUPRF) keyed by user ID. If the user has no record, one is created; if a record exists it
is reset to a neutral value. The preference record carries the user context used by the
school checks. (The staged MENUPRF definition does not show the user/school fields this
module writes -- see Known Gaps.)

Source: SPM019.RPG lines 42-44.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S655 School Administration Listing] --> B[Controller allocates temporary work file member]
  B --> C[Selection screen SPM019]
  C --> D{User action}
  D -->|Cmd 01 Return| E[Cancel: remove work file member, release overrides]
  E --> Z1[End - no report submitted]
  D -->|Cmd 02 Multi School| F[SST632 multi school selection on authorised active schools]
  F --> C
  D -->|Single school entered| G{School exists and user authorised}
  G -->|No| H[Error message shown on screen]
  H --> C
  G -->|Yes| C
  C --> I{Report month, report marks, run date and time all valid}
  I -->|No| H
  I -->|Yes| J{Cmd 07 Accept Selections}
  J -->|No, re-enter| C
  J -->|Yes| K[Write school scope to work file, set scope flag]
  K --> L[Ask option table 8228 for job queue alias]
  L --> M{Run date supplied}
  M -->|No| N[Submit batch job SPM020JQ now]
  M -->|Yes| O[Schedule batch job SPM020JQ at the given date and time]
  N --> P[MSGJOBQ posts job confirmation to user]
  O --> P
  P --> Z2[End - overrides released]
```

## 6. Validation Rules

All validation happens on the selection screen; on failure the screen is kept with the
values entered and the offending field is highlighted.

| # | Rule | Message shown |
|---|---|---|
| 1 | Report month must not be blank | Report month must not be blank ! |
| 2 | Report month must be a real calendar month in YYYYMM form | Report month must be in YYYYMM format. |
| 3 | Report month must be within the allowed year range | Message supplied by the year-range utility (DAT506) |
| 4 | Report month must not be later than the system month | Report month must be <= system month. |
| 5 | At least one report must be marked X | At least one report must be selected. |
| 6 | An entered school must exist in the school master | School selected does not exist. |
| 7 | The user must be authorised for the entered school | You are not authorised to access this school. |
| 8 | Run-at date, when given, must be a valid date | Invalid Run at Date entered. |
| 9 | Run-at date must not be earlier than the current date | Run at Date cannot be before Current Date. |
| 10 | Run-at time is required when a date is given (zero time only allowed with a blank date) | Run at Time can only be 0 if the Run at Date is blank. |
| 11 | Run-at time must be a valid time in HH:MM:SS form (00:00:00 to 23:59:59) | Invalid Run at Time entered. |
| 12 | When the run-at date is today, the run-at time must be later than the current system time | Invalid Run at Time entered. |

Source: SPM019.RPG lines 81-244 (validation chain); error text table lines 380-391.

## 7. Data Entities

Business names; the physical file name is in parentheses:

- School Master (TBLSTR) -- valid school numbers and names.
- School Status (TBLSTX) -- active-school indicator; definition not staged.
- User School Authorization (SCHUAL) -- direct user-to-school grants.
- Sales Team Staff (MKTSLP) -- chain-authority records; definition not staged.
- User Menu Preference (MENUPRF) -- per-user preference record.
- Selection Work File (WRKDLC) -- carries the selected school numbers to the batch job.
- Menu Control (MENUCTL) -- screen title and description strings.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM020JQ | Batch report program submitted by the controller | Not found |
| SST632 | Multi-school selection; writes the selection to the work file | Available (staged, _SUBPROGRAMS) |
| SGM527 | School access authority check (user, school) | Available (staged, _SUBPROGRAMS) |
| SGM525 | Date validity check for the report month | Available (staged, _SUBPROGRAMS) |
| DAT505 | Split an 8-digit date into century and 6-digit part | Available (staged, _SUBPROGRAMS) |
| DAT506 | Year range check on a date | Available (staged, _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DATE10 | System date with century for the screen | Available (CTLSRC) |
| IDATE | Validate a system-format date | Available (staged, _SUBPROGRAMS) |
| DATGET | Retrieve the system date | Not found (staged file is a 3-line stub) |
| DATCHG | Date format conversion (SYS/YMD) | Not found (staged file is a 3-line stub) |
| MBRGET | Next available work file member name | Available (staged, _SUBPROGRAMS) |
| ADDMBR | Add a member to the work file | Available (staged, _SUBPROGRAMS) |
| ZAPMBR | Remove the work file member | Available (staged, _SUBPROGRAMS) |
| MENU16 | System option table lookup (job queue option 8228) | Available (staged, SST930 folder) |
| MSGJOBQ | Post the job queue confirmation message | Available (staged, _SUBPROGRAMS) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| SPM019FM | Selection display file (SCRN1) | Available (staged in module folder) |
| MENUCTL | Screen title and description strings | Available (staged, CTLSRC family) |
| MENUPRF | User menu preference record | Available (staged); staged definition differs from the fields used here |
| TBLSTR | School master (number, name) | Available (staged, _SUBPROGRAMS) |
| WRKDLC | Selection work file (school number only is used) | Available (MMSRC, staged) |
| SCHUAL | User school authorization (used inside SGM527) | Available (staged, _SUBPROGRAMS) |
| TBLSTX | School status / active flag (used by SGM527, SST632) | Not found (referenced in staged source, definition absent) |
| MKTSLP | Sales team/staff chain authority (used by SGM527) | Not found (referenced in staged source, definition absent) |

## 9. Security and Authorization

- The controller (SPM019CL) performs NO authentication program call -- no SGM580, no GETUSR.
  This is a deviation from the SGM580 pattern used by most listing modules. Access to the
  menu is therefore enforced by the calling menu and IBM i object authority (flagged as a
  deviation; no program-level user authorisation exists at controller level).
- School-level authorisation is enforced inside the selection program: for a single entered
  school, SGM527 must return OK (otherwise error text 02). In multi-select mode, SST632 only
  lists schools for which SGM527 returns OK, so the user can only pick authorised schools.
- SGM527 logic (staged): access is granted directly when a user-to-school record exists in
  the user school authorization file (SCHUAL); otherwise via the user's chain-authority
  records in the sales team/staff file (MKTSLP) where the school is flagged active in the
  school status table (TBLSTX).
- A blank school ("all authorised schools") scope means the batch report should cover only
  the user's authorised schools. The enforcement of that limitation inside the batch report
  (SPM020JQ) is unable to determine from source code because SPM020JQ is not staged.

## 10. Error Messages

The screen error area holds one of these messages (error text table, SPM019.RPG lines
380-391):

| # | Message |
|---|---|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Report month must not be blank ! |
| 10 | Report month must be in YYYYMM format. |
| 11 | Report month must be <= system month. |

Note: message 04 ("Please use 'X' only") is defined in the error text table, but no active
code path in the staged source loads it.

## 11. Known Gaps and Business Risks

- SPM020JQ, the batch report program, is not staged. What the user actually receives (report
  contents, layout, sorting, the handling of the "all authorised schools" scope) is unable to
  determine from source code.
- TBLSTX and MKTSLP definitions are not staged. Their field-level behaviour is known only
  from usage in the staged SGM527 and SST632 source (active-school indicator; chain
  authority type).
- The staged MENUPRF definition (a user profile record with default menu / job queue fields,
  keyed by profile) does not include the user/school fields this module writes into the
  user's record. The exact live record layout used here is unable to determine from source
  code.
- The staged WRKDLC definition is a shared work file keyed on store number; only the store
  field is used by this module (per the comment in SST632), the remaining fields
  (department, charge amounts) are ignored.
- Commented-out code (column 7 is * in the staged file, verified line by line):
  - SPM019.RPG line 14: the SCHUAL file specification is disabled (change marker 12012); the
    school check now calls SGM527 instead of chaining SCHUAL directly.
  - SPM019.RPG CHKSTR lines 324-327: the old direct SCHUAL chain and its indicator handling
    are commented out, replaced by the active SGM527 call (lines 318-323) and error text 02
    (lines 328-330).
  - SPM019.RPG WRTDTA lines 278-293: the old block that copied every authorised store from
    the school master into the work file is commented out (C******/C* lines), replaced by the
    current single-school write plus the scope flag (lines 264-276, change markers tlh-- and
    07046).
  - SPM019.RPG line 134: "MOVE *BLANKS ERROR" is commented out inside the valid-reports
    branch, so once a report-selection error has been shown it is not cleared when the user
    corrects the marks.
  - SPM019CL.CLP line 44: "/* GOTO INTERACT */" is an inert CL comment.
- The screen prints "Cmd 04 = Multi Course Unit" but no handler for command 04 exists in the
  staged selection program; its effect is unable to determine from source code.
- Risk: with no controller-level authentication call, program-level protection depends on
  menu access, IBM i object authority, and the in-program school checks. If the batch job
  did not re-check authorisation for the "all authorised schools" scope, a user could in
  principle widen the scope -- unverifiable because SPM020JQ is not staged.

## 12. Considerations for Modernisation

- Replace the interactive-then-batch hand-off (temporary work file member plus job queue)
  with a single scheduled-job API. The work file member lifecycle (allocate on entry, keep on
  accept, delete on cancel) is fragile across the job boundary.
- The job queue comes from a numeric system option (8228) via MENU16; a named, configurable
  queue per user or role would simplify operations and audit.
- The school authorisation logic (SCHUAL direct grant, MKTSLP chain authority, TBLSTX active
  flag) is duplicated across SGM527, SST632 and SPM019; centralising it in one service would
  reduce drift.
- Date validation chains seven different date utilities (DATGET, DATCHG, DAT505, DAT506,
  DAT507, DATE10, IDATE, SGM525) with mixed formats (SYS, YMD, DMY, 6- and 8-digit);
  standardising on one date component would cut defects.
- The selection screen mixes display and validation in one KEEP loop; a form-based front end
  with server-side re-validation would map cleanly onto the rules in section 6.
## 9. User Stories

# School Administration Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**

Version 2.0 | December 2026

---

## About This Document

User stories for the School Administration Listing module (S No S655, called program
SPM019CL, inner program SPM019). Business View v2 standard: plain business language,
testable acceptance criteria, every criterion traceable to the staged source. Where the
staged source cannot prove a behaviour, the criteria say "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S655 School Administration Listing |
| Primary Program | SPM019 (RPG selection program) |
| Controller | SPM019CL (CL controller) |
| Menu | School Administration Listing |
| Access Level | No controller-level authentication program call; menu and object authority, plus in-program school authorisation check (SGM527) |
| Source Files | SPM019.RPG (391 lines), SPM019CL.CLP (75 lines), SPM019FM.DSPF (104 lines) in 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\ |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose what to report | US-655-001, US-655-002 |
| Epic 2: Choose the school scope | US-655-003, US-655-004 |
| Epic 3: Schedule and submit | US-655-005, US-655-006, US-655-007, US-655-008 |

## How to Access This Module

From the menu system, select S No S655 "School Administration Listing". The controller
opens the selection screen, titled "School Administration Listing", with the current system
date and time displayed for reference.

## Epic 1: Choose what to report

### US-655-001 | Select the report month

As a school administration user, I want to pick the month the listing should cover
(year/month), so that I can produce the listing for any past or current month.

Acceptance criteria:

- The month field accepts a 6-digit year/month value.
- Leaving the month blank shows "Report month must not be blank !".
- A value that does not form a valid calendar month (for example month 13) shows
  "Report month must be in YYYYMM format."
- A month outside the allowed year range is rejected with the message supplied by the
  year-range utility (DAT506).
- A month later than the current system month shows "Report month must be <= system month."

Source: SPM019.RPG lines 81-124.

### US-655-002 | Select the reports to include

As a school administration user, I want to mark which of the two reports to produce
("1. Details By School, Student #" and "2. Summary By School"), so that I can request one or
both reports in a single run.

Acceptance criteria:

- Each report is marked with the letter X.
- Marking neither report shows "At least one report must be selected."
- Marking both reports is accepted, and both marks are passed to the batch job.

Source: SPM019.RPG lines 127-135; SPM019FM.DSPF lines 60-75.

## Epic 2: Choose the school scope

### US-655-003 | Choose the school scope

As a school administration user, I want to run the listing for all my authorised schools, or
for one specific school, so that the listing matches my responsibility.

Acceptance criteria:

- Leaving the school number blank displays "(Blank = all authorised schools)", and the batch
  job is told to cover all authorised schools (scope flag N).
- Entering a school number that does not exist shows "School selected does not exist."
- Entering a school the user is not authorised for shows "You are not authorised to access
  this school."
- A valid, authorised school displays the school name and is stored in the selection work
  file (scope flag Y).

Source: SPM019.RPG lines 61-78, 262-295, 299-334; SPM019FM.DSPF line 377.

### US-655-004 | Multi-select schools

As a school administration user, I want to select several schools at once from a list, so
that I can produce one combined listing.

Acceptance criteria:

- Cmd 02 (Multi School) opens the multi-school selection screen (SST632).
- The list shows only schools that have an active status record and for which the user has
  authorisation; listed schools are preselected.
- Accepting the list stores the chosen schools in the selection work file; back on the main
  screen the school number field becomes non-editable and the school name area shows
  "Multi-selected".
- Returning from the multi-select screen without a selection clears any previous selection
  and the main screen shows "(Blank = all authorised schools)".

Source: SPM019.RPG lines 61-75; SST632.rpg lines 51-88, 109-144, 212-231.

## Epic 3: Schedule and submit

### US-655-005 | Get immediate validation feedback

As a school administration user, I want errors shown on the screen immediately, so that I
can correct my entry without losing the rest of the selection.

Acceptance criteria:

- Every rule in the Business Rules Wiki section 6 (Validation Rules) is enforced on the
  screen before acceptance.
- On an error, the screen keeps the entered values (KEEP) and the rejected field is
  highlighted in the pick colour.
- A previously shown error is not automatically cleared when the user corrects a report mark
  (the clear-error line in the source is commented out); it is replaced by the next error or
  remains until the screen is closed.

Source: SPM019.RPG lines 81-244, 134 (commented-out clear line); SPM019FM.DSPF KEEP keyword.

### US-655-006 | Run the listing immediately

As a school administration user, I want to run the listing now by leaving the run-at date
and run-at time blank, so that I get the report as soon as possible.

Acceptance criteria:

- With both fields blank, the job is submitted to the job queue immediately on acceptance.
- A run-at date with a zero time is rejected with "Run at Time can only be 0 if the Run at
  Date is blank."
- On acceptance, the user receives a job queue confirmation message (MSGJOBQ).

Source: SPM019.RPG lines 140-152, 209-213; SPM019CL.CLP lines 55-71.

### US-655-007 | Schedule the listing for a future date and time

As a school administration user, I want to schedule the listing for a future date and time,
so that the report is produced when I need it (for example at month end).

Acceptance criteria:

- The date is entered in DD/MM/YYYY form and the time in HH:MM:SS form.
- An invalid date is rejected with "Invalid Run at Date entered."
- A date earlier than the current date is rejected with "Run at Date cannot be before
  Current Date."
- An out-of-range time, or minutes or seconds above 59, is rejected with "Invalid Run at
  Time entered."
- When the date is the current date, a time earlier than the current system time is rejected
  with "Invalid Run at Time entered."
- On acceptance, the job is scheduled on the given date and time (SCDDATE/SCDTIME) instead of
  running immediately.

Source: SPM019.RPG lines 149-244; SPM019CL.CLP lines 55-64.

### US-655-008 | Cancel without running

As a school administration user, I want to cancel the selection, so that nothing is run and
no temporary data is left behind.

Acceptance criteria:

- Cmd 01 (Return) cancels the selection.
- On cancel, the controller removes the temporary work file member (ZAPMBR) and releases all
  database overrides (DLTOVR *ALL); no job is submitted.

Source: SPM019CL.CLP lines 40-42, 73-74.

## Known Gaps and Business Risks

- The batch report program (SPM020JQ) is not staged; what the user actually receives (report
  contents and layout) is unable to determine from source code.
- The controller makes no authentication program call; access control relies on the calling
  menu, IBM i object authority, and the in-program school authorisation check (see Business
  Rules Wiki section 9).
- "Cmd 04 = Multi Course Unit" is printed on the screen but has no handler in the staged
  selection program; its effect is unable to determine from source code.

## Considerations for Modernisation

- One scheduled job instead of a work-file hand-off across the job boundary.
- A centralised school-authorisation service instead of the logic duplicated in SGM527,
  SST632 and SPM019.
- A standard date component instead of seven mixed date utilities.
- A form-based front end with server-side re-validation mapped onto the existing rules.
## 9A. Embedded ERD (Business View)

# School Administration Listing
## Entity Relationship Diagram (Business View)

> **Module:** School Administration Listing (SPM019CL / SPM019)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SPM019FM, MENUCTL, MENUPRF, TBLSTR, WRKDLC, SCHUAL (TBLSTX and MKTSLP are referenced in staged source but their definitions are not staged)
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
| School Master | TBLSTR | STRNUM | Valid school numbers and names; single school is validated against it; list source for the multi-select screen |
| School Status | TBLSTX | (school number, per usage) | Active-school indicator used by the authorisation check (SGM527) and the multi-select list; definition not staged |
| User School Authorization | SCHUAL | SCHNUM + STRNUM | Direct user-to-school access grants, checked by SGM527 |
| Sales Team Staff | MKTSLP | (user, per usage) | Chain-authority records used by SGM527; definition not staged |
| User Menu Preference | MENUPRF | user key (staged definition: MENPRF) | Per-user preference record; created at start-up if missing |
| Selection Work File | WRKDLC | WSTORE | Carries the selected school numbers from the selection screen to the batch report job |
| Menu Control | MENUCTL | record 1 | Screen title and description strings |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o| SCHOOL_STATUS : "has status in"
    USER_SCHOOL_AUTHORIZATION }o--|| SCHOOL_MASTER : "grants access to"
    SALES_TEAM_STAFF }o--o{ SCHOOL_MASTER : "chain authority covers"
    USER_MENU_PREFERENCE ||--o{ USER_SCHOOL_AUTHORIZATION : "identifies user in"
    SCHOOL_MASTER ||--o{ SELECTION_WORK_FILE : "schools copied into"
    SELECTION_WORK_FILE ||--|| BATCH_REPORT_JOB : "supplies school list to"
    MENU_CONTROL ||--|| SELECTION_SCREEN : "titles"
```

Note: BATCH_REPORT_JOB (SPM020JQ) and SELECTION_SCREEN (SPM019FM/SCRN1) are logical
entities of this module, not database files.

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

Staged definition ("MMS Store Table", keyed by STRNUM). Fields relevant to this module:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3 numeric | School (store) number -- the key |
| STRNAM | 30 alpha | School name, displayed on the selection screen |
| STMNGR | 20 alpha | School manager name (shown in the multi-select list) |
| REGNUM | 3 numeric | Region number |
| STRDST | 3 numeric | District number |
| STRTYP | 1 alpha | Store type |
| STPHON | 20 alpha | School phone number |
| STADD1 / STADD2 / STADD3 | 30 alpha | Address lines |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### 3.2 School Status (TBLSTX)

Not staged. Usage in the staged source (SGM527.rpg, SST632.rpg): the file is chained by
school number; the field STBSCI ('Y' = active) gates both the chain-authority access
decision and inclusion of the school in the multi-select list. Full field list: Unable to
determine from source code.

### 3.3 User School Authorization (SCHUAL)

Staged definition ("User Access Level Control", keyed by SCHNUM + STRNUM):

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 numeric | User number |
| STRNUM | 3 numeric | School (store) number |
| SCHALN | 1 numeric | User access level |
| SCHDFS | 1 alpha | Default flag |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

### 3.4 Sales Team Staff (MKTSLP)

Not staged. Usage in the staged source (SGM527.rpg): records are read per user; the
authority type field (MKSTYP) selects the check that runs, and the current active logic
handles chain authority ('C') by matching the user's schools against the school status
table. An earlier region/district/store authority logic (MKTTEM) exists in commented-out
code. Full field list: Unable to determine from source code.

### 3.5 User Menu Preference (MENUPRF)

Staged definition:

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10 alpha | User profile -- the key |
| MENDEF | 6 alpha | Default menu |
| MENJBD | 10 alpha | Default job description |
| MENPRQ | 10 alpha | Override output queue |
| MENUJQ | 10 alpha | User override job queue |
| MENCMP | 3 numeric | Default G/L company |
| MENUSR | 5 numeric | User number |

Note: the module programs (SPM019, SST632) write user/school fields (INUSR#, STRNUM) into
the user's MENUPRF record; those fields are not in the staged definition. The exact live
record layout used here: Unable to determine from source code.

### 3.6 Selection Work File (WRKDLC)

Staged definition (shared work file, keyed by WSTORE + WDEPT):

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | 3 numeric | School (store) number -- the only field used by this module |
| WDEPT | 3 numeric | Department -- not used by this module |
| WCHARG | 9 numeric (2 decimals) | Total charges -- not used by this module |
| WCAMTD / WCAMTT / WCAMTO | 9 numeric (2 decimals) | Charge amounts by type -- not used by this module |

A temporary member (name from MBRGET) is allocated per run; the controller overrides the
file to that member. On cancel the member is removed; on accept it is kept for the batch
job.

### 3.7 Menu Control (MENUCTL)

Record 1 supplies the screen title "School Administration Listing" and the three
description strings: "(Blank = all)", "(Blank = all authorised schools)" and
"Multi-selected".

## 4. Relationship Descriptions

- SCHOOL_MASTER 1..0/1 SCHOOL_STATUS -- each school may have one status record; a school
  without an active status record is not selectable in multi-select and is not covered by
  chain authority.
- USER_SCHOOL_AUTHORIZATION n..1 SCHOOL_MASTER -- each grant references exactly one school.
- SALES_TEAM_STAFF m..n SCHOOL_MASTER -- a user's chain-authority records cover the schools
  flagged active in the school status table.
- USER_MENU_PREFERENCE 1..n USER_SCHOOL_AUTHORIZATION -- the user key links the user's
  preference record with that user's access grants.
- SCHOOL_MASTER 1..n SELECTION_WORK_FILE -- selected school numbers are copied from the
  school master into the work file (single school by SPM019, multi-school by SST632).
- SELECTION_WORK_FILE 1..1 BATCH_REPORT_JOB -- the batch job receives the work file member
  name as a parameter and reads the school list from it.

## 5. Key Design Notes

- The work file is the bridge between the interactive session and the batch job: the
  controller allocates a member, the selection screen (or the multi-select screen) writes
  school numbers, and the batch job reads them through the member name passed as a
  parameter.
- Two authorisation layers feed one decision: direct grants (SCHUAL) and chain authority
  (MKTSLP with the TBLSTX active flag), consolidated by the SGM527 service.
- The selection screen itself never touches transactional data; it only validates and
  packages parameters (report month, report marks, school scope flag, run date/time).
- The scope flag (single schools in the work file, or all authorised schools) is the only
  link between the screen and how wide the batch report runs.

## 6. Known Gaps and Migration Notes

- TBLSTX, MKTSLP and SPM020JQ are not staged; their internal structure and report output
  are Unable to determine from source code.
- The staged MENUPRF definition does not match the fields the module programs write; the
  live layout must be confirmed before migration.
- Migration: replace the work-file hand-off with a direct job parameter or a query;
  centralise the authorisation service; keep the SCHUAL direct-grant plus chain-authority
  model as the single source of school access.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately (mermaid source in the Business Rules Wiki, section 5) |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above, section 2) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD generated from staged source (S655 takeover build) |

## 10. Validation Rules

See the Business Rules Wiki section 6 (Validation Rules), embedded in section 8 of this
document. Summary of the on-screen rules:

| # | Rule | Message shown |
|---|---|---|
| 1 | Report month must not be blank | Report month must not be blank ! |
| 2 | Report month must be a real calendar month in YYYYMM form | Report month must be in YYYYMM format. |
| 3 | Report month must be within the allowed year range | Message supplied by the year-range utility (DAT506) |
| 4 | Report month must not be later than the system month | Report month must be <= system month. |
| 5 | At least one report must be marked X | At least one report must be selected. |
| 6 | An entered school must exist in the school master | School selected does not exist. |
| 7 | The user must be authorised for the entered school | You are not authorised to access this school. |
| 8 | Run-at date, when given, must be a valid date | Invalid Run at Date entered. |
| 9 | Run-at date must not be earlier than the current date | Run at Date cannot be before Current Date. |
| 10 | Run-at time is required when a date is given | Run at Time can only be 0 if the Run at Date is blank. |
| 11 | Run-at time must be a valid time in HH:MM:SS form | Invalid Run at Time entered. |
| 12 | When the run-at date is today, the run-at time must be later than the current system time | Invalid Run at Time entered. |

## 11. Business Objects

| Business object | Contents | Where it lives |
|---|---|---|
| Selection parameters | Report month, report mark 1, report mark 2, scope flag, run-at date, run-at time, accept/cancel code | Screen (SCRN1); passed from SPM019 to SPM019CL as parameters |
| School scope | School number(s) selected | WRKDLC temporary member (store field) |
| Job submission parameters | Report month (char), report marks, scope flag, work file member name | SPM019CL to SBMJOB SPM020JQ |
| System date context | System century, system date, screen date, system year-month | SPM019 INIT subprogram (DATGET/DATCHG/DATE10/DAT507) |

## 12. Database Analysis

### 12.1 Selection and reference files

| File | Access in SPM019 | Use |
|---|---|---|
| SPM019FM | WORKSTN | Selection screen (SCRN1) |
| MENUCTL | IF, opened/closed once | Title and three description strings (record 1) |
| MENUPRF | IF, K | Chain by user ID; create user record if missing |
| TBLSTR | IF, K | Chain by school number (existence check, name lookup) |
| WRKDLC | UF, K, A | Chain/write the selected school number (store field) |
| SCHUAL | file spec disabled (column 7 *) | Not opened by SPM019; used inside SGM527 |

### 12.2 Work file WRKDLC

Temporary member per run (name from MBRGET, added by ADDMBR, override released at the end
of the controller). Only the store field is used by this module; the staged definition
(additional department and charge fields, key store + department) is shared with other
modules.

### 12.3 ERD Diagram

The full entity relationship model for this module (entity overview, entity definitions,
relationships, design notes) is embedded in section 9A.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o| SCHOOL_STATUS : "has status in"
    USER_SCHOOL_AUTHORIZATION }o--|| SCHOOL_MASTER : "grants access to"
    SALES_TEAM_STAFF }o--o{ SCHOOL_MASTER : "chain authority covers"
    USER_MENU_PREFERENCE ||--o{ USER_SCHOOL_AUTHORIZATION : "identifies user in"
    SCHOOL_MASTER ||--o{ SELECTION_WORK_FILE : "schools copied into"
    SELECTION_WORK_FILE ||--|| BATCH_REPORT_JOB : "supplies school list to"
    MENU_CONTROL ||--|| SELECTION_SCREEN : "titles"
```

## 13. Data Flow

1. Menu -> SPM019CL: start.
2. MBRGET -> SPM019CL: work file member name; ADDMBR/OVRDBF: WRKDLC usable under that
   member.
3. SPM019CL -> SPM019: 7 parameters (month, marks, scope flag, run date, run time, cancel
   code by reference).
4. SPM019 <- MENUCTL (title), <- MENUPRF (user record), <- TBLSTR (school check), <-
   SGM527 (authorisation result), <- SST632 (multi-select result and work file contents),
   <- date utilities (validation results), <- SPM019FM (user input), -> WRKDLC (scope).
5. SPM019 -> SPM019CL: accept/cancel code plus the selected parameters.
6. SPM019CL <- MENU16 (job queue alias for option 8228); -> SBMJOB SPM020JQ (report month,
   marks, scope flag, work file member name; optional SCDDATE/SCDTIME); <- MSGJOBQ
   (confirmation text).
7. SPM020JQ (batch, not staged): reads the WRKDLC member and produces the listing --
   Unable to determine from source code.

## 14. User Interface Analysis

### 14.1 SCRN1 (SPM019FM) -- selection screen

| Screen item | Business meaning | Entry | Notes |
|---|---|---|---|
| Title (line 2) | "School Administration Listing" | display | from MENUCTL |
| Date / Time (lines 1-2, right) | Current system date (DD/MM/YYYY) and time | display | set by INIT (DATE10/TIME) |
| School number | School (store) number | 3 numeric, 0 decimals, input | Blank = all authorised schools; write-protected in multi-select mode |
| School name display | Name of the entered school, or the scope text | 40 alpha, display | "(Blank = all authorised schools)" or "Multi-selected" |
| Year / Month | Report month | 6 numeric, 0 decimals, input | YYYYMM |
| Report 1 mark | "1. Details By School, Student #" | 1 alpha, input | X = include |
| Report 2 mark | "2. Summary By School" | 1 alpha, input | X = include |
| Run at Date | Scheduled run date | 8 numeric, 0 decimals, input | DD/MM/YYYY; blank = run immediately |
| Run at Time | Scheduled run time | 6 numeric, 0 decimals, input | HH:MM:SS |
| Error message | Validation feedback | 60 alpha, display | single message line |
| Command keys | Cmd 01 Return, Cmd 02 Multi School, Cmd 04 Multi Course Unit, Cmd 07 Accept Selections | -- | Cmd 04 has no handler in the staged program |

### 14.2 Multi-school selection screen (SST632FM, documented from SST632 source)

School list subfile with a selection flag (X), school number, school name and manager name;
Cmd 01 Return (clears any selection), Cmd 02 New search, Cmd 07 Accept.

## 15. Reports

The module requests one or both of: "1. Details By School, Student #" and "2. Summary By
School". Both are produced by the batch program SPM020JQ, which is not staged; report
contents, layout and sort are Unable to determine from source code. No printer file is
staged with this module (any printer file belongs to SPM020JQ).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM020JQ | SPM019CL (SBMJOB) | Batch report job | Not found |
| SST632 | SPM019 (Cmd 02) | Multi-school selection | Available (staged, _SUBPROGRAMS) |
| SGM527 | SPM019 (CHKSTR), SST632 | School access authority check | Available (staged, _SUBPROGRAMS) |
| SGM525 | SPM019 | Date validity for report month | Available (staged, _SUBPROGRAMS) |
| DAT505 | SPM019 | Century/6-digit split of run date | Available (staged, _SUBPROGRAMS) |
| IDATE | SPM019 | Run date validity | Available (staged, _SUBPROGRAMS) |
| DAT506 | SPM019 | Year range checks (report month, run date) | Available (staged, _SUBPROGRAMS) |
| DATCHG | SPM019 | Format conversions (SYS to YMD) | Not found (3-line stub staged) |
| DATGET | SPM019 (INIT) | System date | Not found (3-line stub staged) |
| DATE10 | SPM019 (INIT) | Screen system date with century | Available (CTLSRC) |
| DAT507 | SPM019 | Date format conversions (report month, system YM) | Available (CTLSRC) |
| MBRGET | SPM019CL | Work file member name | Available (staged, _SUBPROGRAMS) |
| ADDMBR | SPM019CL | Add work file member | Available (staged, _SUBPROGRAMS) |
| ZAPMBR | SPM019CL (cancel) | Remove work file member | Available (staged, _SUBPROGRAMS) |
| MENU16 | SPM019CL | Option 8228 job queue alias | Available (staged, SST930 folder) |
| MSGJOBQ | SPM019CL | Job queue confirmation message | Available (staged, _SUBPROGRAMS) |

### 16.2 Display Files

| File | Availability |
|---|---|
| SPM019FM | Available (staged in module folder) |
| SST632FM | Available (staged with SST632) |

## 17. Error Handling

- All user errors are on-screen: a single message line plus pick-cursor highlighting of the
  rejected field (school, month, report marks, run date, run time).
- There are no escape/abnormal-exit paths in the staged source other than Cmd 01 (cancel).
- The commented-out clear-error line (SPM019.RPG line 134) means a shown report-selection
  error is not cleared when the user corrects the marks; it stays until the next error or
  screen close.
- The year-range failures (DAT506) carry their own message text, which the program copies
  into the error line (for the run date) or displays via the utility-filled field (for the
  report month).

## 18. Security

- The controller performs NO authentication program call (no SGM580, no GETUSR). Deviation
  from the SGM580 pattern; access to the menu is enforced by the calling menu and IBM i
  object authority (flagged as a deviation).
- School-level authorisation: SGM527 for a single entered school (error text 02 on
  failure); SST632 pre-filters the multi-select list with SGM527. SGM527 grants via a
  direct SCHUAL record or via MKTSLP chain authority where the school is active in
  TBLSTX.
- The "all authorised schools" scope relies on the batch job (SPM020JQ) to limit output to
  the user's authorised schools; that enforcement is Unable to determine from source code
  (SPM020JQ not staged).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[SPM019CL controller] --> B[MBRGET]
  A --> C[ADDMBR]
  A --> D[SPM019 selection program]
  A --> E[MENU16 option 8228]
  A --> F[SBMJOB SPM020JQ batch job]
  A --> G[MSGJOBQ]
  A --> H[ZAPMBR cancel path]
  D --> I[SST632 multi school, Cmd 02]
  D --> J[SGM527 school authorisation]
  D --> K[SGM525 month validity]
  D --> L[DAT505 / IDATE / DAT506 / DATCHG run date validation]
  D --> M[DATGET / DATE10 / DAT507 system date and month]
  I --> J
  F --> W[WRKDLC work file member]
  D --> W
```

| Level | Program | Caller |
|---|---|---|
| 1 | SPM019CL | Menu S655 |
| 2 | SPM019 | SPM019CL |
| 2 | MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR | SPM019CL |
| 2 | SPM020JQ (batch) | SPM019CL via SBMJOB (Not found) |
| 3 | SST632 | SPM019 (Cmd 02) |
| 3 | SGM527, SGM525, DAT505, IDATE, DAT506, DATCHG, DATGET, DATE10, DAT507 | SPM019 |
| 4 | SGM527 | SST632 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SPM019CL controller] --> B[SPM019 selection program]
  A --> C[Work file utilities MBRGET ADDMBR ZAPMBR]
  A --> D[Job utilities MENU16 MSGJOBQ]
  B --> E[Display file SPM019FM]
  B --> F[Reference files MENUCTL MENUPRF TBLSTR WRKDLC]
  B --> G[SST632 multi school selection]
  B --> H[SGM527 school authorisation]
  G --> H
  H --> I[SCHUAL staged]
  H --> J[MKTSLP and TBLSTX not staged]
  B --> K[Date utilities DAT505 DAT506 DAT507 DATE10 IDATE SGM525]
  B --> L[Date stubs DATGET DATCHG not found]
```

## 21. Logical Architecture

Two tiers with a shared work file bridge:

- Interactive tier: the controller plus the selection program run in the user's job. The
  selection program is read-only against reference data and update-only against the
  temporary work file.
- Batch tier: SPM020JQ runs as a separate job on the queue from system option 8228,
  immediately or at the scheduled date/time, reading the work file member named in its
  parameters.
- Configuration: job queue via MENU16 option 8228; screen text via MENUCTL; user context
  via MENUPRF.

## 22. Diagram Index

| Figure | Subject | Mermaid source in this document |
|---|---|---|
| Figure 1 | Process Flow | Section 5.2 |
| Figure 2 | Component Dependency | Section 20 |
| Figure 3 | Call Hierarchy | Section 19 |
| Figure 4 | ERD | Section 12.3 (full model in Section 9A) |

## 23. Technical Observations

### 23.1 Code Complexity

SPM019 is 391 lines with one mainline KEEP loop and three subroutines (INIT, CHKSTR,
WRTDTA). Complexity is low to medium; the densest area is the run date/time validation
chain (seven utility calls, SPM019.RPG lines 140-244). The controller is 75 lines of
straight-line CL.

### 23.2 Notable Patterns

- Interactive CLP plus batch SBMJOB hand-off with a work file member (MBRGET/ADDMBR/ZAPMBR)
  -- the same pattern as the batch-print CLP family.
- MENU16 numeric system option (8228) selects the job queue.
- The 12012 change (school authorisation via SGM527 instead of a direct SCHUAL chain) is
  applied consistently across SPM019, SST632 and SGM527.
- Change markers in the staged source (12012, 18023, tlh--, 07046, box characters in the
  sequence area) sit in columns 1-5 with column 7 = space: they mark ACTIVE code, not
  commented-out code. Every commented-out claim in this document was verified against
  column 7 of the staged file.

### 23.3 Missing Documentation

- SPM020JQ (batch report) not staged: report output and scope enforcement unprovable.
- TBLSTX and MKTSLP definitions not staged: field lists unprovable.
- The staged MENUPRF definition does not include the user/school fields the module
  programs write; the live layout is unprovable.

### 23.4 Commented-out / removed code

Verified line by line against column 7 of the staged file (column 7 = * means commented
out; column 7 = space with a spec character means active code):

- SPM019.RPG line 14: "12012F*SCHUAL" -- the SCHUAL file specification is disabled
  (column 7 = *); the 12012 change moved the access check into SGM527.
- SPM019.RPG CHKSTR lines 324-327: the old direct SCHUAL chain, its indicator handling and
  the old ELSE branch are commented out (column 7 = *); replaced by the active SGM527 call
  (lines 318-323, markers 12012 and |, column 7 = space) and error text 02 (lines 328-330,
  markers | and --, column 7 = space).
- SPM019.RPG WRTDTA lines 278-293: the old block that iterated the school master and
  chained SCHUAL to write every authorised store into the work file is commented out
  (C******/C* lines, column 7 = *); replaced by the active single-school write plus scope
  flag (lines 264-276, markers tlh-- and 07046, column 7 = space).
- SPM019.RPG line 134: "MOVE *BLANKS ERROR" is commented out inside the valid-reports
  ELSE branch (column 7 = *), so a shown report-selection error is not cleared on
  correction.
- SPM019CL.CLP line 44: "/* GOTO INTERACT */" -- inert CL comment.
- No line in the staged SPM019.RPG has '-' in column 7; the audit confirms 108 lines with
  '*' in column 7 (all treated as comments above or in the file header area).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM019FM | Selection display file | Available (staged in module folder) |
| MENUCTL | Menu title/descriptions | Available (CTLSRC, staged) |
| MENUPRF | User menu preference | Available (staged); staged definition differs from fields used here |
| TBLSTR | School master | Available (staged, _SUBPROGRAMS) |
| WRKDLC | Selection work file | Available (MMSRC, staged) |
| SCHUAL | User school authorization (via SGM527) | Available (staged, _SUBPROGRAMS) |
| TBLSTX | School status / active flag | Not found |
| MKTSLP | Sales team/staff chain authority | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SPM020JQ | Not found |
| SST632 | Available (staged, _SUBPROGRAMS) |
| SGM527 | Available (staged, _SUBPROGRAMS) |
| SGM525 | Available (staged, _SUBPROGRAMS) |
| DAT505 | Available (staged, _SUBPROGRAMS, CTLSRC) |
| DAT506 | Available (staged, _SUBPROGRAMS, CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| IDATE | Available (staged, _SUBPROGRAMS) |
| DATGET | Not found (3-line stub staged) |
| DATCHG | Not found (3-line stub staged) |
| MBRGET | Available (staged, _SUBPROGRAMS) |
| ADDMBR | Available (staged, _SUBPROGRAMS) |
| ZAPMBR | Available (staged, _SUBPROGRAMS) |
| MENU16 | Available (staged, SST930 folder) |
| MSGJOBQ | Available (staged, _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM019FM | Available (staged in module folder) |
| SST632FM | Available (staged with SST632) |

### A.4 Printer Files

None staged with this module. Any printer file used by the listing belongs to SPM020JQ --
Not found.

### A.5 Summary

- Database files: 8 referenced (6 available, 2 not found).
- Programs: 16 referenced (13 available, 3 not found: SPM020JQ, DATGET, DATCHG).
- Display files: 2 (both available).
- Printer files: 0 staged.

## Appendix B: Source Code Listing

| File | Lines | Staged path |
|---|---|---|
| SPM019CL.CLP | 75 | 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\SPM019CL.CLP |
| SPM019.RPG | 391 | 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\SPM019.RPG |
| SPM019FM.DSPF | 104 | 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\SPM019FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Standard |
|---|---|
| 2.0 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md); S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 9-11; S401_S450_DOC_BUILD_INSTRUCTIONS.md sections 1-8 (shared standard) |

## Appendix D: Program Call Matrix

### SPM019CL.CLP

| Call target | Purpose | Staged |
|---|---|---|
| MBRGET | Next work file member name | Yes (_SUBPROGRAMS) |
| ADDMBR | Add WRKDLC member | Yes (_SUBPROGRAMS) |
| SPM019 | Selection program (this module) | Yes (module folder) |
| MENU16 | Job queue alias, option 8228 | Yes (SST930 folder) |
| SPM020JQ | Submit batch report job (SBMJOB) | No |
| MSGJOBQ | Job queue confirmation message | Yes (_SUBPROGRAMS) |
| ZAPMBR | Remove work file member (cancel path) | Yes (_SUBPROGRAMS) |

### SPM019.RPG

| Call target | Purpose | Staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd 02) | Yes (_SUBPROGRAMS) |
| SGM527 | School access authority check | Yes (_SUBPROGRAMS) |
| DAT507 | Date format conversions | Yes (CTLSRC) |
| SGM525 | Report month date validity | Yes (_SUBPROGRAMS) |
| DAT506 | Year range checks | Yes (_SUBPROGRAMS) |
| DAT505 | Century/6-digit split of run date | Yes (_SUBPROGRAMS) |
| IDATE | Run date validity | Yes (_SUBPROGRAMS) |
| DATCHG | Format conversion (SYS to YMD) | No (3-line stub) |
| DATGET | System date | No (3-line stub) |
| DATE10 | Screen system date with century | Yes (CTLSRC) |
