# Licencee New Class Schedule Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licencee New Class Schedule Entry
module (menu S708: controller program SWS541CL, interactive program SWS541,
display file SWS541FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the entry screen for the licencee (franchise) variant of the
web new-class schedule entry process. An authorized school user opens the
screen with the current web upload year/month pre-loaded, then keys in the
Franchise ID and the licencee School/Store (either by hand or looked up with
the Cmd 02 store search, which opens the shared franchise school search
program SFC667). Cmd 03 validates the header and opens the schedule viewing
program (SWS550). On Accept (Cmd 07 or plain Enter), the program checks
whether a web class schedule record already exists for that month, franchise
and school in the WMT Class Schedule file: if none exists it hands over to
the add program (SWS542, flag 'A'); if one exists it hands over to the
existing-record program (SWS543, flag 'B'). SWS542, SWS543 and SWS550 are
not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

This module is the "Licencee" variant of the web schedule family; its
non-licencee sibling is menu S706 (Web New Classes Schedule Entry, program
SWS537), which is a separate module and is not documented here. The staged
source of SWS541 carries visible copy/paste residue from that family
(commented-out file declarations and unused error messages); each item is
flagged in Known Gaps.

Source basis: staged members SWS541CL.CLP (31 lines), SWS541.RPG (274 lines),
SWS541FM.DSPF (72 lines) in
01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry, plus the staged
file definitions SGMWSD.pf and SGMWSDL6.lf in
01_SOURCE_FILE\_SUBPROGRAMS and the staged source of the called program
SFC667 (01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry). No live
system access was used; wherever the staged source cannot prove a behaviour,
the statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (30 non-ASCII bytes in total, scattered in the sequence area and
a few in-line columns; each renders as a replacement character). Those
markers are not comment markers; a line is a comment only when column 7 is
'*' or '-'. Ground truth verified for SWS541.RPG: 274 lines, 95 comment
lines (column 7 = '*'), 0 commented-out code lines (column 7 = '-'). Of
these, three are file-declaration lines (the declarations of the BLSTR,
CHUAL and GMCCUL1 files, staged with column 7 = '*'), so those three files
are NOT declared as live in the staged source -- see Known Gaps.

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

The Licencee New Class Schedule Entry menu option is the front door of the
licencee web class schedule entry process. Licencee (franchise) schools
publish their new class schedules on the web: the schedule rows live in the
WMT Class Schedule file, keyed per schedule month, franchise, school, course
unit, schedule date and start time, and each row carries a web publish date
and a web remove date (both added on 28 Sept 2007, per the staged
modification history) that control whether the row is published.

The user is presented with a single entry screen (title "LICENCEE Web New
Classes Schedule-Entry"). The current date and a time area are shown in the
header. The Web Upload Yr/Mth field is pre-loaded with the current
year-month and must be a valid month in YYYYMM format, within the allowed
year range, and not a past month. The Franchise ID (3 digits) must exist in
the franchise master (the franchise description is then shown beside the
field). The School/Store number (3 digits) must exist in the licensee
school master for that franchise (the school description is then shown).
Both can be filled by the Cmd 02 store search, which opens the shared
franchise school search (SFC667, "Licenses/Satellite School Enquiry"
family) and writes the selected franchise ID and school number back into the
screen. Cmd 03 (View Active Records) validates the header and opens the
schedule viewing program SWS550. On Accept the program looks up the web
schedule file by month, franchise and school: no record yet, the add
program SWS542 is opened (flag 'A'); a record exists, the existing-record
program SWS543 is opened (flag 'B').

| Program | Type | Purpose |
|---|---|---|
| SWS541CL | CL controller | access check (SGM580); pass the internal user number to the screen program and run it; end on access failure |
| SWS541 | Interactive RPG | one entry screen: pre-load date and current month; validate month, franchise and school on every pass; Cmd 02 store search (SFC667); Cmd 03 view (SWS550); on accept dispatch to SWS542 (add) or SWS543 (existing record) |
| SWS541FM | Display file | the entry screen (title "LICENCEE Web New Classes Schedule-Entry"); legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = View Active Records, Cmd 07 = Accept |
| SFC667 | Franchise school search (called on Cmd 02) | shared search screen of licensee/satellite schools; returns the selected franchise ID and school number. Source staged (its own folder); documented here only as far as the interface proves |
| SWS550 | Schedule viewing (called on Cmd 03) | view the active schedule for the validated header. Source not staged: behaviour is Unable to determine from source code |
| SWS542 | Add schedule (called on accept when no web schedule record exists) | receives the internal user number, month, franchise, school and flag 'A'. Source not staged: behaviour is Unable to determine from source code |
| SWS543 | Existing-record schedule (called on accept when a web schedule record exists) | receives the internal user number, month, franchise and school. Source not staged: behaviour is Unable to determine from source code |

The staged screen program is read-only with respect to all files: it chains
the menu control, the franchise master, the licensee school master and the
WMT Class Schedule file, and reads the display file. It contains no UPDATE,
INSERT or DELETE. The schedule rows themselves are created or changed by
SWS542/SWS543, which are not staged.

## 2. How to Access This Module

This module is offered as menu option "Licencee New Class Schedule Entry"
(S No 708) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SWS541'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen, the store search, the view
and the dispatch to the add/existing-record programs -- runs in the same
interactive job: no batch job is submitted and no job-queue announcement is
made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 708) | (option number not confirmed from source) | SWS541CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS541-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licencee New Class Schedule Entry Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Set the Web Upload Year and Month | P0 | BR-004, BR-005, BR-006 |
| US-003 | Select the Franchise and the Licencee School | P0 | BR-007, BR-008 |
| US-004 | Search a Licencee School with Cmd 02 | P1 | BR-009 |
| US-005 | View the Active Schedule with Cmd 03 | P1 | BR-010 |
| US-006 | Accept and Open the Add or Existing-Record Schedule Screen | P0 | BR-011, BR-013 |
| US-007 | See Clear Validation Feedback | P0 | BR-004 to BR-008, BR-014 |
| US-008 | Return to the Menu | P0 | BR-012 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SWS541'. If the check does not return OK, the controller ends
immediately: no screen, no schedule work, and no message raised by the
controller itself (the failure presentation is the shared check program's
own). The program name passed to the check matches this module's own
program name -- no cross-naming quirk. The access check's internal user
number is then passed to the screen program, where it is handed on to the
view/add/existing-record programs.

Source: SWS541CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SWS541'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SWS541) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen, the store search, the
view and the dispatch to the add/existing-record programs all run in the
user's own job. There is no SBMJOB and no MSGJOBQ call anywhere in the
staged controller.

Source: SWS541CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SWS541) PARM(&INNBR), then ENDPGM.

### BR-003: The current date, time and the current month are pre-loaded at open

At start the screen program reads the menu control record (a miss does not
stop the run -- the result indicator is never tested; on a hit the two
screen control lines are filled from it by name). It takes the current date
with century for the screen header, computes the current time into a program
field (the screen time area is never filled -- see Known Gaps), converts the
date to year-month-day and pre-loads the Web Upload Yr/Mth field with the
current year-month (YYYYMM). The Franchise ID and the School/Store fields
start at zero (blank).

Source: SWS541.RPG -- CHAIN MENUCTL key 1 (indicator 99 never tested);
CALL 'DAT508' (screen date with century); TIME operation into a program
field; CALL 'DAT507' (DMY to YMD) into the system date; MOVEL of the first
six characters (YYYYMM) into SCHPYM (the Web Upload Yr/Mth screen field);
Z-ADD 0 into FID (Franchise ID) and SCHSTR (School/Store).

### BR-004: The Web Upload Yr/Mth must be a valid month in YYYYMM format

The Web Upload Yr/Mth is mandatory. If it is zero (blank), "Web Upload
Yr/Mth must not be blank !" is shown and the month field is locked. The
value is then treated as the first day of that month and checked as a
calendar month by the shared date-check program SGM525; if that check
rejects the value, "Web Upload Yr/Mth must be in YYYYMM format." is shown
and the month field is locked. (SGM525 is not staged: it is used here as a
flag-returning validity check -- its flag value 'Y' means "reject" in this
context; the program's own definition is Unable to determine from source
code.)

Source: SWS541.RPG -- VALIDV subroutine: SCHPYM IFEQ *ZERO: message 1,
field-lock indicator 21, re-display; otherwise build first-day-of-month
date and CALL 'SGM525' with the date and a 1-character flag; flag = 'Y':
message 2, indicator 21, re-display.

### BR-005: The Web Upload Yr/Mth must be within the allowed year range

After the format check, the month is passed to the shared year-range check
DAT506 together with the screen error line; if DAT506 rejects the value it
writes its own message into the error line and the screen re-displays with
the month field locked. The source comment reads "in valid year range".
DAT506 is not staged: the exact range boundaries and the exact message text
are Unable to determine from source code.

Source: SWS541.RPG -- VALIDV subroutine: MOVEL *BLANKS of the flag, CALL
'DAT506' with the date, the flag and the 60-character error field; flag =
'Y': field-lock indicator 21, re-display (message supplied by DAT506).

### BR-006: Past months are not allowed to view or input

The Web Upload Yr/Mth must not be earlier than the current month: a value
strictly less than the current year-month is rejected with "Past Month
Schedule not allowed to View/Input !" and the month field is locked. The
current month itself is allowed (the test is strictly-less-than). An older,
stricter version of this rule (which would have blocked the current month
too, using a "past-month" flag and message 12 "Only Past Upload Yr/Mth
records allowed to COPY/VIEW !") exists in the staged source only as
commented-out code and is inactive.

Source: SWS541.RPG -- VALIDV subroutine: SCHPYM IFLT CURYM (current
year-month computed at start): message 9, indicator 21, re-display.
Commented-out block (lines 111-116, column 7 = '*'): former IFGE test,
past-month flag and message 12 reference -- inactive.

### BR-007: The Franchise ID must be present and must exist in the franchise master

The Franchise ID is mandatory: if it is zero, "Franchise ID must not be
blank !" is shown and the franchise field is locked. Otherwise the
franchise master is looked up by the Franchise ID; on a miss "Franchise ID
not exist, please check !" is shown and the franchise field is locked; on a
hit the franchise description is shown beside the field.

Source: SWS541.RPG -- VALIDV subroutine: FID IFEQ 0: blank the franchise
name, message 10, indicator 23, re-display; otherwise CHAIN SFCMST by FID
(miss: message 11, indicator 23, re-display; hit: franchise description
field SFFRDS into the screen name field).

### BR-008: The School/Store must be present and must exist in the licensee school master

The School/Store is mandatory: if it is zero, "School must not be blanks !"
is shown and the school field is locked. Otherwise the licensee school
master is looked up by the key (Franchise ID, School/Store number); on a
miss "Licencee School/Store not exist, please check !" is shown and the
school field is locked; on a hit the school description is shown beside the
field. A school that exists under another franchise therefore fails the
check for the franchise that was keyed in.

Source: SWS541.RPG -- VALIDV subroutine: SCHSTR IFEQ 0: message 6,
indicator 22, re-display; otherwise EXSR CHKSTR: key list (FID, SCHSTR),
CHAIN SFCSTR (miss: message 4, indicator 22, re-display; hit: school
description field SFLOCD into the screen name field).

### BR-009: Cmd 02 searches a licencee school through the franchise school search

Cmd 02 (Srch Store) opens the shared franchise school search program
SFC667, passing the Franchise ID and a 30-digit work number. SFC667
displays a searchable list of licensee/satellite schools and returns the
selection: if a school number was selected it is written into the
School/Store field, and the Franchise ID is written back as well. The
program then looks up the licensee school master by (Franchise ID,
School/Store) and, on a hit, shows the school description; on a miss no
error is raised at that point (the store is re-validated on the next pass).
As staged, the DO/ENDDO search block has no GOTO to the screen after the
lookup -- control continues into the common tail (validation and dispatch,
BR-011); whether that fall-through was intended is Unable to determine from
source code (see Known Gaps).

Source: SWS541.RPG -- KB block: key list (FID, SCHSTR); CALL 'SFC667' with
FID and a 30-digit work number (one further parameter, the former franchise
work ID, is commented out); if the returned work number is not zero, copy it
into SCHSTR; blank the school name, CHAIN SFCSTR (hit: school description
into the name field); ENDDO -- no GOTO START inside the block. SFC667
staged source confirms the selection semantics (selected franchise/school
numbers returned to the caller).

### BR-010: Cmd 03 views the active schedule for the validated header

Cmd 03 (View Active Records) first runs the full header validation
(BR-004 to BR-008); only if the header is valid does it open the schedule
viewing program SWS550, passing the internal user number, the Franchise ID
and the School/Store (a former Web Upload Yr/Mth parameter to SWS550 is
commented out in the staged source and inactive). SWS550 is not staged: its
screen and its checks are Unable to determine from source code. As staged,
after SWS550 returns, control continues into the common tail (BR-011);
whether that fall-through was intended is Unable to determine from source
code.

Source: SWS541.RPG -- KC block: EXSR VALIDV; CALL 'SWS550' PARM INNUMB,
PARM FID, PARM SCHSTR (PARM SCHPYM commented out, line 120); ENDDO -- no
GOTO START inside the block.

### BR-011: Accept dispatches to the add program when no web schedule record exists, and to the existing-record program when one does

On Accept (Cmd 07, or plain Enter) the full header validation runs first
(BR-004 to BR-008). If valid, the WMT Class Schedule file is looked up by
the key prefix (Web Upload Yr/Mth, Franchise ID, School/Store). If no
schedule row exists for that combination, the flag 'A' is set and the add
program SWS542 is opened with the internal user number, the month, the
franchise, the school and the flag. If at least one row exists, the flag
'B' is set and the existing-record program SWS543 is opened with the
internal user number, the month, the franchise and the school. After either
program returns, the entry screen is re-displayed. The meaning of the 'A'/'B'
flag values and the screens of SWS542/SWS543 themselves are Unable to
determine from source code (both programs are not staged); the dispatch
condition (record absent versus present in SGMWSD) is provable from the
staged source.

Source: SWS541.RPG -- common tail after the command-key blocks: EXSR
VALIDV; if no error indicator is set, key list (SCHPYM, FID, SCHSTR) and
CHAIN SGMWSD; not-found indicator on: flag 'A', CALL 'SWS542' with INNUMB,
SCHPYM, FID, SCHSTR, FLAG; found: flag 'B', CALL 'SWS543' with INNUMB,
SCHPYM, FID, SCHSTR; GOTO START (re-display).

### BR-012: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return) ends the module on the first pass it is pressed: the
program sets the return flag and no validation, lookup or dispatch takes
place.

Source: SWS541.RPG -- KA test immediately after the screen pass: GOTO END;
END tag sets the return indicator. (A second, later KA test after the
dispatch tail is unreachable dead code -- see Known Gaps.)

### BR-013: The screen program is read-only; schedule rows are written by SWS542/SWS543

The staged screen program contains no UPDATE, INSERT or DELETE of any file:
it chains the menu control, the franchise master, the licensee school
master and the WMT Class Schedule file, and reads the display file. The
schedule rows (including the web publish date and web remove date) are
created or changed by SWS542 and SWS543, which are not staged: their file
updates are Unable to determine from source code.

Source: SWS541.RPG -- opcode inventory: EXFMT, CHAIN (MENUCTL, SFCSTR,
SFCMST, SGMWSD) and CALL only; no UPDATE/INSERT/DELETE in the staged member.

### BR-014: Validation runs on every screen pass, with the failing field locked

The header validation (month, franchise, school) is not gated on the Accept
key: it runs after Cmd 02, after Cmd 03, and on every Enter/Accept pass,
because the common tail follows all command-key blocks. When a check fails,
the red error line shows the message and the failing field is reversed and
protected (no further input on it) until the next screen pass, at which
point all locks are cleared and the error line is blanked.

Source: SWS541.RPG -- EXFMT at the START tag, then MOVEA of zeroes into
indicators 21-27 and blank of the error field on every pass; VALIDV is
reached from the KC block and from the common tail; field locks 21 (month),
22 (school), 23 (franchise) applied per failed check. SWS541FM.DSPF --
DSPATR(RI) and DSPATR(PC) on the month field under indicator 21, on the
school field under 22, on the franchise field under 23.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option Licencee New Class Schedule Entry S708"] --> B["SWS541CL controller"]
    B --> C["SGM580 access check: user group SCH, minimum level 1, program SWS541"]
    C --> D{"Access check returned OK"}
    D -->|not OK| E["End silently, no screen"]
    D -->|OK| F["SWS541 entry screen: pre-load date, current month, zero franchise and school"]
    F --> G{"User key"}
    G -->|Cmd 01 Return| H["End the module"]
    G -->|Cmd 02 Srch Store| I["SFC667 franchise school search: selected franchise ID and school number written back, school description filled on hit"]
    G -->|Cmd 03 View Active Records| J["Run header validation, then SWS550 view active schedule"]
    G -->|Enter or Cmd 07 Accept| K["Run header validation: month format, year range, past month, franchise exists, school exists"]
    I --> K
    J --> K
    K -->|month, franchise or school error| L["Red error message, failing field locked, re-display"]
    L --> G
    K -->|valid| M{"WMT Class Schedule record exists for month, franchise and school"}
    M -->|no record| N["Open SWS542 add program with flag A"]
    M -->|record exists| O["Open SWS543 existing-record program with flag B"]
    N --> P["Return to the entry screen"]
    O --> P
    P --> G
```

## 6. Validation Rules

All checks run in the VALIDV routine (and the CHKSTR sub-check) on the
passes described in BR-014. Order as coded:

| Order | Rule | Failure message (verbatim) | Failing field |
|---|---|---|---|
| 1 | Web Upload Yr/Mth not blank (zero) | Web Upload Yr/Mth must not be blank ! | Web Upload Yr/Mth |
| 2 | Web Upload Yr/Mth is a valid calendar month (SGM525 date check) | Web Upload Yr/Mth must be in YYYYMM format. | Web Upload Yr/Mth |
| 3 | Web Upload Yr/Mth within the allowed year range (DAT506) | (message written by DAT506 into the error line; text Unable to determine from source code) | Web Upload Yr/Mth |
| 4 | Web Upload Yr/Mth not a past month (strictly before current month) | Past Month Schedule not allowed to View/Input ! | Web Upload Yr/Mth |
| 5 | Franchise ID not blank (zero) | Franchise ID must not be blank ! | Franchise ID |
| 6 | Franchise ID exists in the franchise master (SFCMST) | Franchise ID not exist, please check ! | Franchise ID |
| 7 | School/Store not blank (zero) | School must not be blanks ! | School/Store |
| 8 | School/Store exists in the licensee school master for that franchise (SFCSTR by franchise + school) | Licencee School/Store not exist, please check ! | School/Store |

Each failure shows the message on the red error line, reverses and protects
the failing field, and re-displays the screen (input preserved). On every
new screen pass the locks are cleared and the error line blanked.

## 7. Data Entities

Business names; physical file names in parentheses.

| Business entity | Physical file | Role in this module |
|---|---|---|
| WMT Class Schedule (web class schedule rows) | SGMWSD | Looked up on accept by (schedule month, franchise ID, school number) to decide add (SWS542) versus existing record (SWS543). Definition staged (SGMWSD.pf). Read only. |
| Licencee school (franchisee school/store master) | SFCSTR | School existence check for the keyed/searched school under the keyed franchise; school description fill. Definition not staged. Read only. |
| Franchise (franchise master) | SFCMST | Franchise ID existence check; franchise description fill. Definition not staged. Read only. |
| Menu control | MENUCTL | Control lines of the screen, read once at start. Available (CTLSRC). Read only. |
| Entry request (logical) | (no physical file) | The accepted header handed to SWS542/SWS543: internal user number, month, franchise, school, and the A/B flag on the add path. |

Declared but commented out in the staged source (column 7 = '*'), therefore
not live declarations: BLSTR, CHUAL, GMCCUL1 -- copy/paste residue from the
non-licencee sibling (see Known Gaps).

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SWS541CL | Access check (user group 'SCH', minimum level 1, program 'SWS541') | Available (CTLSRC) |
| SWS541 | SWS541CL | The entry program (this module); receives the internal user number | Available (SCSRC) -- staged with this module |
| DAT508 | SWS541 | Current system date with century for the screen header | Available (CTLSRC) |
| DAT507 | SWS541 | Date format conversion (DMY to YMD at start) | Available (CTLSRC) |
| SGM525 | SWS541 | Calendar-month validity check of the Web Upload Yr/Mth (flag 'Y' = reject) | Not found |
| DAT506 | SWS541 | Year-range check of the Web Upload Yr/Mth (writes its own message on rejection) | Not found |
| SFC667 | SWS541 | Franchise school search (Cmd 02); returns the selected franchise ID and school number | Available (SCSRC) -- staged in its own folder (S708 comparison read) |
| SWS550 | SWS541 | View active schedule (Cmd 03) | Not found |
| SWS542 | SWS541 | Add schedule (accept, no existing record; flag 'A') | Not found |
| SWS543 | SWS541 | Existing-record schedule (accept, record present; flag 'B') | Not found |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SWS541FM | The entry screen (display file) | Available (SCSRC) -- staged with this module |
| MENUCTL | Screen control lines, read once at start | Available (CTLSRC) |
| SFCSTR | Licencee school master: school existence and description | Not found (definition not staged) |
| SFCMST | Franchise master: franchise existence and description | Not found (definition not staged) |
| SGMWSD | WMT Class Schedule: accept-time existence check (add vs existing) | Available; file definition staged (SGMWSD.pf in _SUBPROGRAMS); logical file SGMWSDL6 (keyed by Class#) also staged, not referenced by this module |
| BLSTR / CHUAL / GMCCUL1 | F-spec lines commented out in the staged source (column 7 = '*'); not live declarations, no reference in the active code | Not found (definitions not staged; declarations inactive) |

## 9. Security and Authorization

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SWS541' -- its own name, so there is no cross-naming quirk.
Failure = silent end of the controller (no screen, no message of its own).
The signed-in user id is retrieved with RTVUSRPRF immediately before the
check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in
the user's interactive job.

Layer 2 (data scope): the staged screen program performs no per-school user
authorization of its own -- the file declaration that would carry the user's
school access rows (CHUAL, the non-licencee sibling's user access level
control file) is commented out in the staged source, and the error message
"You are not authorised to access this school." (message 05) is defined but
never used. The practical scope control comes from (a) the SGM580 entry
check, (b) the franchise school search SFC667, whose staged source filters
the school list by the user's authorization data, and (c) the IBM i object
authority on the files and the downstream SWS542/SWS543 programs (not
staged: their own checks are Unable to determine from source code). A user
who keys an arbitrary school number is only checked for existence in the
licensee school master under the keyed franchise (BR-008) -- see Known Gaps
for the business risk.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

All messages come from the screen program's own message table (15 slots,
60 characters each). Message presentation: red line on row 20; the failing
field is reversed and protected.

| No | Message (verbatim) | Used in staged source? | Trigger |
|---|---|---|---|
| 01 | Web Upload Yr/Mth must not be blank ! | Yes | BR-004, month zero |
| 02 | Web Upload Yr/Mth must be in YYYYMM format. | Yes | BR-004, SGM525 rejects the month |
| 03 | School not exist, please check ! | No (unused) | copy/paste residue |
| 04 | Licencee School/Store not exist, please check ! | Yes | BR-008, SFCSTR lookup miss |
| 05 | You are not authorised to access this school. | No (unused) | residue of an authorization check not present in this variant |
| 06 | School must not be blanks ! | Yes | BR-008, school zero |
| 07 | Course Unit Code must not be blanks ! | No (unused) | residue from a course-unit-entry sibling |
| 08 | Course Unit Code not exist, please check ! | No (unused) | residue from a course-unit-entry sibling |
| 09 | Past Month Schedule not allowed to View/Input ! | Yes | BR-006, month before current month |
| 10 | Franchise ID must not be blank ! | Yes | BR-007, franchise zero |
| 11 | Franchise ID not exist, please check ! | Yes | BR-007, SFCMST lookup miss |
| 12 | Only Past Upload Yr/Mth records allowed to COPY/VIEW ! | No (referenced only in commented-out code) | former stricter past-month rule, inactive |

Messages 01-02 and 09 lock the month field; 04 and 06 lock the school
field; 10 and 11 lock the franchise field. The DAT506 year-range rejection
uses no table message: DAT506 writes its own text into the error line (text
Unable to determine from source code -- program not staged).

## 11. Known Gaps and Business Risks

- SWS542 (add schedule), SWS543 (existing-record schedule) and SWS550
  (view) are not staged. Their screens, validations, files written and the
  meaning of the 'A'/'B' flag are Unable to determine from source code. The
  entire second half of the module's user journey is therefore black-box.
- SGM525 and DAT506 are not staged. The month validity and year-range
  messages are proven only by usage; the exact year-range boundaries and
  the DAT506 message text are Unable to determine from source code.
- SFCSTR and SFCMST file definitions are not staged. Field meanings
  (school description, franchise description) are inferred from usage in
  the staged SFC667 source; the full layouts are Unable to determine from
  source code.
- No per-school user authorization in the staged screen program: the CHUAL
  declaration is commented out and message 05 ("You are not authorised to
  access this school.") is never used. A user may key any school number;
  only the existence check under the keyed franchise applies. Risk: a
  school user outside the intended scope could open the add screen for a
  school they should not touch, if the downstream programs (not staged) do
  not re-check. Flagged as a business risk; the live behaviour of the
  downstream programs is Unable to determine from source code.
- Fall-through after the lookup commands: as staged, the Cmd 02 and Cmd 03
  DO/ENDDO blocks have no GOTO to the screen after the called program
  returns; control continues into the common tail (validation + dispatch to
  SWS542/SWS543). Whether the user is meant to be re-displayed on the entry
  screen after a lookup instead is Unable to determine from source code.
- Copy/paste residue from the non-licencee sibling: three commented-out
  file declarations (BLSTR, CHUAL, GMCCUL1, column 7 = '*'), unused error
  messages 03, 05, 07, 08 (two of them about a Course Unit Code this module
  does not collect), a commented-out EXSR DEFSCH call, commented-out
  parameter lines (former franchise work ID to SFC667; former month to
  SWS550), and the commented-out former past-month block (message 12).
- The screen time area is never filled: the time is computed into a program
  field that is not the screen field, so the "Time:" area always displays
  blank. Cosmetic defect; as coded.
- Three different names for the module: program header description "WMT New
  Classes Schedule Entry (LICENCEE)", screen title "LICENCEE Web New
  Classes Schedule-Entry", menu name "Licencee New Class Schedule Entry".
  The expansion of "WMT" is Unable to determine from source code.
- The WMT Class Schedule rows for a (month, franchise, school) combination
  are not enumerated by this program; the add-vs-existing decision uses
  only the existence of at least one row. How SWS542/SWS543 handle multiple
  existing rows (different course units/dates/times) is Unable to determine
  from source code.

## 12. Considerations for Modernisation

- Replace the chained-existence pattern on four files with one validated
  service call (franchise + school + month in one transaction) so that the
  add/existing decision is atomic and the fall-through path can be made
  explicit.
- Make the dispatch condition visible to the user: the current design
  silently chooses between two different downstream screens depending on
  row existence; a confirm step ("no schedule exists for this month -- add
  new / view existing") would remove the surprise.
- Restore or explicitly remove the per-school authorization: either bring
  back the user-school access check (with its message 05) or document that
  downstream programs are the sole scope control.
- Consolidate the web schedule family (school SWS537 and licencee SWS541
  variants) around one shared validation component; the residue in the
  staged source (commented-out declarations, dead messages, dead KA test)
  shows the two variants have drifted apart by copy/paste.
- Replace the free-text message table (15 slots, 4 of them unused residue)
  with centrally managed messages keyed by code.
- Expose the WMT Class Schedule key prefix (month, franchise, school) as a
  real API with the class-number logical file (SGMWSDL6) for the web
  publish/remove date workflow added on 28 Sept 2007.
- Fill the screen time area or remove the "Time:" label (the value is
  computed but written to a non-screen field).
- Move the YYYYMM month format, year-range and past-month checks into one
  shared validated month picker; SGM525/DAT506/DAT507 are three separate
  legacy calls for what is one business rule.
