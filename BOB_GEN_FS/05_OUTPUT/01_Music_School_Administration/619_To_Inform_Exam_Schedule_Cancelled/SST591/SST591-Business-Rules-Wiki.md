# To Inform Exam Schedule Cancelled
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S619 | Primary Program: SST591 | Controller: SST591CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Inform Exam Schedule
Cancelled** module (menu S619). The module lets a school administration user select exam
schedule record(s) and dispatch an SMS to inform the candidates that the exam schedule has
been cancelled. The user enters an exam period (year and month), and may optionally narrow
the list by exam code and by exam centre, reviews the system-built list of exam schedules
that still have active candidates, marks the schedule to be cancelled, and accepts. The
accepted exam batch is handed to the SMS preparation and sending programs by the
controller.

The content is derived strictly from the staged source:

- `SST591CL.CLP` (controller, 60 lines)
- `SST591.RPG` (main program, 387 lines)
- `SST591FM.DSPF` (display file, 3 record formats: SCRN1 control, SCRN2 subfile, SCRN3)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**To Inform Exam Schedule Cancelled** is an SMS dispatch module of the Music School
Administration System. When an exam schedule is cancelled, the school administration user:

1. Is presented with a list of exam schedule records for the current month (default),
   showing the exam date, exam code and exam name, exam centre, batch number, exam start
   and end time, and the number of active candidates for each schedule.
2. Optionally enters the exam period (year and month, YYYYMM) to re-point the list to
   another month.
3. Optionally enters the exam code (typed or resolved through the exam code search) and
   the exam centre number to narrow the list; names are filled in automatically and the
   user's authority for the centre is checked.
4. Marks the exam schedule row(s) to be cancelled: 'X' selects a row for the SMS, 'I'
   opens a view-only detail of the exam batch.
5. Accepts (Cmd 07). The accepted exam batch number is returned to the controller, which
   prepares the SMS batch and hands it to the SMS sender program.

The message wording comes from a **fixed SMS template (template number 51)** according to
the source header note. The template handling itself is not visible in the staged
SST591.RPG; it is applied in the SMS preparation program (SST592), whose source is not
staged ("Unable to determine from source code." for the message wording and the
per-candidate recipient resolution).

## 2. How to Access This Module

- Menu S619 "To Inform Exam Schedule Cancelled" calls controller program **SST591CL**.
- The controller first runs the standard school-user authorisation check (program SGM580,
  group 'SCH', the signed-in user profile, minimum access level 1, program name
  'SST591'). If the check does not return 'OK', the controller ends without running the
  module.
- The controller then runs program **SST591**, which presents the selection screen,
  performs all validation, builds the exam schedule list, and on acceptance returns
  status 'OK' together with the selected exam batch number.
- After the user selects a batch, the controller creates the temporary work-file members
  (one per session, shared access), calls program **SST592** (SMS batch preparation --
  source not staged) for the selected batch, and, when SST592 returns 'OK', calls program
  **SST895** (SMS sender -- source not staged) to send the messages.
- If SST592 does not return 'OK', the user is sent back to the selection screen to pick
  again. When the run ends, the temporary work-file members are removed.

## 3. User Stories

Full stories with acceptance criteria are in `SST591-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every send
- US-003 | See the current month's exam schedules by default
- US-004 | Narrow the list by exam period (year and month)
- US-005 | Narrow the list by exam code, with the exam name filled in
- US-006 | Narrow the list by exam centre, with the centre name filled in
- US-007 | View the exam batch detail before deciding
- US-008 | Select the exam schedule to inform and accept
- US-009 | Be re-asked to select when the SMS preparation fails
- US-010 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST591'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST591CL.CLP lines 27-31 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM 'SST591';
IF CANCOD NE 'OK' GOTO ENDALL).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller creates a new work-file member for each send (via MBRGET/ADDMBR/ADDLFMBR)
and overrides the two work files (SMS batch list, SMS batch text -- the logical file
over the batch list as well) to that member with shared access. After processing, all
overrides are removed and the three members are zapped, so every session starts clean and
leaves no residue. The workspace is created only after a batch has been selected, not
before the screen is shown.
Source: SST591CL.CLP lines 38-44 (setup) and 53-56 (cleanup, DLTOVR *ALL, ZAPMBR x3).

### BR-003: The Exam List Defaults To The Current Month
On start-up the exam period is initialised to the current year and month (derived from
the system date). The list window is built as the first day of that month plus 30 days
(approximating month end), and the list is loaded from the exam schedule file starting at
the first day of the month.
Source: SST591.RPG lines 48-66 and 73 (DATE10/DAT507; WEXMYM = system month; WEXSTD/WEXEND
window; EXSR NEWOPT before the first screen).

### BR-004: Exam Period Must Be Entered And Must Be Valid
The exam period (year and month) must not be blank; it must represent a valid month
(validated through the date-validity check on the first day of the month) and it must be
within the allowed year range (validated through the year-range check). A failed check
shows the "Exam Period not valid" error and the exam period field is highlighted for
correction. Once a valid period is entered, the list window is recomputed for that month
and the list is rebuilt.
Source: SST591.RPG lines 106-151 (error 1 for blank; SGM525 and DAT506 for error 2;
WEXSTD/WEXEND recomputation).

### BR-005: Exam Code Must Exist When Entered
If an exam code is entered, it must resolve to an exam master record; otherwise the
"Exam Code does not exist" error is shown and the exam code field is highlighted. When
found, the exam name is filled in automatically next to the code. Cmd 02 (Search Exam)
passes the entered value to the exam search program (SXM505), which returns the resolved
exam code; the exam name is then looked up from the exam master lookup and displayed.
Source: SST591.RPG lines 91-102 (SXM505 call; CHAIN SGMEXML1 for the name) and 153-171
(CHAIN SGMEXML1; error 3; name filled in).

### BR-006: Exam Centre Must Exist When Entered
If an exam centre (school) number is entered, it must resolve to a school master record;
otherwise the "Exam centre not valid" error is shown and the exam centre field is
highlighted. When found, the centre name is filled in automatically next to the number.
Source: SST591.RPG lines 173-183 (CHAIN TBLSTR; error 8; name filled in).

### BR-007: The User Must Be Authorised For The Exam Centre
When an exam centre is entered, an explicit school access authority check (program
SGM527) is run for the user against that centre. If the user is not authorised, the error
"You are not authorised to access this exam centre records." is shown and the exam centre
field is highlighted. The same check is applied row by row while the list is being built,
so that schedules at centres the user is not authorised for never appear in the list.
Source: SST591.RPG lines 184-194 (entry-time SGM527; error 9) and 320-328 (per-row
SGM527, row skipped when not authorised).

### BR-008: Only Exam Schedules With Active Candidates Are Listed
The list is built by reading the exam schedule file in date order from the start of the
selected month. A schedule is skipped (not shown) when: its status is 'C' (cancelled); its
date is later than the end of the selected period; an exam code was entered and the
schedule's exam does not match; an exam centre was entered and the schedule's centre does
not match; or the user is not authorised for the schedule's centre. In addition, the
number of candidates is counted for the schedule's batch: for each candidate record in the
exam detail that is not itself cancelled, the candidate's exam application is looked up
and the candidate is counted only when the application status is 'A' (approved) or 'S'
(shortlisted). A schedule whose batch has no such candidate is not shown at all.
Source: SST591.RPG subroutine LDSFLE, lines 288-372 (status, date, code and centre
filters; SETLL/READ SXMSDD; CHAIN SXMEAP; candidate count; row written only when count > 0).

### BR-009: The Selection Column Accepts Only X, I Or Blank
The selection column of the list accepts 'X' (select this schedule for the SMS), 'I'
(view the exam batch detail) or blank. Any other value is cleared from the row and the
"Please key in X=SELECT and I=VIEW Detail only." error is shown.
Source: SST591.RPG lines 223-229 (invalid value cleared; error 6).

### BR-010: I Opens A View-Only Exam Batch Detail
When 'I' is keyed on a row, the exam batch detail is opened (program SXM542) for that
batch in view-only mode (the program is called with the "cannot select" option and the
exam date window of the schedule). The selection on the row is cleared afterwards; no SMS
is prepared from an 'I' entry. The internal behaviour of the detail view is "Unable to
determine from source code." (SXM542 not staged).
Source: SST591.RPG lines 231-244 (OPT set to view-only; SXM542 call with batch, reporting
time, date window, group number and exam type; SEL cleared).

### BR-011: Only The First Selected Row Is Used For The SMS
When the user confirms the screen with one or more rows marked 'X', the program walks the
list and uses the first 'X' row: that row's exam batch number is returned to the
controller together with status 'OK'. If no row is marked 'X', the user stays on the
screen to make a selection. The controller processes one batch per run.
Source: SST591.RPG lines 212-264 (no-selection check NKG; second pass finds the first
SEL='X' row; MOVEL 'OK' WSTS; GOTO END) and SST591CL.CLP lines 34-36 (BATCH and CANCO2
returned to the controller).

### BR-012: Returning From The Screen Ends The Run Without Sending
Cmd 01 (Return) on the screen ends the program with a non-'OK' status; the controller
then ends without preparing or sending any SMS.
Source: SST591.RPG lines 83-87 (Cmd 01: GOTO END with status 'KA') and SST591CL.CLP
lines 35-36 (non-'OK' returned status ends the controller).

### BR-013: The Accepted Batch Is Prepared And Sent By The Controller
After a batch is selected, the controller prepares the SMS batch through program SST592,
passing the selected batch number and the message header fields (message source, message
type, reference type, school, and two message text fields) plus a returned status. Only
when SST592 returns 'OK' does the controller call program SST895 (SMS sender) with the
message header fields, so the prepared batch in the overridden work files is sent. The
message wording (SMS template 51 per the source header note), the per-candidate recipient
resolution and the sending/logging behaviour are "Unable to determine from source code."
(SST592 and SST895 are not staged).
Source: SST591CL.CLP lines 47-51 (SST592 call; IF CANCO3 'OK' CALL SST895); SST591.RPG
header line 9 ("NOTE: Hard code message template number 51").

### BR-014: A Failed SMS Preparation Sends The User Back To The Screen
If SST592 does not return 'OK', the controller still removes the work-file overrides and
zaps the work-file members, and then returns the user to the selection screen to select
again (the run does not end on a preparation failure).
Source: SST591CL.CLP lines 49 (GOTO END on non-'OK'), 53-58 (cleanup, then IF CANCO3 NE
'OK' GOTO SCREEN1).

### BR-015: The User's Menu Profile Is Read At Start-Up
At start-up the program reads the user's menu user profile record (by the signed-in user
ID) to obtain the internal user number used for all authority checks. If the user has no
profile record, a fallback value is loaded for the internal user number; the exact
fallback value is "Unable to determine from source code." (field not visible in the
staged listing). The menu control record is also read and closed at start-up.
Source: SST591.RPG lines 40-46 (OPEN/CHAIN/CLOSE MENUCTL; CHAIN MENUPRF on user ID;
N95 fallback copy to the internal user number).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S619 To Inform Exam Schedule Cancelled] --> B[Controller SST591CL]
    B --> C[SGM580 school user auth, group SCH, level 1, program SST591]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SST591 with empty batch and status]
    E --> F[Load user profile and menu control, set exam period to current month]
    F --> G[Load exam schedule list for the month: active, authorised, with candidates]
    G --> H[Screen: exam period, exam code, exam centre, schedule list]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with non-OK status, nothing sent]
    I -- no --> J{Exam period valid, exam code and centre valid and authorised}
    J -- no --> H
    J -- yes --> L{New search fields entered, rebuild list}
    L -- yes --> G
    L -- no --> M{Row marked X}
    M -- no --> H
    M -- yes --> N[Return first selected batch number with status OK]
    N --> O[Controller creates and overrides per-session work file members]
    O --> P[Call SST592 to prepare the SMS batch for the selected batch]
    P --> Q{SST592 OK}
    Q -- no --> R[Remove overrides, zap members, return to screen]
    R --> E
    Q -- yes --> S[Call SST895 to send the SMS batch]
    S --> T[Remove overrides, zap members, end]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Exam period (YYYYMM) must not be blank | 1 "Exam Period must not be blank." |
| V02 | Exam period must be a valid month (validity of first day of month) and within the allowed year range | 2 "Exam Period not valid, please check." |
| V03 | Exam code, when entered, must exist in the exam master | 3 "Exam Code does not exist, please check." |
| V04 | Exam centre, when entered, must exist in the school master | 8 "Exam centre not valid, please check." |
| V05 | User must be authorised for the exam centre (entry check and per-row list check) | 9 "You are not authorised to access this exam centre records." (entry) / row omitted (list) |
| V06 | Selection column accepts only 'X', 'I' or blank; other values cleared | 6 "Please key in X=SELECT and I=VIEW Detail only." |

Error texts 4 ("Reporting Time must not be blank."), 5 ("Reporting Time must not be
>= 60 minutes.") and 7 ("No Records available for select, please check.") are defined in
the staged source but no code path in the staged SST591.RPG sets them; they are
preserved for a detail-view or retired check (see Known Gaps).

## 7. Data Entities

Business names; physical file names in parentheses:

- Exam Schedule (SXMSDHL3) -- exam date, exam status, exam batch number, exam code, exam
  centre, exam start and end time (primary list source, read in date order)
- Exam Detail (SXMSDD) -- candidate records per exam batch; detail status, candidate
  application number
- Exam Application (SXMEAP) -- application status (only 'A' approved and 'S' shortlisted
  candidates are counted)
- Exam Master (SGMEXM) -- exam code and exam name resolved from the exam record
- Exam Master Lookup (SGMEXML1) -- lookup by exam code: exam number, exam name, group
  number
- School Master (TBLSTR) -- exam centre (school) number, name and short name
- Menu User Profile (MENUPRF) -- signed-in user ID to internal user number
- Menu Control (MENUCTL) -- control record read at start-up
- SMS Batch List (WRKLBL, logical WRKLBLL1) -- session work file holding the prepared SMS
  batch for the selected exam batch
- SMS Batch Text (WRKFIL) -- session work file holding the prepared SMS message text
- Day conversion utilities (via DATE10/DAT507/SGM525/DAT506) -- system date and
  month-validity checks

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST591CL | School user authority check ('SCH', level 1, PRGNM 'SST591') | Available |
| SST591 | SST591CL | Main program (this module); returns selected batch and status | Available (staged) |
| MBRGET | SST591CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST591CL | Add work-file members (WRKLBL, WRKFIL) | Not found (staged stub only) |
| ADDLFMBR | SST591CL | Add logical file member (WRKLBLL1) | Not found (staged stub only) |
| SST592 | SST591CL | SMS batch preparation for the selected exam batch (returns status) | Not found |
| SST895 | SST591CL | SMS sender, called only when the preparation status is 'OK' | Not found |
| ZAPMBR | SST591CL | Remove work-file members after run | Not found (staged stub only) |
| DATE10 | SST591 | Get system date (with century) | Available (CTLSRC) |
| DAT507 | SST591 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SXM505 | SST591 | Exam code search (Cmd 02); resolves the entered value to an exam code | Not found |
| SGM525 | SST591 | Validity check for the first day of the exam period (month check) | Not found |
| DAT506 | SST591 | Year-range validation for the exam period | Not found |
| SGM527 | SST591 | User school access authority check (entry and per-row) | Available |
| SXM542 | SST591 | View-only exam batch detail ('I' on a row) | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| SST591FM | Display (SCRN1 control, SCRN2 subfile, SCRN3 control screen) |
| MENUCTL | Read (menu control record, opened, chained, closed at start-up) |
| MENUPRF | Read (user profile by signed-in user ID; internal user number) |
| SXMSDHL3 | Read (exam schedule list source, read in date order) |
| SXMSDD | Read (candidate records per exam batch) |
| SXMEAP | Read (exam application status per candidate) |
| SGMEXML1 | Read (exam master lookup by exam code) |
| SGMEXM | Read (exam code and exam name for list rows) |
| TBLSTR | Read (exam centre name and short name) |
| WRKLBL (logical WRKLBLL1) | Overridden per session; prepared by SST592 (not staged) |
| WRKFIL | Overridden per session; prepared by SST592 (not staged) |

## 9. Security and Authorization

- Entry authorisation: controller SST591CL calls SGM580 with group 'SCH', the signed-in
  user profile, minimum access level 1, and program name 'SST591'. The returned values
  include the internal user number, user level, the authorised school and special level.
  A non-'OK' cancel code ends the controller at once (ENDALL) and the module never runs.
- School-level checks: program SGM527 is called with the internal user number and the
  exam centre number -- once when the user enters a centre (unauthorised -> error 9) and
  once per schedule row while the list is built (unauthorised rows are silently omitted).
- No user-identifiable authorisation is visible in the staged screen definitions; access
  is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text |
|---|---|
| 1 | Exam Period must not be blank. |
| 2 | Exam Period not valid, please check. |
| 3 | Exam Code does not exist, please check. |
| 4 | Reporting Time must not be blank. (text defined; not set by any staged code path) |
| 5 | Reporting Time must not be >= 60 minutes. (text defined; not set by any staged code path) |
| 6 | Please key in X=SELECT and I=VIEW Detail only. |
| 7 | No Records available for select, please check. (text defined; not set by any staged code path) |
| 8 | Exam centre not valid, please check. |
| 9 | You are not authorised to access this exam centre records. |

## 11. Known Gaps and Business Risks

- **SST592 (SMS batch preparation) is not staged.** The message wording, the use of SMS
  template 51, the per-candidate recipient resolution (mobile numbers) and the content
  written to the work files are "Unable to determine from source code."
- **SST895 (SMS sender) is not staged.** The sending mechanism, logging and failure
  handling are "Unable to determine from source code."
- **SXM505 (exam code search) and SXM542 (exam batch detail view) are not staged.** Their
  screen behaviour is "Unable to determine from source code."; their roles are
  documented from the call sites.
- **SGM525 and DAT506 are not staged.** Their internal validation logic is "Unable to
  determine from source code."; they are used as the month-validity and year-range
  checks for the exam period.
- **MBRGET, ADDMBR, ADDLFMBR and ZAPMBR exist only as 3-line staged stubs** (not
  functional source). Their behaviour is inferred from the controller flow only.
- **Only the first selected row is used.** The user can mark several rows 'X', but the
  program returns only the first selected batch to the controller; the remaining
  selections are ignored. There is no confirmation of this behaviour on screen.
- **Source header name mismatch.** The RPG header comment says "PROGRAM NAME: SST951"
  (a copy from a related program); the form used (SST591FM), the controller (SST591CL,
  PRGNM 'SST591') and the display title confirm this is SST591.
- **Template number 51 is hardcoded** (source header note). The template handling is not
  visible in the staged SST591.RPG (it is applied in SST592, not staged); the message
  wording cannot be changed from this screen.
- **The month window is approximate.** The list end date is computed as the first day of
  the month plus 30 days, which is not the true month end for 31-day months; in practice
  all dates of the selected month are covered, and for shorter months the window simply
  extends past the last day.
- **The internal user number fallback** when the user has no menu user profile record is
  not fully traceable from the staged listing ("Unable to determine from source code.").
- **Commented-out code**: the staged SST591.RPG contains no column-7 '-' commented-out
  code lines; nothing was silently removed from the flow. (The unused error texts 4, 5
  and 7 are noted in the Error Messages section.)

## 12. Considerations for Modernisation

- Make the multi-selection behaviour explicit: either send one SMS per selected batch in
  a single run, or restrict the user to a single selection on screen.
- Make SMS template 51 configurable per message type (and per exam family) instead of a
  hardcoded number applied in a separate preparation program.
- Centralise the work-file member lifecycle (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR) into a
  shared utility with error handling; the controller currently assumes the calls
  succeed.
- Use a true month-end calculation for the exam period window instead of first-day-plus-30.
- Replace the silent row omission for unauthorised centres with an on-screen indication
  when the requested filters return no authorised rows.
- Fix the source header program name (SST951 vs SST591) and either wire up or remove the
  unused error texts (4, 5, 7).
- The "SMS sent" assurance and any logging depend on SST895, which is not in the staged
  source; confirming its behaviour is a prerequisite for any audit claim.
