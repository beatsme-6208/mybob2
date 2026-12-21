# SST591 -- To Inform Exam Schedule Cancelled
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**To Inform Exam Schedule Cancelled** (menu S619) allows a school administration user to
inform candidates, by SMS, that an exam schedule has been cancelled. The user is shown a
list of exam schedule records for the current month (default), each row showing the exam
date, exam code and name, exam centre, batch number, exam start and end time and the
number of active candidates (approved or shortlisted) for the batch. The user may narrow
the list by exam period (year and month), exam code (typed or resolved via the Cmd 02
exam search) and exam centre; names are filled in automatically and the user's authority
for the centre is checked. The user marks the schedule to be cancelled with 'X' (or opens
a view-only exam batch detail with 'I') and accepts (Cmd 07). The accepted exam batch
number is returned to the controller, which creates the session work files, prepares the
SMS batch through program SST592 and, on success, hands it to the SMS sender program
SST895. If the preparation fails, the user is sent back to the selection screen.

The message wording comes from a fixed SMS template (number 51, per the source header
note); the template handling is applied in SST592, which is not staged ("Unable to
determine from source code." for the message wording and the per-candidate recipient
resolution).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST591CL.CLP | 60 | Controller: auth, work-file setup, call chain, cleanup, re-selection loop |
| SST591.RPG | 387 | Main program: selection screen, validation, exam schedule list build, batch return |
| SST591FM.DSPF | 115 | Display file: SCRN1 (control), SCRN2 (list subfile), SCRN3 (control screen) |

### 1.2 Scope

In scope: the controller call chain, the selection screen, all entry validations, the
exam schedule list build rules (status, period, code, centre, authority, candidate
count), the 'X'/'I' selection handling, the work-file lifecycle, and the hand-off to
SST592 and SST895.
Out of scope / not traceable: the internal behaviour of SST592 (SMS batch preparation),
SST895 (SMS sender), SXM505 (exam code search), SXM542 (exam batch detail view), SGM525
(date validity), DAT506 (year range), SGM527 (authority check internals), MBRGET/
ADDMBR/ADDLFMBR/ZAPMBR (staged stubs only) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST591CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF into a 10-character variable).
2. Calls SGM580 with the exact parameter list:
   `PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)`
   where &ASUSR is the user profile, &MINLVL is initialised to 1 (minimum access
   level), &INNBR is a 5-digit returned internal user number (initialised to 0),
   &USRLVL is a returned 1-digit user level, &PRGNM is the literal 'SST591', &CANCOD
   is a returned 2-character cancel code, &STRNUM is a returned 3-digit school number
   and &SPELVL is a returned 1-digit special level. Failure behaviour: if &CANCOD is
   not 'OK' the controller jumps to ENDALL and ends (ENDPGM); the module never runs.
3. Calls SST591 (the main program) with two parameters: &BATCH (8-digit, the selected
   exam batch number, returned) and &CANCO2 (2-character status, returned). If
   &CANCO2 is not 'OK' (the user returned from the screen), the controller jumps to
   ENDALL and ends without preparing or sending anything.
4. Creates the session work-file members: MBRGET obtains a free member name
   (&MBR1); ADDMBR adds the member to WRKLBL and to WRKFIL; ADDLFMBR adds a logical
   member WRKLBLL1 over WRKLBL; OVRDBF overrides WRKLBL, WRKLBLL1 and WRKFIL to the
   member with SHARE(*YES).
5. Calls SST592 with the selected batch and the message header fields (&MSGSRC 6-char,
   &MSGTYP 3-char, &REFSRC 1-char, &SCH 3-digit school, &MSGTX1 256-char, &MSGTX2
   203-char) plus a returned 2-character status (&CANCO3). If &CANCO3 is not 'OK' the
   controller jumps to END (cleanup) and then back to the SCREEN1 label to let the
   user select again.
6. When &CANCO3 is 'OK', calls SST895 with the message header fields
   (&MSGSRC, &MSGTYP, &SCH, &REFSRC, &MSGTX1, &MSGTX2) so the prepared batch in the
   overridden work files is sent.
7. At END: removes all file overrides (DLTOVR FILE(*ALL)) and zaps the three
   work-file members (ZAPMBR on WRKLBLL1, WRKLBL, WRKFIL), then either loops back to
   SCREEN1 (preparation failure) or falls through to ENDALL.
8. ENDALL: ENDPGM.

### 2.2 SST591 (RPG, main program)

A fixed-format OPM display program (387 lines). Its entry parameter list receives the
8-digit batch number (returned) and the 2-character status (returned; 'OK' on
acceptance, otherwise the command status such as 'KA' for Return).

It:

- reads the menu control record (open, chain, close) and the user's menu user profile
  record by the signed-in user ID (obtain the internal user number; on a missing
  profile a fallback value is loaded);
- loads the system date (DATE10 with century, converted via DAT507) and derives the
  default exam period (current YYYYMM) and the list window (first day of the month,
  and first day plus 30 days);
- builds the exam schedule list (subroutines NEWOPT and LDSFLE, section 3.2);
- runs the single selection screen loop (SCRN1 with the SCRN2 subfile) with all input
  validation (sections 3.1, 6, 10);
- handles 'X' (select) and 'I' (view-only detail via SXM542) on the rows;
- on confirmation with at least one 'X', returns the first selected row's batch number
  together with status 'OK'.

Subroutines: NEWOPT (position the schedule file at the month start, clear and rebuild
the subfile), LDSFLE (load one page of the subfile applying all filters and the
candidate count).

### 2.3 SST591FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Subfile control (SFLCTL of SCRN2, SFLSIZ 12 / SFLPAG 11): title 'SST591', text "SMS To Inform Exam Schedule Cancelled", Date (system date) and Time banners, Exam Period (YYYYMM), Exam Code + Exam Description (display), Exam Centre + centre name (display), error line, column headings. Keys: Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 (Accept); row hints 'X' = select record to send SMS, 'I' = view details |
| SCRN2 | Subfile (KEEP): Sel (1-char, checkbox), exam date (DD/MM display), exam code (yellow), exam description, exam centre short name (pink), batch number, start time (with colon editing), end time (red), candidate count (green) |
| SCRN3 | Control screen written behind the list screen (menu control reference, command hints Cmd 01 / Cmd 02 / Cmd 07, 'I' and 'X' row hints, error line) |

## 3. Functional Specification

### 3.1 Selection Screen (SCRN1 with SCRN2 subfile)

The screen shows the system date and time, the module title text, the exam period
(default: current year and month), the exam code with its name (display), the exam
centre with its name (display), the error line, and the list of exam schedules (12 rows
on screen, 11 per page).

Sequence per screen entry:

1. Cmd 01 (Return): end the program with a non-'OK' status (the command status 'KA');
   nothing is prepared or sent.
2. Cmd 02 (Search Exam): the entered value is passed to the exam search program
   (SXM505), which returns the resolved exam code; if the code resolves, the exam name
   is looked up from the exam master lookup and filled in (and the exam group number
   is retained for the detail view).
3. Exam period validation: the period must not be blank (error 1); the first day of the
   month must be a valid date (SGM525) and within the allowed year range (DAT506),
   otherwise error 2. On a newly entered period the list window is recomputed (first
   day of the month, first day plus 30 days) and the list is rebuilt.
4. Exam code validation: if a code is entered it must exist in the exam master lookup
   (else error 3); when found, the exam name and group number are filled in.
5. Exam centre validation: if a centre is entered it must exist in the school master
   (else error 8); when found, the centre name is filled in. The user's authority for
   the centre is then checked (SGM527); if not authorised, error 9 is shown.
6. If the search fields were newly changed, the list is rebuilt (NEWOPT).
7. If the subfile has no rows, the user stays on the screen (nothing selected).
8. Row selection processing (section 3.3).
9. Confirmation with at least one 'X': the first selected row's batch number is
   returned with status 'OK' (section 3.4).

### 3.2 Exam Schedule List Build (subroutines NEWOPT and LDSFLE)

NEWOPT positions the exam schedule file (SXMSDHL3) at the first day of the selected
month, clears the subfile, and invokes LDSFLE.

LDSFLE reads the exam schedule file sequentially (in date order) and, per schedule:

- skips schedules with status 'C' (cancelled);
- skips schedules whose date is later than the end of the selected period (month start
  plus 30 days);
- skips schedules whose exam does not match the entered exam code (when a code filter
  is set);
- skips schedules whose exam centre does not match the entered centre (when a centre
  filter is set);
- skips schedules at centres the user is not authorised for (SGM527 per row);
- counts the candidates of the schedule's batch: it positions the exam detail file
  (SXMSDD) at the batch and reads the candidate records; each record that is not
  itself cancelled ('C') is looked up in the exam application file (SXMEAP), and the
  candidate is counted only when the application status is 'A' (approved) or 'S'
  (shortlisted);
- writes the row to the subfile (exam date in DD/MM display, exam code and exam name
  from the exam master, centre short name, batch number, start and end times,
  candidate count) only when the candidate count is greater than zero.

The subfile page is advanced until the file position passes the period window or the
page is full; the page position and saved record count are maintained across
rebuilds.

### 3.3 Row Selection Processing ('X' / 'I')

For each subfile row on confirmation:

- a selection value other than 'I', 'X' or blank is cleared from the row and error 6
  ("Please key in X=SELECT and I=VIEW Detail only.") is shown;
- 'I' (view): the row's selection is cleared and the exam batch detail (SXM542) is
  opened for that batch in view-only mode -- the program is called with the batch
  number, its reporting time, the schedule's date window, the exam group number, the
  "cannot select" option and the exam type. The internal content of the detail view is
  "Unable to determine from source code." (SXM542 not staged);
- 'X' (select): the row is counted as selected.

If no row is marked 'X', the user stays on the screen.

### 3.4 Controller Hand-Off

When the first 'X' row is found, the program returns that row's exam batch number
together with status 'OK'. The controller then creates and overrides the session work
file members (section 2.1), calls SST592 with the batch and the message header fields
to prepare the SMS batch (the message wording, template 51 and the per-candidate
recipients are "Unable to determine from source code." -- SST592 not staged), and on
'OK' calls SST895 (SMS sender, not staged) to send the batch. On a non-'OK' result
from SST592 the controller cleans up the work files and returns the user to the
selection screen.

## 4. Logical Application Structure

```
Menu S619
  +-- SST591CL (controller)
      +-- SGM580 ............ school user authority gate (SCH, level 1, SST591)
      +-- SST591 ............ main program (returns batch + status)
      |     +-- DATE10, DAT507 ...... system date / month default
      |     +-- SXM505 .............. exam code search (Cmd 02)
      |     +-- SGM525, DAT506 ...... exam period validity / year range
      |     +-- SGM527 .............. school access authority check (entry + per row)
      |     +-- SXM542 .............. exam batch detail view (row 'I', view-only)
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup (after selection)
      +-- SST592 ............ SMS batch preparation (batch + message header, returns status)
      +-- SST895 ............ SMS sender (only when preparation OK)
      +-- ZAPMBR x3 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(SGM580, 'SCH', minimum level 1, program 'SST591'). Only an authorised user gets the
selection screen. The screen defaults the exam period to the current month and lists
the exam schedules of that month that are not cancelled, within the user's authority
and with at least one approved or shortlisted candidate. The user may change the exam
period, exam code (typed or via the Cmd 02 search) and exam centre; each entry is
validated (period valid and in year range; code exists; centre exists and authorised)
and the list is rebuilt when the filters change. The user marks a row 'X' (or opens
the view-only batch detail with 'I') and confirms. If no row is marked, the user stays
on the screen. On confirmation with at least one 'X', the program returns the first
selected row's batch number with status 'OK'. The controller then creates the session
work-file members, prepares the SMS batch through SST592 and, on 'OK', sends it via
SST895; on a preparation failure it cleans up and sends the user back to the selection
screen. Returning from the screen at any point ends the run with a non-'OK' status and
sends nothing. In all cases the work files are cleaned up (overrides removed, members
zapped) before the run ends or is repeated.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Cmd 01 (Return) pressed | command key | program ends with non-'OK' status; controller ends, nothing sent |
| D3 | Exam period not zero | user entry | error 1, period highlighted, re-enter |
| D4 | Exam period is a valid month (first day of month valid via SGM525) and in year range (DAT506) | SGM525 / DAT506 | error 2, period highlighted, re-enter |
| D5 | Exam code, when entered, exists in the exam master lookup | SGMEXML1 chain | error 3, code highlighted, re-enter |
| D6 | Exam centre, when entered, exists in the school master | TBLSTR chain | error 8, centre highlighted, re-enter |
| D7 | User authorised for the entered exam centre | SGM527 | error 9, centre highlighted, re-enter |
| D8 | Search fields newly changed | change indicator | list rebuilt (NEWOPT) |
| D9 | Subfile has rows | subfile row count | stay on screen (nothing selectable) |
| D10 | Selection value is 'I', 'X' or blank | subfile rows | value cleared, error 6 |
| D11 | Selection is 'I' | subfile row | SXM542 view-only detail for the batch; selection cleared |
| D12 | At least one row marked 'X' | selection count | stay on screen |
| D13 | First 'X' row found | subfile rows | that row's batch number returned with status 'OK' |
| D14 | SST592 preparation returns 'OK' | SST592 status | cleanup, return user to the selection screen |
| D15 | Run finished | controller END | overrides removed, members zapped |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run) |
| Authorising | SGM580 'OK' | Selection screen (current-month list) |
| Selection screen | validation failure (period / code / centre / authority) | Selection screen (error shown, field highlighted) |
| Selection screen | Cmd 01 Return | Ended with non-'OK' (nothing sent) |
| Selection screen | search fields changed | Selection screen (list rebuilt) |
| Selection screen | 'I' on a row | Detail view (view-only, SXM542) back to Selection screen |
| Selection screen | confirm with no 'X' | Selection screen |
| Selection screen | confirm with 'X' | Batch selected (status 'OK', batch returned) |
| Batch selected | controller creates work-file members | Preparing (SST592) |
| Preparing | SST592 not 'OK' | Selection screen (after cleanup) |
| Preparing | SST592 'OK' | Sending (SST895; behaviour: Unable to determine from source code.) |
| Sending | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST591-Business-Rules-Wiki.md`.)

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

## 9. User Stories

(Embedded in full from `SST591-User-Stories.md`.)

| Item | Value |
|---|---|
| Module | S619 -- To Inform Exam Schedule Cancelled |
| Primary Program | SST591 |
| Controller | SST591CL |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |

### Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 | Access and security; clean temporary workspace |
| Epic 2: Finding and Browsing Exam Schedules | US-003, US-004, US-005, US-006, US-007 | Default list, filters, detail view |
| Epic 3: Selecting and Informing | US-008, US-009, US-010 | Selection, acceptance, cancellation |

### Epic 1: Entry, Security and Session Setup

#### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send exam-cancellation SMS.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I am signed in, when the menu option is chosen, then the controller calls the
  school authority check (SGM580, group 'SCH', minimum level 1, program 'SST591').
- Given the check does not return 'OK', when the menu option is chosen, then the
  controller ends immediately and no screen is shown.
- Given the check succeeds, when the program starts, then my internal user number, user
  level and authorised school are available for the authority checks that follow.

Business Rules Covered: BR-001, BR-015.

#### US-002 | Get a clean temporary workspace for every send
As a **school administration user**, I want each accepted run to use its own temporary
work files that are removed afterwards, so that a previous or interrupted run can never
mix data into my SMS batch.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I have selected an exam schedule and accepted, when the controller prepares the
  SMS batch, then a new work-file member is created and the SMS batch list, its logical
  file and the SMS batch text file are overridden to that member with shared access.
- Given the run has finished (sent, failed or cancelled), when the controller cleans up,
  then all overrides are removed and the work-file members are zapped.
- Given a preparation failure, when the controller returns me to the selection screen,
  then the failed run's work-file members are already zapped and the next selection
  starts with a fresh member.

Business Rules Covered: BR-002, BR-014.

### Epic 2: Finding and Browsing Exam Schedules

#### US-003 | See the current month's exam schedules by default
As a **school administration user**, I want the list to show the current month's exam
schedules when I open the module, so that I can immediately see what exams are coming up.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I open the module, when the first screen is shown, then the exam period field
  holds the current year and month.
- Given the first screen is shown, when the list is loaded, then it contains the exam
  schedule records for that month that are not cancelled and that I am authorised for,
  and that still have at least one active candidate (approved or shortlisted).
- Given a row is shown, when I read it, then it shows the exam date, exam code, exam
  name, exam centre (short name), batch number, exam start and end times, and the
  candidate count.

Business Rules Covered: BR-003, BR-008.

#### US-004 | Narrow the list by exam period (year and month)
As a **school administration user**, I want to enter a different year and month, so that
I can inform about an exam schedule in another month.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I enter an exam period, when the screen is confirmed, then the list window is
  recomputed for that month and the list is rebuilt from the first day of the month.
- Given the exam period is blank, when the screen is confirmed, then "Exam Period must
  not be blank." is shown and the exam period field is highlighted.
- Given the exam period is not a valid month or is outside the allowed year range, when
  the screen is confirmed, then "Exam Period not valid, please check." is shown and the
  exam period field is highlighted.

Business Rules Covered: BR-004.

#### US-005 | Narrow the list by exam code, with the exam name filled in
As a **school administration user**, I want to type or search the exam code and see the
exam name appear, so that I target the right exam quickly.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I press Cmd 02 (Search Exam), when I complete the search, then the resolved
  exam code is filled into the exam code field (exam search program SXM505).
- Given an exam code is entered, when the screen is confirmed, then the list shows only
  schedules for that exam.
- Given the exam code does not exist, when the screen is confirmed, then "Exam Code
  does not exist, please check." is shown and the exam code field is highlighted.
- Given the exam code exists, when the screen is confirmed, then the exam name is shown
  next to the code.

Business Rules Covered: BR-005, BR-008.

#### US-006 | Narrow the list by exam centre, with the centre name filled in
As a **school administration user**, I want to enter an exam centre number and see the
centre name appear, so that I can limit the notice to one centre.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given an exam centre number is entered, when the screen is confirmed, then the list
  shows only schedules at that centre and the centre name is displayed next to the
  number.
- Given the exam centre does not exist, when the screen is confirmed, then "Exam centre
  not valid, please check." is shown and the exam centre field is highlighted.
- Given I am not authorised for the entered centre, when the screen is confirmed, then
  "You are not authorised to access this exam centre records." is shown and the exam
  centre field is highlighted.
- Given no centre is entered, when the list is built, then schedules at centres I am not
  authorised for are simply not shown.

Business Rules Covered: BR-006, BR-007, BR-008.

#### US-007 | View the exam batch detail before deciding
As a **school administration user**, I want to open a view-only detail of an exam batch
from the list, so that I can check who is in the batch before informing about a
cancellation.

Priority: P2 | Confidence: Medium

Acceptance criteria:
- Given I key 'I' on a row, when the detail opens, then the exam batch detail (program
  SXM542) is shown for that batch in view-only mode (no changes possible) for the
  schedule's exam date window.
- Given the detail is closed, when I return to the list, then my row's selection is
  cleared and the list is unchanged.
- The internal content and behaviour of the detail view are "Unable to determine from
  source code." (SXM542 not staged).

Business Rules Covered: BR-010.

### Epic 3: Selecting and Informing

#### US-008 | Select the exam schedule to inform and accept
As a **school administration user**, I want to mark the exam schedule to be cancelled
and accept, so that the SMS informing candidates of the cancellation is prepared and
sent.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given a row is marked 'X', when the screen is confirmed, then that row's exam batch
  number is returned to the controller with status 'OK'.
- Given several rows are marked 'X', when the screen is confirmed, then only the first
  selected row's batch is used for the SMS (the rest are ignored).
- Given no row is marked 'X', when the screen is confirmed, then I stay on the screen
  to make a selection.
- Given a value other than 'X', 'I' or blank is keyed in the selection column, when the
  screen is confirmed, then the value is cleared and "Please key in X=SELECT and I=VIEW
  Detail only." is shown.
- Given a batch is returned, when the controller prepares the SMS, then it uses the
  prepared-batch program SST592 and, on success, the SMS sender program SST895; the
  message wording (SMS template 51 per the source header note) and the sending/logging
  behaviour are "Unable to determine from source code." (both programs not staged).

Business Rules Covered: BR-009, BR-011, BR-013.

Notes for Business Owners: the multi-mark limitation (only the first 'X' row is used) is
not signalled on screen; the business should confirm whether this is intended.

#### US-009 | Be re-asked to select when the SMS preparation fails
As a **school administration user**, I want to be sent back to the selection screen if
the SMS preparation fails, so that I can correct my choice instead of losing the run.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I have accepted a batch, when the SMS preparation program (SST592) does not
  return 'OK', then the work-file overrides are removed and the members zapped, and I am
  returned to the selection screen.
- Given I select again after a preparation failure, when I accept a (new) batch, then a
  fresh work-file member is created for the new attempt.
- The failure causes inside SST592 are "Unable to determine from source code." (not
  staged).

Business Rules Covered: BR-014, BR-002.

#### US-010 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken selection cannot be dispatched.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I press Cmd 01 (Return), when the program ends, then it returns a non-'OK'
  status and the controller ends without preparing or sending any SMS.
- Given I leave before accepting, when the run ends, then no work-file member is created
  or left behind.

Business Rules Covered: BR-012.

### Known Gaps and Business Risks (from the User Stories document)

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS preparation program not staged | SST592 (message build, template 51, recipient resolution) is not in the staged source; the actual SMS wording and how recipients are chosen per candidate is "Unable to determine from source code." | US-008, US-009 |
| SMS sender not staged | SST895 sending/logging behaviour is "Unable to determine from source code."; there is no visible on-screen confirmation that the messages were sent. | US-008 |
| Only first selected batch is used | Marking several rows 'X' does not send several batches; only the first selected row is processed and the rest are silently ignored. | US-008 |
| Exam search and detail view not staged | SXM505 (Cmd 02) and SXM542 ('I' detail) are not staged; their screens and behaviour are "Unable to determine from source code." | US-005, US-007 |
| Work-file utilities are stubs only | MBRGET/ADDMBR/ADDLFMBR/ZAPMBR exist only as 3-line staged stubs; their failure modes are "Unable to determine from source code." | US-002, US-009 |
| No batch-size or balance pre-check in staged source | Any such control would sit in SST592/SST895. | US-008 |

## 9A. Embedded ERD (Business View)

(Full content of `SST591-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Schedule | SXMSDHL3 | Schedule (read in date order from the month start) | The exam schedules being listed; source of the selection |
| Exam Detail | SXMSDD | Exam batch number | Candidate records per exam batch; candidate counting |
| Exam Application | SXMEAP | Application number | Application status; only 'A'/'S' candidates are counted |
| Exam Master | SGMEXM | Exam record number | Exam code and exam name shown on list rows |
| Exam Master Lookup | SGMEXML1 | Exam code | Resolves an entered exam code to exam number, name and group number |
| School Master | TBLSTR | School (exam centre) number | Exam centre name and short name; authority check target |
| Menu User Profile | MENUPRF | Signed-in user ID | Internal user number used for all authority checks |
| Menu Control | MENUCTL | Control key | Control record read at start-up |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | As defined by SST592 (not staged) | Session work file with the prepared SMS batch |
| SMS Batch Text | WRKFIL | As defined by SST592 (not staged) | Session work file with the prepared SMS message text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_DETAIL : "has candidate records for"
    EXAM_DETAIL }o--o| EXAM_APPLICATION : "candidate application status"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "exam of"
    EXAM_MASTER_LOOKUP ||--|| EXAM_MASTER : "same exam keyed by code"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "held at centre"
    MENU_USER_PROFILE }o--o{ SCHOOL_MASTER : "authorised for via SGM527"
    EXAM_SCHEDULE ||--o{ SMS_BATCH_LIST : "selected batch prepared into"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    MENU_CONTROL ||--o{ EXAM_SCHEDULE : "session starts from"

    EXAM_SCHEDULE {
        date ExamDate
        string ExamStatus
        string ExamBatchNumber
        string ExamRecordNumber
        string ExamCentreNumber
        time ExamStartTime
        time ExamEndTime
    }
    EXAM_DETAIL {
        string ExamBatchNumber
        string DetailStatus
        string ApplicationNumber
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string ApplicationStatus
    }
    EXAM_MASTER {
        string ExamRecordNumber
        string ExamCode
        string ExamName
    }
    EXAM_MASTER_LOOKUP {
        string ExamCode
        string ExamRecordNumber
        string ExamName
        string GroupNumber
    }
    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
        string SchoolShortName
    }
    MENU_USER_PROFILE {
        string UserId
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
    }
    SMS_BATCH_LIST {
        string LayoutDefinedBySST592
    }
    SMS_BATCH_TEXT {
        string LayoutDefinedBySST592
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule (SXMSDHL3)

| Field | Type | Business meaning |
|---|---|---|
| Exam date (SXSDTE) | Numeric (YYYYMMDD) | Date of the exam schedule; the list is read in this order from the start of the selected month |
| Exam status (SXSSTS) | Char 1 | Schedule status; 'C' (cancelled) rows are skipped |
| Exam batch number (SXSBCH) | Numeric | Batch of the schedule; returned to the controller when the row is selected |
| Exam record number (SXEXMN) | Numeric | Exam the schedule belongs to; matches the entered exam code filter |
| Exam centre number (SXSSTR) | Numeric | School/exam centre the schedule is held at; authority check target |
| Exam start time (SXSSTI) | Time | Exam start time shown on the row |
| Exam end time (SXSETI) | Time | Exam end time shown on the row |

#### 9A.3.2 Exam Detail (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| Exam batch number (SXSBCH) | Numeric | Batch the candidate record belongs to (positioned by the schedule's batch) |
| Detail status (SXDSTS) | Char 1 | Candidate record status; 'C' (cancelled) records are not counted |
| Application number (SXDAP#) | Numeric | The candidate's exam application (links to EXAM_APPLICATION) |

#### 9A.3.3 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| Application number (SXDAP#) | Numeric | Exam application (key) |
| Application status (SXESTS) | Char 1 | Only 'A' (approved) and 'S' (shortlisted) are counted as active candidates |

#### 9A.3.4 Exam Master (SGMEXM)

| Field | Type | Business meaning |
|---|---|---|
| Exam record number (SXEXMN) | Numeric | Exam (key) |
| Exam code (SXMSNM) | Char | Exam code shown on the row |
| Exam name (SXMNAM) | Char | Exam name shown on the row |

#### 9A.3.5 Exam Master Lookup (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| Exam code | Char | Entered exam code (key of the lookup) |
| Exam record number (SXMNUM) | Numeric | Resolved exam number (used as the list filter) |
| Exam name (SXMNAM) | Char | Exam name filled in on the entry fields |
| Group number (SGBNUM) | Numeric | Exam group number (passed to the detail view) |

#### 9A.3.6 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number (WXSSTR) | Numeric | Exam centre (key) |
| School name (STRNAM) | Char | Centre name filled in on the entry fields |
| School short name (STSHRT) | Char | Centre short name shown on list rows |

#### 9A.3.7 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | Char | Signed-in user ID (key; from the user profile) |
| Internal user number (INUSR#) | Numeric | Used in every SGM527 authority check; a fallback value is loaded when no profile record exists (exact value: Unable to determine from source code.) |

#### 9A.3.8 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key); opened, chained and closed at start-up |

#### 9A.3.9 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| (layout as defined by SST592) | -- | Per-session work file holding the prepared SMS batch for the selected exam batch; SST592 is not staged, so the record layout is "Unable to determine from source code." |

#### 9A.3.10 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| (layout as defined by SST592) | -- | Per-session work file holding the prepared SMS message text for the selected exam batch; SST592 is not staged, so the record layout is "Unable to determine from source code." |

### 9A.4 Relationship Descriptions

- **EXAM_SCHEDULE -- EXAM_DETAIL:** an exam schedule's batch has one or more candidate
  records; the module reads them (in batch order) to count active candidates and
  decides whether the schedule is shown at all.
- **EXAM_DETAIL -- EXAM_APPLICATION:** each non-cancelled candidate record references an
  exam application; the candidate counts only when the application status is 'A'
  (approved) or 'S' (shortlisted).
- **EXAM_SCHEDULE -- EXAM_MASTER:** each schedule row resolves its exam record number to
  the exam code and exam name displayed on the row.
- **EXAM_MASTER_LOOKUP -- EXAM_MASTER:** the lookup file is the exam master keyed by
  exam code; it resolves the code entered (or returned by the Cmd 02 search) to the exam
  record number, name and group number.
- **EXAM_SCHEDULE -- SCHOOL_MASTER:** each schedule is held at an exam centre; the
  centre's name/short name is displayed, and the user must be authorised for the centre
  (SGM527) or the row is omitted.
- **MENU_USER_PROFILE -- SCHOOL_MASTER:** the user's internal number (from the menu user
  profile) is checked against each exam centre via SGM527, both at entry time and per
  list row.
- **EXAM_SCHEDULE -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** when a row is selected and
  accepted, the selected exam batch is prepared into the two session work files by
  SST592 (not staged); the controller hands them to the SMS sender SST895 and then
  removes and zaps the members.

### 9A.5 Key Design Notes

- The module is read-only against all master files. The only writes in the whole run
  are performed by SST592 (not staged) into the two session work files.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The exam schedule list shown on screen is a derived, in-session subfile (display file
  SCRN2), not a stored entity.
- The candidate count on each row is computed at display time by walking the exam detail
  records of the batch and checking each application status; it is not stored.
- The work-file entities (SMS_BATCH_LIST / SMS_BATCH_TEXT) exist only for the duration
  of one accepted run; their member is created, overridden with shared access, used by
  SST592/SST895, and zapped again by the controller.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Exam period (YYYYMM) must not be blank | 1 |
| V02 | Exam period must be a valid month (first day of month valid via SGM525) and within the allowed year range (DAT506) | 2 |
| V03 | Exam code, when entered, must exist in the exam master lookup | 3 |
| V04 | Exam centre, when entered, must exist in the school master | 8 |
| V05 | User must be authorised for the exam centre (entry check via SGM527; per-row check omits the row) | 9 / row omitted |
| V06 | Selection column accepts only 'X', 'I' or blank; other values cleared | 6 |

Error texts 4 ("Reporting Time must not be blank."), 5 ("Reporting Time must not be
>= 60 minutes.") and 7 ("No Records available for select, please check.") are defined
in the staged source but no code path in the staged SST591.RPG sets them.

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Exam schedule selection | Selection screen | Exam period + exam code + exam centre filters |
| Selected exam batch | Returned to controller | Batch number + status 'OK' |
| Candidate count | In-session (per row) | Number of approved/shortlisted candidates per batch |
| Message header fields | Controller | Message source/type/reference/school and two text fields passed to SST592/SST895 |
| SMS batch | WRKLBL (WRKLBLL1) + WRKFIL | Prepared batch and message text handed to SST895 (content: Unable to determine from source code.) |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST591FM | Display | read/write | SCRN1 control, SCRN2 subfile, SCRN3 control screen |
| MENUCTL | Disk | read (open, chain, close) | Control record at start-up |
| MENUPRF | Disk | read (chain by user ID) | Internal user number (with fallback) |
| SXMSDHL3 | Disk | read (position at month start, sequential read) | Exam schedule list source |
| SXMSDD | Disk | read (position by batch, read) | Candidate records per batch |
| SXMEAP | Disk | read (chain by application number) | Application status (candidate count) |
| SGMEXML1 | Disk | read (chain by exam code) | Exam lookup (number, name, group number) |
| SGMEXM | Disk | read (chain by exam record number) | Exam code and name for list rows |
| TBLSTR | Disk | read (chain by school number) | Centre name and short name |
| WRKLBL / WRKLBLL1 | Disk | overridden per session (SHARE *YES); updated by SST592 (not staged) | SMS batch list |
| WRKFIL | Disk | overridden per session (SHARE *YES); updated by SST592 (not staged) | SMS batch text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the exam period (YYYYMM), the exam code (typed or via Cmd 02
   search, SXM505) and the exam centre on the selection screen; 'X'/'I' on list rows.
2. **Derivation:** system date via DATE10/DAT507 -> default period and month window;
   exam master lookup -> exam number, name, group number; school master -> centre name
   and short name.
3. **Validation:** period (SGM525/DAT506), exam code (SGMEXML1), centre (TBLSTR +
   SGM527), selection values (X/I/blank).
4. **List build:** SXMSDHL3 (schedules) -> filters (status, period, code, centre,
   authority via SGM527) -> SXMSDD (candidates per batch) -> SXMEAP (application
   status A/S) -> candidate count -> SCRN2 subfile rows.
5. **Output:** first selected batch number + status 'OK' -> controller -> work-file
   member setup -> SST592 (batch preparation; content "Unable to determine from source
   code.") -> SST895 (SMS send; behaviour "Unable to determine from source code.") ->
   work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN2 -- Selection screen (green-screen title: 'SST591 SMS To Inform
Exam Schedule Cancelled')

| Field (business) | Behaviour |
|---|---|
| Title / banner | 'SST591' and the text "SMS To Inform Exam Schedule Cancelled" |
| Date / Time banner | System date and time (display only) |
| Exam Period (YYYYMM) | Editable; defaults to the current year and month; highlighted on error 1/2 |
| Exam Code | Editable; Cmd 02 search (SXM505); highlighted on error 3 |
| Exam Description | Display; filled from the exam master lookup when the code is found |
| Exam Centre | Editable (3-digit number); highlighted on error 8/9 |
| Centre name | Display; filled from the school master when the centre is found |
| List rows (subfile, 12 on screen / 11 per page) | Sel (X/I/blank checkbox), exam date (DD/MM), exam code, exam description, centre short name, batch number, start time, end time, candidate count |
| Error line | Validation messages (section 10) |
| Keys | Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept; row hints 'X' select to send SMS, 'I' view details |

### 14.2 SCRN3 -- Control screen

Written behind the list screen; shows the menu control reference, the command hints
(Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept) and the 'I'/'X' row hints, and the
error line.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST591CL | School user authority check ('SCH', level 1, PRGNM 'SST591') | Available |
| 2 | SST591 | SST591CL | Main program (returns batch + status) | Available (staged) |
| 3 | MBRGET | SST591CL | Free work-file member name | Not found (staged stub only) |
| 4 | ADDMBR | SST591CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 5 | ADDLFMBR | SST591CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 6 | SST592 | SST591CL | SMS batch preparation (batch + message header, returns status) | Not found |
| 7 | SST895 | SST591CL | SMS sender (only when preparation status 'OK') | Not found |
| 8 | ZAPMBR | SST591CL | Zap work-file members | Not found (staged stub only) |
| 9 | DATE10 | SST591 | System date (with century) | Available (CTLSRC) |
| 10 | DAT507 | SST591 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| 11 | SXM505 | SST591 | Exam code search (Cmd 02) | Not found |
| 12 | SGM525 | SST591 | Validity check for the first day of the exam period | Not found |
| 13 | DAT506 | SST591 | Year-range validation for the exam period | Not found |
| 14 | SGM527 | SST591 | User school access authority check (entry + per row) | Available |
| 15 | SXM542 | SST591 | View-only exam batch detail (row 'I') | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST591FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 | SST591 |

## 17. Error Handling

- All validation failures raise a numbered message (1-9, listed in section 10) on the
  error line, highlight the offending field, and return the user to the selection
  screen (GOTO START); no data is lost on re-entry.
- Cmd 01 (Return) ends the program with a non-'OK' status; the controller treats any
  non-'OK' status as "do not prepare, do not send" (it ends without creating work-file
  members).
- A non-'OK' result from SST592 is handled as a recoverable failure: cleanup plus
  return to the selection screen (the run does not end).
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR); their failure modes are "Unable to determine from
  source code." (staged stubs only).
- The empty-list condition (no qualifying schedules) is handled by keeping the user on
  the screen rather than raising an error (error 7 is defined but not set by any staged
  code path).

## 18. Security

- Entry gate: SGM580 called by the controller with group 'SCH', the signed-in user
  profile, minimum level 1 (MINLVL initialised to 1), and PRGNM 'SST591' (the
  controller's own program name; no program-name mismatch). The returned values include
  the internal user number (5-digit), user level (1-digit), cancel code (2-char),
  authorised school (3-digit) and special level (1-digit). A non-'OK' cancel code ends
  the controller at once (ENDALL) and the module never runs.
- School scope: SGM527 cross-school check at entry time (unauthorised centre -> error
  9) and per list row (unauthorised rows silently omitted).
- No user-identifiable authorisation is embedded anywhere in the staged screen
  definitions; access is otherwise enforced by the calling menu and IBM i object
  authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S619 To Inform Exam Schedule Cancelled] --> L2[Level 2: SST591CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SST591 main program]
    L2 --> L3c[MBRGET member name]
    L2 --> L3d[ADDMBR work members]
    L2 --> L3e[ADDLFMBR logical member]
    L2 --> L3f[SST592 SMS batch preparation]
    L2 --> L3g[SST895 SMS sender, on OK only]
    L2 --> L3h[ZAPMBR cleanup]
    L3b --> L4a[DATE10 system date]
    L3b --> L4b[DAT507 date convert]
    L3b --> L4c[SXM505 exam code search]
    L3b --> L4d[SGM525 period validity]
    L3b --> L4e[DAT506 year range]
    L3b --> L4f[SGM527 school authority]
    L3b --> L4g[SXM542 batch detail view]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S619 | 1 |
| 2 | SST591CL | 1 |
| 3 | SGM580, SST591, MBRGET, ADDMBR, ADDLFMBR, SST592, SST895, ZAPMBR | 8 |
| 4 | DATE10, DAT507, SXM505, SGM525, DAT506, SGM527, SXM542 | 7 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S619] --> CLP[SST591CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST591 main program]
    CLP --> A5[SST592 SMS batch preparation]
    CLP --> A6[SST895 SMS sender]
    CLP --> A7[ZAPMBR]
    P --> B1[SXM505 exam search]
    P --> B2[SGM527 school authority]
    P --> B3[SGM525 period validity]
    P --> B4[DAT506 year range]
    P --> B5[DATE10 system date]
    P --> B6[DAT507 date convert]
    P --> B7[SXM542 batch detail view]
    P --> F1[SST591FM display file]
    P --> F2[SXMSDHL3 exam schedules]
    P --> F3[SXMSDD exam detail]
    P --> F4[SXMEAP exam applications]
    P --> F5[SGMEXM / SGMEXML1 exam master]
    P --> F6[TBLSTR school master]
    P --> F7[MENUPRF user profile]
    P --> F8[MENUCTL menu control]
    A5 --> F9[work files WRKLBL, WRKLBLL1, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 control with the SCRN2 subfile, 12 rows
  on screen / 11 per page; SCRN3 control screen behind the list).
- **Business logic:** single OPM RPG program (SST591) implementing validation, list
  build, candidate counting and selection handling.
- **Control/orchestration:** OPM CL controller (SST591CL) owning authorisation, the
  session work-file lifecycle (created only after a selection), the hand-off to SST592
  and SST895, and the re-selection loop on a preparation failure.
- **Data:** read-only master data (exam schedules, exam detail, exam applications, exam
  master, school master, user profile, menu control) plus the two session work files as
  the hand-off payload (content prepared by SST592, not staged).
- **External:** SMS preparation by SST592 and SMS delivery by SST895 (both not staged;
  "Unable to determine from source code.").

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 387-line fixed-format OPM RPG with one main screen loop (GOTO/TAG based, START/END
  tags) and two subroutines (NEWOPT, LDSFLE); control flow is tag-based.
- The list build (LDSFLE) interleaves schedule filtering, per-row authority checks and
  the per-batch candidate count (nested SETLL/READ/CHAIN) in a single pass with
  multiple indicators.
- The controller adds a re-selection loop (SCREEN1 label) that is not present in the
  sibling class-cancel controller (SST896CL): a failed SMS preparation returns the user
  to the screen instead of ending the run.

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/ADDLFMBR/OVRDBF...ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family; here
  the members are created after the selection (not before the screen).
- Hardcoded SMS template number 51 per the source header note; the template handling
  itself lives in SST592 (not staged).
- Indicator-driven field highlighting for the three entry fields (exam period, exam
  code, exam centre) on validation failure.
- Per-row silent omission of unauthorised centres (no count or indication shown to the
  user).
- Candidate count derived at display time (approved 'A' / shortlisted 'S' applications
  only), with zero-candidate batches excluded from the list.

### 23.3 Missing Documentation

- SST592, SST895, SXM505, SXM542, SGM525, DAT506, SGM527: not staged in this folder --
  interfaces documented from call sites only.
- MBRGET, ADDMBR, ADDLFMBR, ZAPMBR: staged as 3-line stubs only -- behaviour inferred
  from the controller flow.
- The WRKLBL/WRKFIL/WRKLBLL1 record layouts are defined by SST592 (not staged):
  "Unable to determine from source code."
- The internal user number fallback value used when the user has no MENUPRF record is
  not visible in the staged listing: "Unable to determine from source code."

### 23.4 Commented-out / removed code (Modification History)

| Location | Change marker | What was found |
|---|---|---|
| SST591.RPG (whole file) | -- | No column-7 '-' commented-out code lines exist in the staged RPG; nothing was silently removed from the flow |
| SST591.RPG line 2 | -- | Header comment reads "PROGRAM NAME: SST951" (copy from a related program); the form (SST591FM), the controller (SST591CL, PRGNM 'SST591') and the display title confirm this program is SST591 |
| SST591.RPG header line 9 | 24/05/2021 (JANICE TAY) | "NOTE: Hard code message template number 51" -- template number fixed; the template handling is not in the staged SST591.RPG (applied in SST592, not staged) |
| SST591.RPG O-spec lines 382-385 | -- | Error texts 4 and 5 (Reporting Time must not be blank / must not be >= 60 minutes) are defined but not set by any staged code path (preserved for the SXM542 detail-view call parameters or a retired check) |
| SST591.RPG O-spec line 385 | -- | Error text 7 (No Records available for select, please check.) is defined but not set by any staged code path; the empty-list condition instead keeps the user on the screen |
| SST591FM.DSPF | 20210524/20210525 (TAYLH) | Display file timestamps show the screen was revised on 24-25/05/2021, matching the RPG header date; the earlier 1991/2012 DDS headers indicate the form was inherited from an older module |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST591FM | Display file (staged) | Available |
| SXMSDHL3 | Exam schedule (list source) | Available (SCSRC family, read-only use; definition not staged) |
| SXMSDD | Exam detail (candidates per batch) | Available (SCSRC family, read-only use; definition not staged) |
| SXMEAP | Exam application (candidate status) | Available (SCSRC family, read-only use; definition not staged) |
| SGMEXM | Exam master | Available (SCSRC family, read-only use; definition not staged) |
| SGMEXML1 | Exam master lookup by code | Available (SCSRC family, read-only use; definition not staged) |
| TBLSTR | School master | Available |
| MENUPRF | Menu user profile | Available |
| MENUCTL | Menu control | Available (CTLSRC) |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files (layout by SST592) | Available (work files) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| SST591 | Available (staged) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| SST592 | Not found |
| SST895 | Not found |
| ZAPMBR | Not found (staged stub only) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SXM505 | Not found |
| SGM525 | Not found |
| DAT506 | Not found |
| SGM527 | Available |
| SXM542 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST591FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 15 external program calls: 5 Available (SGM580, SST591, DATE10, DAT507, SGM527) and
  10 Not found (MBRGET, ADDMBR, ADDLFMBR, ZAPMBR [staged stubs only], SST592, SST895,
  SXM505, SGM525, DAT506, SXM542).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST591CL.CLP | 60 | 01_SOURCE_FILE/SST591CL_To_Inform_Exam_Schedule_Cancelled/SST591CL.CLP |
| SST591.RPG | 387 | 01_SOURCE_FILE/SST591CL_To_Inform_Exam_Schedule_Cancelled/SST591.RPG |
| SST591FM.DSPF | 115 | 01_SOURCE_FILE/SST591CL_To_Inform_Exam_Schedule_Cancelled/SST591FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST591CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST591') | _SUBPROGRAMS / SCSRC family |
| SST591 | Main program (batch + status returned) | This module folder |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL/WRKFIL members | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST592 | SMS batch preparation (batch + message header, status returned) | Not found |
| SST895 | SMS sender (only when preparation status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | Not found (staged stub only) |

### D.2 SST591 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (with century) | CTLSRC (confirmed available) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SXM505 | Exam code search (Cmd 02) | Not found |
| SGM525 | Exam period month-validity check | Not found |
| DAT506 | Exam period year-range check | Not found |
| SGM527 | School access authority check (entry + per row) | Not found in this folder (shared utility, Available) |
| SXM542 | View-only exam batch detail (row 'I') | Not found |
