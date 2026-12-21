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
