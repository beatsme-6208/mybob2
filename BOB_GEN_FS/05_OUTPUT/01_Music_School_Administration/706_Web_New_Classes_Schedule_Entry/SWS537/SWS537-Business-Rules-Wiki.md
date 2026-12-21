# Web New Classes Schedule Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Web New Classes Schedule Entry
module (menu S706: controller program SWS537CL, interactive program
SWS537, display file SWS537FM) in plain business language. It is one of
four module documents; the companion documents are the User Stories, the
ERD, and the Complete Functional Specification (which embeds this wiki
in full).

The module is the front door of the web class schedule entry process. An
authorized school user opens a single entry screen showing the current
date and time, an "upload year/month" field (defaulted to the current
month) and a "school / store" field (defaulted to the user's default
school). From this screen the user can:

- Cmd 02 -- search and pick a school/store with the store search popup;
- Cmd 03 -- view the active schedule records for the entered combination;
- Cmd 07 -- accept the combination; the program then checks whether a
  web schedule record already exists for the entered month and school
  and hands over to the existing-schedule screen or the new-schedule
  screen accordingly.

The module itself updates no master data: it validates and routes. The
actual schedule entry is performed by the two called schedule programs
(not staged, see Known Gaps).

This module belongs to the SWS5xx web-schedule family (siblings S705
SWS556 School Web Courses Entry and S708 SWS541 Licencee New Class
Schedule Entry are CLP-wrapped entry programs; S707 SWS564 and S710
SWS580 have no CLP). Only the behaviour of SWS537's own staged source is
documented here.

Source basis: staged members SWS537CL.CLP (31 lines), SWS537.RPG (298
lines), SWS537FM.DSPF (65 lines) in
01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry. The staged
SGM527 sub-program (01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg, 153 lines,
full source) was read to document the school access check; the staged
SGM526 copy is a 3-line placeholder. No live system access was used;
wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers ('06032', '13123', a '|', and the original
header block). A line is a comment only when column 7 is '*' or '-'.
Ground truth verified for SWS537.RPG: 298 lines, 88 comment lines
(column 7 = '*'), 0 commented-out code lines (column 7 = '-'). The
school access check call (SGM527) at lines 165-170 carries '|' change
markers in columns 1-5 but column 7 is blank: it is ACTIVE code, not
comment.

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

The Web New Classes Schedule Entry menu option lets a school user key in
the combination (upload year/month + school/store) that drives the web
class schedule entry. The schedule data is destined for upload to the
school web site; the "upload year/month" is the month the schedule will
be published under.

On start-up the program:

- displays the current date and time on the screen;
- defaults the upload year/month to the current month (from the system
  date, century-inclusive);
- fixes a school-identifier working value to 1 (comment in source:
  "Default to Main School"); this value is part of the schedule lookup
  key and is passed to every called program;
- defaults the school/store to the user's default school: the first
  record with a "default" flag of 'Y' in the user's school access file
  (zero when the user has no such record).

The main screen then loops. Every screen display first clears the
previous error message and the two error-highlight conditions (year/
month and school).

| Program | Type | Purpose |
|---|---|---|
| SWS537CL | CL controller | school-user access check (SGM580); on success pass the user's internal number to the screen program and run it; end on access failure |
| SWS537 | Interactive RPG | the entry screen: defaults, store search, active-records view, validation, and routing of the accepted combination to the existing- or new-schedule program |
| SWS537FM | Display file | the entry screen (record format SCRN1); title "Web New Classes Schedule Entry"; legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = View Active Records, Cmd 07 = Accept |
| SGM526 | Store search (called on Cmd 02) | returns a selected school/store number into the screen. Staged copy is a 3-line placeholder: screen and checks are Unable to determine from source code |
| SWS550 | View active records (called on Cmd 03) | displays the active schedule records. Source not staged: Unable to determine from source code |
| SWS538 | Existing-schedule entry (called on Cmd 07 when a schedule record exists) | maintains the existing web schedule. Source not staged: Unable to determine from source code |
| SWS539 | New-schedule entry (called on Cmd 07 when no schedule record exists) | creates a new web schedule. Source not staged: Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Web New Classes Schedule Entry"
(S No 706) in the Music School Administration menu. Entry is protected
by the standard school-user access check (user group 'SCH', minimum
access level 1, program name 'SWS537'); a user who fails the check
never sees the screen. All subsequent work -- the entry screen, the
store search, the active-records view and the schedule entry screens --
runs in the same interactive job: no batch job is submitted and no
job-queue announcement is made anywhere in the staged source.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 706) | (option number not confirmed from source) | SWS537CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS537-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Web New Classes Schedule Entry Screen | P0 | BR-001, BR-002, BR-003, BR-004, BR-014 |
| US-002 | Pick a School or Store by Search | P0 | BR-005 |
| US-003 | Key In the Upload Year/Month and School | P0 | BR-007, BR-008, BR-010, BR-011, BR-012 |
| US-004 | View the Active Schedule Records | P0 | BR-006 |
| US-005 | Accept and Proceed to the Schedule Entry Screen | P0 | BR-009, BR-013 |
| US-006 | Return Without Saving | P0 | BR-015 |

## 4. Business Rules

### BR-001: Only school users with level-1 access may enter the module

The controller performs the school-user access check with user group
'SCH', minimum access level 1 and program name 'SWS537'. If the check
does not return 'OK', the controller ends immediately and the screen
program is never started.

Source: SWS537CL.CLP lines 4-6, 20-23 (RTVUSRPRF + CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
with &MINLVL=1, &PRGNM='SWS537'; IF &CANCOD *NE 'OK' THEN GOTO END).

### BR-002: The upload year/month defaults to the current month

At start-up the system date (century-inclusive) is fetched and
converted; the first six characters (year and month) become the default
upload year/month on the screen. The on-screen date and time are also
displayed.

Source: SWS537.RPG lines 50-64 (CALL 'DAT508', TIME, CALL 'DAT507'
YMD, Z-ADD OTDATE, MOVEL CURDTE CURYM 60, Z-ADD CURYM SCHPYM).

### BR-003: The school/store defaults to the user's default school

The program scans the user's school access file from the user's
internal number forward and takes the first record whose default flag
is 'Y' as the default school/store number. When no such record exists,
the school field stays at zero and the store name is blanked.

Source: SWS537.RPG lines 185-204 (subroutine DEFSCH: SETLL/READ
SCHUALL1, default flag check, then chain TBLSTR to bring the store
name).

### BR-004: A fixed school identifier of 1 ("Main School") is always part of the lookup and hand-off

A working field for a school identifier is set to 1 at start-up (source
comment: "Default to Main School"). It is never shown on or editable
from the screen, it is part of the schedule lookup key, and it is
passed unchanged to the view, existing- and new-schedule programs.

Source: SWS537.RPG lines 66, 103, 115, 124, 133 (Z-ADD 1; KFLD in the
lookup key list; PARM in the three called-program invocations).

### BR-005: Cmd 02 opens the store search and adopts the result

On Cmd 02 the current school number and store name are cleared, the
store search program is called with the user's internal number, and a
non-zero returned number replaces the school field. The store name is
then brought from the store table.

Source: SWS537.RPG lines 81-93 (subroutine body under indicator KB:
Z-ADD *ZEROS SCHSTR, CALL 'SGM526' PARM user number / returned school
number, IFNE *ZEROS adoption, CHAIN TBLSTR name lookup).

### BR-006: Cmd 03 views the active records after full validation

On Cmd 03 the year/month and school are validated first (BR-007 to
BR-012). When valid, the view program is called with the user's
internal number, the fixed school identifier (1) and the school/store
number only: the upload year/month parameter line is commented out in
the source, so the view receives no month from this screen.

Source: SWS537.RPG lines 97-105 (indicator KC: EXSR VALIDV, CALL
'SWS550' PARM user number / identifier / school; the year/month PARM
line at source line 102 is a column-7 '*' comment).

### BR-007: The upload year/month must not be blank (zero)

A zero upload year/month is rejected with error 01 before any other
check runs. (The error text carried in source reads "Teacher Payment
YYYYMM must not be blank !"; the "Teacher Payment" wording is
copy/paste residue -- see Known Gaps.)

Source: SWS537.RPG lines 209-212 (IF *ZERO: ERR,1 message, highlight
the year/month area, return to screen) and O-section message 01.

### BR-008: The upload year/month must be a real year/month within the permitted year range

The entered year/month is treated as the first day of that month
(day forced to 01). A date-validity check (SGM525) rejects impossible
combinations with error 02; a second check (DAT506) rejects
year/months outside the permitted year range, displaying the range
message supplied by that utility.

Source: SWS537.RPG lines 214-246 (temporary date built as
year/month + day 01; CALL 'SGM525' with validity flag; CALL 'DAT506'
with validity flag and message area).

### BR-009: Past months are blocked unless a still-active schedule record exists

If the entered year/month is earlier than the current month, the
program scans the web schedule data from that month onward and looks
for any record whose schedule write date is later than today. Only when
such a record exists is the past month accepted; otherwise error 09
("Past Month Schedule not allowed to View/Input !") is raised. The scan
runs to the end of the file with no month boundary inside the loop
(see Known Gaps, defect 6).

Source: SWS537.RPG lines 249-256 (IF year/month < current year/month:
EXSR CHKACT; reject when the active-record flag is off) and lines
273-285 (subroutine CHKACT, added per change marker 13123 "Allow mtd if
remove date > sys date").

### BR-010: The school/store must not be blank (zero)

A zero school/store number is rejected with error 06.

Source: SWS537.RPG lines 260-264 (IF school = 0: ERR,6 message,
highlight the school area, return to screen).

### BR-011: The store existence check is driven by the store-table chain

When the school/store number is non-zero, the store table is chained
on that number. As written, a CHAIN HIT raises error 04 ("School/Store
not exist, please check !") and stops processing, while the
not-authorised check (BR-012) runs only when the chain MISSES. This
condition is inverted relative to the message it raises -- flagged as
an anomaly in Known Gaps (defect 2).

Source: SWS537.RPG lines 154-162 (subroutine CHKSTR: CHAIN TBLSTR,
if-chain-hit: ERR,4 message and stop; else: continue to the access
check).

### BR-012: School access authority is checked by SGM527

The school access authority program is called with the user's internal
number and a school number, returning 'Y' (authorised) or 'N'
(not authorised). Authorised clears the school error state; not
authorised raises error 05 ("You are not authorised to access this
school."). As written, the school number passed is the one left in the
user's default-school record by the start-up default lookup, not the
school number currently entered on the screen (see Known Gaps, defect
3). The staged SGM527 source grants 'Y' when the user-school pair is
NOT present in the school-user restriction file, or when the user has
chain ('C') authority in the sales team/staff file and the school is
flagged in the school transaction table.

Source: SWS537.RPG lines 165-175 (CALL 'SGM527' PARM user number /
school number / result; if 'Y' clear error state, else ERR,5 and
stop); SGM527.rpg lines 44-77 (entry parameters; restriction-file
chain; staff-file 'C' authority loop with school-transaction-table
chain).

### BR-013: Accept routes to the existing- or the new-schedule program

On Cmd 07 (Accept) the combination is validated (BR-007 to BR-012),
then the web schedule data file is chained on the key upload
year/month + fixed school identifier (1) + school/store number. When a
record is found, the existing-schedule program is called in "existing"
mode (a mode flag set to 'A' is passed to it). When no record is
found, the new-schedule program is called in "new" mode (the mode flag
is set to 'B' locally but is not passed as a parameter to that
program). After the called program returns, control comes back to the
entry screen.

Source: SWS537.RPG lines 109-136 (second EXSR VALIDV; if Accept not
pressed return to screen; key list of the three key fields; CHAIN
schedule file; found: flag 'A' + CALL 'SWS538' with flag; not found:
flag 'B' + CALL 'SWS539' without flag; GOTO START).

### BR-014: The error message and error highlights are cleared before every screen display

Before each display of the entry screen, the program clears the year/
month and school error-highlight conditions (indicators 21 through 27
via a bulk move) and blanks the error message area, so a stale error
is never shown twice.

Source: SWS537.RPG lines 71-73 (EXFMT SCRN1 followed by MOVEA of
'0000000' over indicators 21-27 and blanking of the error area). Note:
the staged display file contains no condition codes that consume these
highlights (see Known Gaps, defect 10).

### BR-015: The module performs no master-data update itself

The staged screen program contains no write, update, delete or clear
operation on any database file. All schedule data is created or
maintained by the called schedule programs (SWS538 / SWS539, not
staged). Cmd 01 (Return) ends the session immediately.

Source: SWS537.RPG -- no UPDATE/DELET/DELETED/CLEAR operations in the
active code; lines 75 and 140-143 (Cmd 01 / END tag: end program).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Web New Classes Schedule Entry] --> B[Controller: school user access check via SGM580 group SCH level 1 program SWS537]
    B --> C{Access granted}
    C -- not granted --> Z[End of program]
    C -- granted --> D[Start screen program: set defaults]
    D --> E[Upload year-month = current month]
    D --> F[School = user default school, fixed identifier = 1]
    E --> G[Show entry screen, clear previous errors]
    F --> G
    G --> H{Command entered}
    H -- Cmd 01 Return --> Z
    H -- Cmd 02 Search Store --> I[Store search popup, adopt returned school number, show store name]
    I --> G
    H -- Cmd 03 View Active Records --> J[Validate year-month and school]
    J -- validation failed --> G
    J -- validation passed --> K[Call view active records program]
    K --> G
    H -- Cmd 07 Accept --> L[Validate year-month and school]
    L -- validation failed --> G
    L -- validation passed --> M{Schedule record exists for month and school}
    M -- exists --> N[Call existing schedule program, mode A]
    M -- not exists --> O[Call new schedule program, mode B]
    N --> G
    O --> G
```

## 6. Validation Rules

| # | Field / Condition | Rule | Error raised | Message text (as in source) |
|---|---|---|---|---|
| 1 | Upload year/month | Must not be zero | 01 | Teacher Payment YYYYMM must not be blank ! (wording is copy/paste residue) |
| 2 | Upload year/month | Must be a valid calendar year/month (day forced to 01, checked by the date-validity program) | 02 | Year/Month must be in YYYYMM format. |
| 3 | Upload year/month | Must be within the permitted year range (checked by the year-range utility; message supplied by that utility) | (utility message) | Unable to determine from source code (DAT506 not staged) |
| 4 | Upload year/month vs current month | If earlier than the current month, a schedule record with a write date after today must exist from that month onward | 09 | Past Month Schedule not allowed to View/Input ! |
| 5 | School/store | Must not be zero | 06 | School must not be blanks ! |
| 6 | School/store vs store table | As written: a store-table chain HIT raises the not-exist error (inverted condition -- defect 2) | 04 | School/Store not exist, please check ! |
| 7 | User vs school access authority | SGM527 must return 'Y'; as written the check uses the default-school record's number, not the entered school (defect 3) | 05 | You are not authorised to access this school. |

Validation order (subroutine VALIDV, SWS537.RPG lines 208-269):
year/month non-zero -> calendar validity -> year range -> past-month
guard (only when earlier than current month) -> school non-zero ->
store check (existence chain + access authority). Each failure writes
its message to the red error line (row 20 of the screen), sets the
year/month or school highlight condition, and returns to the screen.

## 7. Data Entities

- Web class schedule data (SGMWSD) -- the web schedule records, looked
  up on upload year/month + school identifier + school number; also
  scanned for the past-month active-record guard.
- Store table (TBLSTR) -- store numbers and store names; used for the
  store name display and the existence chain.
- School user access default (SCHUALL1) -- per-user school access
  records with a default flag; used for the default school.
- Screen header control (MENUCTL) -- screen header control records,
  chained with key 1 at start-up (shared control file).
- School user restriction file (SCHUAL) and sales team/staff file
  (MKTSLP) plus school transaction table (TBLSTX) -- used inside the
  staged SGM527 access-authority program (see BR-012).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user access check (called by the CL controller) | Available (CTLSRC) |
| DAT508 | System date with century (on-screen date) | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD at start-up; YMD to DMY in validation) | Available (CTLSRC) |
| SGM526 | Store search popup (Cmd 02); returns a school/store number | Available (_SUBPROGRAMS per README; staged copy is a 3-line placeholder, logic Unable to determine from source code) |
| SGM525 | Date validity check on the entered year/month (day forced to 01) | Not found |
| DAT506 | Permitted year-range check on the entered year/month; supplies its own error message | Not found |
| SGM527 | School access authority check (user number + school number -> Y/N) | Available (_SUBPROGRAMS, full staged source) |
| SWS550 | View active schedule records (Cmd 03) | Not found |
| SWS538 | Existing web schedule entry (Cmd 07, record found; receives a mode flag 'A') | Not found |
| SWS539 | New web schedule entry (Cmd 07, record not found) | Not found |

### Database Files Used

| File | Access | Role | Availability |
|---|---|---|---|
| SWS537FM | Workstation | The entry screen (record format SCRN1) | Available (staged in this module folder) |
| MENUCTL | Disk, keyed | Screen header control, chained with key 1 | Available (CTLSRC) |
| TBLSTR | Disk, keyed | Store table: store name display and existence chain | Available (MMSRC) |
| SCHUALL1 | Disk, keyed | User school access records with default flag; default school lookup | Not found (definition not staged) |
| SGMWSD | Disk, keyed | Web class schedule data: existence lookup, past-month active-record scan | Not found (definition not staged) |

## 9. Security and Authorization

Two levels of authorization are present in the staged source:

1. Entry access (CL controller). The controller retrieves the
   user's profile name, calls the school user access check with
   ('SCH', profile, minimum level 1, internal number returned, user
   level returned, 'SWS537', cancel code, store number returned,
   special level returned). If the cancel code is not 'OK' the
   controller ends; otherwise it calls the screen program with the
   returned internal user number as its single parameter. The program
   name passed to the check is its own name 'SWS537' (no cross-naming
   quirk).
2. School-level access (inside the screen program, on every
   validation). The school access authority program SGM527 is called
   with the user's internal number and a school number; a result other
   than 'Y' stops processing with the "not authorised" message.

There is no batch-job authorization path (no batch job is submitted).
IBM i object authority on the programs and files applies as a baseline.

## 10. Error Messages

The source carries a ten-entry error message table (O-section,
messages 01 to 10).

| No. | Message text (verbatim) | Used by active code |
|---|---|---|
| 01 | Teacher Payment YYYYMM must not be blank ! | Yes (blank year/month) -- wording is copy/paste residue |
| 02 | Year/Month must be in YYYYMM format. | Yes (calendar-invalid year/month) |
| 03 | School not exist, please check ! | No (dead; superseded by 04/06) |
| 04 | School/Store not exist, please check ! | Yes (store-table chain hit -- inverted condition, defect 2) |
| 05 | You are not authorised to access this school. | Yes (access authority 'N') |
| 06 | School must not be blanks ! | Yes (zero school) |
| 07 | Course Unit Code must not be blanks ! | No (dead; residue from another module variant) |
| 08 | Course Unit Code not exist, please check ! | No (dead; residue from another module variant) |
| 09 | Past Month Schedule not allowed to View/Input ! | Yes (past month without active record) |
| 10 | Only Past Upload Yr/Mth records allowed to COPY/VIEW ! | No (dead; residue from another module variant) |

In addition, the year-range utility (DAT506, not staged) writes its own
message text into the error area when the range check fails; that text
is Unable to determine from source code.

## 11. Known Gaps and Business Risks

Defects and anomalies found in the staged source (as found, not
corrected):

1. Copy/paste residue in error 01: the blank year/month message reads
   "Teacher Payment YYYYMM must not be blank !" although this module
   is the class schedule entry; the header description also carries
   the older label "WMT New Classes Schedule Entry".
2. Inverted store existence logic: in CHKSTR a store-table CHAIN HIT
   raises "School/Store not exist" (error 04) and stops, while the
   access-authority check runs only on a chain MISS. As written, a
   store that IS in the table is rejected as not existing, and a store
   that is NOT in the table proceeds to the authority check.
3. Wrong school in the authority check: SGM527 receives the school
   number of the user's default-school record (the value left by the
   start-up default lookup), not the school number entered on the
   screen. The authorization decision can therefore refer to a
   different school than the one being processed.
4. Store name population inverted: the store name is copied from the
   store table only when the chain MISSES (both in the default-school
   lookup and the Cmd 02 search); on a hit the name is blanked. The
   name field therefore tends to show blank or stale values.
5. Cmd 03 view receives no year/month: the parameter line passing the
   upload year/month to the view program is commented out, so the
   "View Active Records" screen is driven by user + identifier +
   school only.
6. Past-month guard scans without month boundary: the active-record
   scan starts at the entered month but reads to the end of the file;
   a future write date on ANY record at or after that month (including
   later months) opens the gate.
7. Dead GOTO START: the accept path contains two consecutive return-to-
   screen operations; the second is unreachable.
8. Wrong subroutine header: the active-record check subroutine carries
   the header comment of the store check ("validates if store number
   entered exist in TBLSTR") -- copy/paste residue.
9. Dead error messages 03, 07, 08 and 10 are defined but never raised
   by the active code.
10. The year/month and school error-highlight conditions are set and
    cleared by the program, but the staged display file contains no
    condition codes that consume them; the visible effect of the
    highlights is Unable to determine from source code. The display
    file's roll-up/roll-down keys are defined but not handled by the
    program.
11. Several working fields used by the active code (date-conversion
    temporaries, the search-program return fields, the year-range
    check message flag, the access result field, the schedule mode
    flag, the fixed school identifier) have no visible declaration in
    the staged I-specs; their definitions come from the unstaged file
    descriptions (SGMWSD, TBLSTR, SCHUALL1) or are not visible in the
    staged copy -- Unable to determine from source code.
12. Commented-out predecessor code: an earlier draft of the school
    check (direct chain to the school user restriction file with its
    own indicator test) is commented out at lines 163-164; the
    restriction file itself is no longer opened by this program (its
    file spec is commented out at line 17) and is now consulted inside
    SGM527. No column-7 '-' commented-out code exists in this file
    (ground truth: 0).

Missing sources (behaviour Unable to determine from source code):
SWS538, SWS539, SWS550 (the three downstream schedule programs), SGM525
(date validity), DAT506 (year range), SGMWSD and SCHUALL1 file
definitions; SGM526 staged copy is a 3-line placeholder.

## 12. Considerations for Modernisation

- Fixed-format OPM RPG with indicator-driven control flow and GOTOs;
  the screen loop and the four command branches would map naturally to
  a modernized menu-driven flow with a single validated transition.
- Four separate date utilities (DAT508, DAT507, SGM525, DAT506) could
  be replaced by native date data types and one calendar check.
- The inverted chain-hit conditions (defects 2 and 4) are a
  maintenance trap for any rewrite: they must be consciously
  re-implemented or corrected in consultation with business.
- The authority check referring to the default school rather than the
  entered school (defect 3) should be a named, tested rule in any
  modernization.
- The family of SWS5xx web-schedule entry screens shares the copy/
  paste residue seen here (error 01 wording, dead messages); a common
  validation service would remove the duplication.
- The 24x80 5250 display (single screen, command fields, protected
  entry fields) would be re-presented in a modern UI; the underlying
  rules BR-001 to BR-015 are the migration baseline.
