# Licencee Examination Application

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licencee Examination Application module
(menu S687: controller program SXM626CL, interactive program SXM626, display
file SXM626FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module is the entry (maintenance) screen for examination applications of
candidates from Licencee centres. From a single screen the user can search an
application by number, browse applications in sequence, view the subjects
taken for an application, add a new application, and update an existing
application. All data writing is delegated to the application detail program
SXM627 (source not staged); SXM626 itself only reads, validates and displays.

Source basis: staged members SXM626CL.CLP (31 lines), SXM626.RPG (404 lines),
SXM626FM.DSPF (71 lines) in
01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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

The Licencee Examination Application menu (S687) supports head-office
administration of examination applications submitted by candidates from
Licencee centres. The user works from one screen (green-screen title:
'  Licencee Candidates Exam Application  ') and can:

- search an existing application by number (Cmd 02) and hand it to the
  application detail program,
- view the subjects taken for an application (Cmd 03),
- add a new application (Cmd 09),
- validate and update an application by typing its number and pressing Cmd 07
  (Accept),
- validate only, without changing anything (plain Enter),
- browse applications one after another with the rollup / rollown keys.

| Program | Type | Purpose |
|---|---|---|
| SXM626CL | CL controller | Access check (SGM580, user group 'SCH', minimum level 1, program 'SXM626'); then runs SXM626 in the same job |
| SXM626 | Interactive RPG | The single screen: search, browse, view, add, update, validate; delegates all writing to SXM627 and the subjects-taken display to SXM537 |
| SXM626FM | Display file | The one screen (24 rows by 80 columns), five command functions (01, 02, 03, 07, 09) plus rollup / rollown |
| SXM579 | Search program | Exam application number search, invoked by Cmd 02 (source not staged: Unable to determine from source code) |
| SXM627 | Application detail program | The add/update engine, invoked by Cmd 02, Cmd 09 and Enter (source not staged: Unable to determine from source code) |
| SXM537 | Subjects-taken display program | Invoked by Cmd 03 (source not staged: Unable to determine from source code) |
| SST508 | Name utility | Builds the 40-character candidate display name from the candidate's name fields (Available) |
| DATE10 / DAT507 | Date utilities | System date with century; date format conversion (Available) |

The module performs no direct write to any database file: every add or change
is delegated to SXM627. There is no delete path on this screen (whether SXM627
offers one: Unable to determine from source code). No batch job is submitted;
all work runs in the user's own job.

## 2. How to Access This Module

This module is offered as menu option "Licencee Examination Application" (S No
687) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SXM626'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 687) | (option number not confirmed from source) | SXM626CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SXM626-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licencee Examination Application Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Search an Application by Number | P0 | BR-006 |
| US-003 | View the Subjects Taken for an Application | P0 | BR-007, BR-013, BR-014, BR-015 |
| US-004 | Add a New Application | P0 | BR-008, BR-014, BR-017 |
| US-005 | Update an Existing Application | P0 | BR-009, BR-010, BR-015, BR-016 |
| US-006 | Validate an Application Without Changing It | P1 | BR-009, BR-012 |
| US-007 | Browse Applications in Sequence | P1 | BR-011, BR-014, BR-015 |
| US-008 | Return to the Menu | P0 | BR-005 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in user ID and runs the standard access
check SGM580 with user group 'SCH', minimum access level 1 (variable &MINLVL
initialized to 1) and program name 'SXM626' (variable &PRGNM initialized to
'SXM626' -- the module's own name, no cross-naming quirk). If the returned
cancel code is not 'OK', the controller ends immediately: no screen, no
processing, and no message raised by the controller itself (the failure
presentation is the shared check program's own). On success the internal user
number returned by the check (&INNBR) is passed to the interactive program.

Source: SXM626CL.CLP -- RTVUSRPRF RTNUSRPRF(&ASUSR); CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL);
IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END)); CALL PGM(SXM626)
PARM(&INNBR).

### BR-002: All work runs in the user's own job

The controller calls the interactive program directly. It submits no batch
job (no SBMJOB statement) and posts no job-queue message (no MSGJOBQ call).
All screen processing, validation, and the delegated SXM579 / SXM627 / SXM537
work happens synchronously inside the user's own job.

Source: SXM626CL.CLP -- the only program calls are SGM580 and SXM626; the CLP
contains no SBMJOB and no MSGJOBQ.

### BR-003: The screen carries the system date and time

At program start the system date with century is fetched (DATE10) and the
current time is read. The date is converted to year-month-day form (DAT507)
for program use, and the day-month-year form is displayed on the screen
(shown as DD/MM/YYYY). A year-month-day copy is also stored in a program
field, but it is never used again (dead assignment, observation in the
Functional Specification).

Source: SXM626.RPG -- CALL 'DATE10' PARM SCDATE, TIME TTIME, CALL 'DAT507'
with 'DMY' input and 'YMD' output, Z-ADD OTDATE CURYMD; SXM626FM.DSPF --
'Date:' / 'Time:' labels and the date / time fields on rows 1 and 2.

### BR-004: Only the exam application number is user input on the main screen

The screen has a single input field: Exam Application# (8-digit number,
zero-suppressed display). The candidate number, candidate name, candidate
type, application type and both description fields are display-only. The user
therefore identifies an application either by typing its number or through
the Cmd 02 search.

Source: SXM626FM.DSPF -- APP# is the only field with the B (both input and
output) attribute; STUDN, SNAME, CTYPE, TYPDSC, TYPE, TDESC are O (output)
only.

### BR-005: Cmd 01 Return ends the module at any time

Pressing Cmd 01 (F1) ends the program immediately. The module holds no
working files or temporary data, so no cleanup is needed.

Source: SXM626.RPG -- F1 test GOTO END; END TAG followed by SETON LR (end of
program).

### BR-006: Cmd 02 Search finds an application and hands it to the detail program in update mode

Cmd 02 (F2) blanks the application number and calls the search program
SXM579, which returns an application number. If the search returns zero
(nothing selected), the screen is simply re-displayed. Otherwise the number
must exist in the exam application file (SXMEAP): if it does not, error 02 is
shown and the number field is locked. If it does, the record's candidate
number and application type are loaded onto the screen and the application is
handed to the detail program SXM627 in update mode (add flag blank). The
search can be repeated. The behaviour of the SXM579 search screen itself is
Unable to determine from source code (SXM579 not staged).

Source: SXM626.RPG -- F2 loop: Z-ADD *ZERO APP#, MOVEL *BLANK ADDFLG, CALL
'SXM579' PARM APP#, APP# IFEQ 0 re-displays, CHAIN SXMEAP with error 02 on
miss, on hit STUDN = SXNUMB and TYPE = SXTYPE, ADDFLG blank, jump to the
detail-program call (SXM627).

### BR-007: Cmd 03 displays the subjects taken for an application

Cmd 03 (F3) requires a non-zero application number (error 01) and a record
that exists in SXMEAP (error 02). An application of type '1' is rejected with
error 04 (see BR-015). If the application's status field is 'C' (cancelled),
a cancelled flag is set and passed to the display program. If the
candidate record does not exist, the name is displayed blank (no error on
this path for the missing candidate itself); if it exists, the candidate type
must be 'S' or 'L' (otherwise error 04). Implementation note (as coded): the
type '1' test on this path reads the application type value already on the
screen from the previous pass; the chained record's type is copied onto the
screen afterwards, so the test effectively fires against the previously
displayed value. The candidate
display name is built by SST508, the application type description and the
grade name (from the grade master SGMGRD) are looked up, and the subjects
taken display program SXM537 is invoked with the internal user number, the
application number, the grade name, the candidate number, the candidate name,
the exam category from the application record, the type description, and the
cancelled flag. The view can be repeated. The content of the SXM537 display
is Unable to determine from source code (SXM537 not staged).

Source: SXM626.RPG -- F3 loop: APP# zero test (error 01), CHAIN SXMEAP (error
02), TYPE '1' test (error 04), SXESTS 'C' flag, CHAIN SXMCAN (miss blanks the
name, hit requires type 'S' or 'L'), EXSR RTRPAY (SST508), TBLFLD type
description lookup, CHAIN SGMGRD grade-name lookup, CALL 'SXM537' with eight
parameters.

### BR-008: Cmd 09 Add hands the screen to the detail program in add mode

Cmd 09 (F9) sets the add flag to 'A' and hands the current screen values to
SXM627: the internal user number, the application number entered on the
screen (zero if none entered), the candidate number (zero at screen level), a
blank application type, and the add flag 'A'. After SXM627 returns: if the
returned candidate number is zero, the candidate name, application type and
type description are cleared; if the returned application type is 'O', the
candidate record is looked up to fill the name and candidate type; the
application type and candidate type descriptions are looked up from the
reference table; the add flag is cleared and the screen is re-displayed. The
main screen performs no record-existence re-check after the add path (the
check chain of BR-009 is not run after Cmd 09). Whether SXM627 writes the new
record, allocates or checks the application number, or offers any delete
function is Unable to determine from source code (SXM627 not staged).

Source: SXM626.RPG -- F9 loop sets the add flag to 'A' and jumps to the
detail-program call (SXM627 with INNUMB, APP#, STUDN, TYPE, ADDFLG); the
post-call block clears or fills the display fields as described.

### BR-009: The shared validation chain (plain Enter and Cmd 07 Accept)

Both plain Enter (no command key) and Cmd 07 (F7, Accept) run the same "check
record exist" validation chain: (1) the application number must not be zero
(error 01); (2) the record must exist in SXMEAP (error 02); (3) the record's
exam centre code must exist in the Licencee centre master SFCMST (error 03,
see BR-016); (4) an application type of '1' is rejected (error 04); (5) the
candidate record in SXMCAN is looked up -- if found, its type must be 'S' or
'L' (otherwise error 04) and its name is retrieved; if the candidate record
is missing, the name is blanked (note: the final candidate type check then
tests whatever candidate type value was already on screen, see BR-012 and
Known Gaps); (6) the application type description is looked up. The two keys
then diverge: plain Enter re-displays the screen and hands nothing on, while
Cmd 07 Accept hands the application to SXM627 in update mode (add flag blank)
-- see BR-010.

Source: SXM626.RPG -- the "Check record exist" block: APP# zero test (error
01), CHAIN SXMEAP (error 02), CHAIN SFCMST (error 03), TYPE '1' test (error
04), CHAIN SXMCAN (type 'S'/'L' test, error 04; miss blanks the name), final
candidate type check (error 04), TBLFLD type description lookup; then the
F7 indicator decides the outcome (see BR-010).

### BR-010: Cmd 07 Accept hands the application to the detail program in update mode

Cmd 07 (F7) is the update trigger: after the validation chain of BR-009
passes, the program falls through to the detail-program call and hands the
application to SXM627 with the add flag blank (update mode). Plain Enter runs
the same chain but, after a pass, simply re-displays the screen -- SXM627 is
NOT called on plain Enter. As-coded behaviour, traced directly from the F7
indicator test (flagged in Known Gaps because it contradicts a naive reading
of the screen legend, where "Accept" could be mistaken for validate-only).

Source: SXM626.RPG -- after the "Check record exist" block the test "F7 not
pressed" (NKG) jumps back to the screen; when F7 WAS pressed the program
falls through to the detail-program call (SXM627) with the add flag blank.

### BR-011: Rollup / rollown browse the application file in sequence

The rollup key displays the next application record: on reaching the end of
the file the program tries to wrap around to the first record by positioning
to a zero candidate number, but it only re-reads the file if that positioning
fails; when the positioning succeeds, no read follows, so the displayed
fields keep the values of the last record read (the forward browse does not
visibly wrap -- reported as a source defect). The rollown key displays the
previous record; at the first record it positions to the last record but,
like the forward direction, does not re-read it, so the screen keeps showing
the first record's values until the next key press (the backward browse does
not visibly wrap either -- the same source defect). In both
directions, application records of type '1' are skipped (not displayed). Each
browsed record loads its application number, candidate number, application
type, candidate name and candidate type, plus the table-driven descriptions,
onto the main screen.

Source: SXM626.RPG -- rollup block (READ, end-of-file wrap via SETLL to a
zero candidate number with the follow-up READ conditional on positioning
failure) and rollown block (READP, wrap via SETGT to the highest value;
the follow-up READP runs only if the positioning fails); both skip type '1'
records; SXM626FM.DSPF -- ROLLUP and
ROLLDOWN key definitions.

### BR-012: Errors lock the application number field and clear on the next key

Any validation failure loads the message onto the red error line (row 20) and
sets indicator 21, which displays the Exam Application# field in reverse video
and protects it (it cannot be entered). At the start of every screen pass the
error indicator is cleared and the error line is blanked, so the message and
the field lock last for one screen display.

Source: SXM626.RPG -- at the top of each screen pass indicator 21 is cleared
and the error field is blanked; every error path loads the message and sets
indicator 21; SXM626FM.DSPF -- the error field on row 20 (red) and the
reverse-video / protect attributes under indicator 21 on the application
number field.

### BR-013: The candidate display name is built by a shared name utility

Whenever a candidate record is found, SST508 is called with the candidate's
three name fields as they appear on SXMCAN and the resulting 40-character
display name is shown on the screen.

Source: SXM626.RPG -- subroutine RTRPAY: CALL 'SST508' PARM SXCFNA, SXCLNA,
SXCONA, SNAME; SST508 staged in _SUBPROGRAMS (SAVED: "Concatenate name into
40-char string").

### BR-014: Application type and candidate type descriptions are table-driven

Application type descriptions are looked up in the table field file TBLFLD
under table name 'STTYPE' with the type code as key; candidate type
descriptions under table name 'SXNTYP'. A code not present in the table
yields a blank description (no error is raised). The contents of these table
partitions are data, not source: the business labels of the individual codes
(other than the special handling of '1' and 'O' described in this document)
are Unable to determine from source code.

Source: SXM626.RPG -- repeated two-key lookups (table name plus code, each 6
characters) against TBLFLD with table name 'STTYPE' for the application type
and 'SXNTYP' for the candidate type.

### BR-015: Applications of type '1' are out of scope for this module

An application of type '1' is rejected with error 04 in the view (Cmd 03) and
update/accept (Enter, Cmd 07) paths, and is skipped (not displayed) in the
rollup / rollown browse. The module is for Licencee centre applications and
the error 04 message identifies such applications as "not from Licencee
centre". The full list of application type codes is data in the 'STTYPE'
table partition: Unable to determine from source code.

Source: SXM626.RPG -- TYPE '1' tests in the Cmd 03 block, the "Check record
exist" block, and the skip tests in both browse blocks; error message 04.

### BR-016: The application must belong to a known Licencee centre

On the Enter / Cmd 07 path, the application record's exam centre code (field
SXESTR) is chained against the Licencee centre master (SFCMST); if no such
centre exists, error 03 ("Application is not for Licencee centre, please
check !") is shown and the number field is locked. Note that this check is
NOT performed on the Cmd 02 search, Cmd 03 view, Cmd 09 add or browse paths
(as coded).

Source: SXM626.RPG -- CHAIN SFCMST keyed on the application record's exam
centre field, inside the "Check record exist" block only; error 03.

### BR-017: The main program writes nothing itself; there is no delete path on this screen

SXM626 opens its data files for read-only keyed access (no update attribute
on any file) and performs all adds and changes through SXM627. There is no
delete command on the SXM626FM screen; whether deletion is available inside
SXM627 is Unable to determine from source code.

Source: SXM626.RPG -- all file specs are keyed disk reads with no update
attribute; SXM626FM.DSPF -- no delete command function; SXM627 not staged.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licencee Examination Application" from the menu; the
   controller SXM626CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SXM626'). If the check does not return OK, the run ends silently.
3. The screen is shown: application number (the only input field), candidate
   and type lines, the system date and time, and the command legend.
4. The user works through the screen:
   - Cmd 02: search for an application number; a hit loads the record and
     opens the detail program (update mode).
   - Cmd 03: after validating the number, record, type and candidate, show
     the subjects taken via SXM537.
   - Cmd 09: hand the screen to the detail program in add mode.
   - Enter: run the full validation chain and re-display the screen (nothing
     is handed on).
   - Cmd 07: run the same validation chain; on a pass open the detail
     program in update mode.
   - Rollup / rollown: step through the application file (type '1' skipped).
5. Any failed validation shows the message on the error line and locks the
   application number field for one screen pass.
6. Cmd 01 ends the module at any time.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licencee Examination Application S687"] --> B["Controller SXM626CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SXM626"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no message"]
    D -- "yes" --> F["Screen shown: application number, candidate, type, date and time"]
    F --> G{"User key"}
    G -- "Cmd 01 Return" --> H["End of program"]
    G -- "Cmd 02 Search" --> I["Search SXM579 returns an application number"]
    I --> J{"Number found"}
    J -- "no" --> F
    J -- "yes" --> K{"Record exists in SXMEAP"}
    K -- "no" --> R2["Error 02, number locked"]
    R2 --> F
    K -- "yes" --> L["Detail program SXM627 opens in update mode"]
    L --> F
    G -- "Cmd 03 View" --> M{"Number, record, type, candidate all valid"}
    M -- "no" --> R3["Error 01, 02 or 04, number locked"]
    R3 --> F
    M -- "yes" --> N["Subjects taken display SXM537"]
    N --> F
    G -- "Cmd 09 Add" --> O["Detail program SXM627 opens in add mode"]
    O --> F
    G -- "plain Enter" --> P{"Full check chain passes: number, record, Licencee centre, type, candidate"}
    P -- "no" --> R4["Error 01, 02, 03 or 04, number locked"]
    R4 --> F
    P -- "yes" --> U["Screen re-displayed, nothing handed on"]
    U --> F
    G -- "Cmd 07 Accept" --> T{"Same check chain as Enter"}
    T -- "no" --> R5["Error shown, number locked"]
    R5 --> F
    T -- "yes" --> S["Detail program SXM627 opens in update mode"]
    S --> F
    G -- "Rollup or rollown" --> V["Next or previous SXMEAP record, type 1 skipped"]
    V --> F
```

## 6. Validation Rules

All validations run in the interactive program on the main screen. Any
failure loads the message onto the error line, locks the application number
field (reverse video, protected), and re-displays the screen.

| # | Rule | Field or Condition | What Happens if it Fails | Applied on |
|---|---|---|---|---|
| V1 | Application number required | Exam Application# zero / blank | "Examination Application# cannot be blank !"; number locked | Cmd 03, Enter, Cmd 07 |
| V2 | Application must exist | Number not found in SXMEAP | "Examination Application# not exist, please check !"; number locked | Cmd 02 (after search), Cmd 03, Enter, Cmd 07 |
| V3 | Application must belong to a known Licencee centre | Exam centre code not found in SFCMST | "Application is not for Licencee centre, please check !"; number locked | Enter, Cmd 07 only |
| V4 | Application type '1' not allowed | Application type = '1' | "Application candidate is not from Licencee centre, pls check !"; number locked | Cmd 03, Enter, Cmd 07 (skipped in browse) |
| V5 | Candidate type must be 'S' or 'L' | Candidate type neither 'S' nor 'L' | "Application candidate is not from Licencee centre, pls check !"; number locked | Cmd 03, Enter, Cmd 07 |

Quirk (as coded): on the Enter / Cmd 07 path, when the candidate record is
missing, the candidate type field is not refreshed; the final candidate type
check (V5) then tests the previous value on screen (often blank), which always
fires error 04 with the "not from Licencee centre" wording even though the
underlying problem is the missing candidate record.

## 7. Data Entities

| Entity (physical file) | Description | Role in this module |
|---|---|---|
| Exam application (SXMEAP) | One examination application: application number (key), candidate number, application type, status, exam centre code, grade number, exam category | Read-only here (search, view, browse, validate); written through SXM627 |
| Candidate (SXMCAN) | Candidate record keyed on candidate number: candidate type, three name fields | Read-only; candidate type and name drive the screen and validations |
| Licencee centre (SFCMST) | Master of Licencee centre codes | Read-only; the centre check on the Enter / Cmd 07 path |
| Grade master (SGMGRD) | Exam grades keyed on grade number, with grade name | Read-only; grade name shown in the subjects taken view |
| Table field (TBLFLD) | Generic reference table keyed on table name + code, with description | Read-only; 'STTYPE' and 'SXNTYP' partitions supply the on-screen descriptions |
| Menu control (MENUCTL) | Screen control lines | Chained once at start; fills the two screen control lines |
| User (resolved by SGM580; no file in this module) | Signed-in user, resolved at entry into an internal user number, a user level, and a school number | Gate at entry; the internal user number is passed to SXM537 and SXM627 |
| Subjects taken record (physical file Unable to determine from source code) | The per-application subjects-taken data shown by Cmd 03 | Read by SXM537 (not staged); layout Unable to determine from source code |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM626CL | Access check (user group 'SCH', minimum level 1, program 'SXM626') | Available (staged, _SUBPROGRAMS - SAVED, real content) |
| SXM626 | SXM626CL | The interactive screen program (this module) | Available (SCSRC) -- staged with this module |
| DATE10 | SXM626 | System date with century for the screen header | Available (CTLSRC) |
| DAT507 | SXM626 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SXM579 | SXM626 | Application number search (Cmd 02) | Not found |
| SXM627 | SXM626 (three paths) | The add / update detail program | Not found |
| SXM537 | SXM626 | Subjects taken display (Cmd 03) | Not found |
| SST508 | SXM626 | Candidate display name concatenation | Available (staged, _SUBPROGRAMS - SAVED) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM626FM | SXM626 | The single screen (SCRN1) | Available (SCSRC) -- staged with this module |
| MENUCTL | SXM626 | Control record chained once at start; fills the screen control lines | Available (CTLSRC); file definition staged (_SUBPROGRAMS) |
| SXMEAP | SXM626 | Exam application records (search, view, browse, validate) | Not found (file definition not staged; fields traced from usage) |
| SXMCAN | SXM626 | Candidate records (type and name lookups) | Not found (file definition not staged; fields traced from usage) |
| SFCMST | SXM626 | Licencee centre master (the centre check) | Not found (file definition not staged) |
| SGMGRD | SXM626 | Grade master (grade name for the view) | Not found (file definition not staged) |
| TBLFLD | SXM626 | Reference table ('STTYPE', 'SXNTYP' partitions) | Available (MMSRC; shared reference file) |
| STMST | SXM626 | File spec is commented out (col 7 '*') -- not compiled, not used | Not found (not used) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SXM626' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Search / view / browse | No additional in-program check in the staged source | The internal user number (INNUMB) is received by the screen program but not used for filtering there; it is passed on to SXM537 and SXM627, where any scoping would have to be enforced: Unable to determine from source code (both programs not staged) |
| Add / update | No additional in-program check in the staged source | All writing happens inside SXM627: Unable to determine from source code |

Risk note: the module maintains examination application data that is later
used by the Licencee exam scheduling and reporting modules. No per-school or
per-centre authorization filter exists in the staged source of this module;
whether SXM627 or SXM537 restricts access by school or centre is Unable to
determine from source code. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All four entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Examination Application# cannot be blank ! | Application number left blank on Cmd 03, Enter or Cmd 07 |
| 02 | Examination Application# not exist, please check ! | Number not found in the exam application file (after Cmd 02 search, Cmd 03, Enter, Cmd 07) |
| 03 | Application is not for Licencee centre, please check ! | The record's exam centre code not found in the Licencee centre master (Enter, Cmd 07 only) |
| 04 | Application candidate is not from Licencee centre, pls check ! | Application type '1', or candidate type not 'S' / 'L', or (on the Enter / Cmd 07 path) the candidate record missing so the stale candidate type value fails the final check |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail program not staged | SXM627 (the add/update engine) is not in staging: the actual field-level writes, its own validations, number allocation on add, and whether it offers a delete cannot be documented. The add path performs no record-existence re-check on the main screen afterwards. | BR-008, BR-017; US-004, US-005 |
| Search program not staged | SXM579's search screen behaviour (criteria, result list) is Unable to determine from source code. | BR-006; US-002 |
| Display program not staged | SXM537's subjects-taken content and layout are Unable to determine from source code. | BR-007; US-003 |
| Update is triggered by Cmd 07, not plain Enter | Plain Enter runs the check chain and then merely re-displays; it never calls the detail program. It is Cmd 07 (F7, Accept) that, after a passing chain, hands the application to the detail program in update mode. Traced from the F7 indicator test; flagged because the screen legend "Cmd 07 = Accept" reads naturally as this, but the split is easy to get wrong when testing. | BR-009, BR-010; US-005, US-006 |
| Browse wrap-around defect (both directions) | At the last application, rollup positions to the first record but does not re-read it; at the first application, rollown positions to the last record but likewise does not re-read it. In both directions the screen keeps the previous record's values until the next key press. | BR-011; US-007 |
| Stale candidate type on missing candidate | When the candidate record is missing on the Enter / Cmd 07 path, the final candidate type check tests the previous value (often blank) and always raises error 04 with the "not from Licencee centre" wording. | BR-012; US-005 |
| Licencee centre check only on one path | The SFCMST centre check (error 03) runs only on the Enter / Cmd 07 path, not on search, view, add or browse. | BR-016; US-002, US-003, US-004 |
| Type code meaning partly unknown | Application type and candidate type codes are data in TBLFLD ('STTYPE', 'SXNTYP'); only '1', 'O', 'S' and 'L' behaviours are traceable in source. | BR-014, BR-015 |
| File definitions not staged | SXMEAP, SXMCAN, SFCMST and SGMGRD definitions are not staged; field names above are traced from usage, key layouts and field lengths are Unable to determine from source code. | BR-006 to BR-016 |
| Dead and commented-out code | Both browse blocks contain unreachable code after a jump, the former type-'C' filter is commented out, a converted date field is set but never used, and the STMST file spec is commented out. See the Functional Specification, section 23. | US-007 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM579, SXM627 and SXM537** (the search, detail and
   display programs) so the end-to-end add / update / view behaviour,
   including validation and any delete, is known and documented.
2. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date/time handling and the manual DMY/YMD conversions.
3. **Fix the browse wrap-around (both directions)**: read the record after the
   end-of-file positioning so rollup and rollown actually wrap.
4. **Document the Enter vs Cmd 07 semantics in the operator guide**: plain
   Enter re-validates and re-displays only; Cmd 07 (Accept) is the update
   trigger that hands the application to the detail program.
5. **Fix the missing-candidate error path**: clear or refresh the candidate
   type when the candidate record is absent, or issue a dedicated message, so
   error 04 is not raised with misleading wording.
6. **Remove dead and commented-out code**: the unreachable lines in both
   browse blocks, the commented-out type-'C' filter, the unused converted
   date field, the unused STMST file spec, and the unused CL variables.
7. **Document the reference data**: publish the 'STTYPE' and 'SXNTYP' table
   contents (application type and candidate type codes) as part of the module
   documentation.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application\SXM626FM.DSPF*
