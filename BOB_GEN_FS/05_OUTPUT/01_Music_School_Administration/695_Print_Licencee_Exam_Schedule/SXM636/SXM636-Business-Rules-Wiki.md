# Print Licencee Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Print Licencee Exam Schedule module
(menu S695: controller program SXM636CL, interactive program SXM636, display
file SXM636FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorised school user look up an examination schedule
batch and print its schedule listing. The user opens a single detail screen;
the examination batch number is entered directly or looked up with a search
command (Cmd 02). For the selected batch the screen shows the full schedule:
centre, date, studio, examination code and name, session start and end times,
two tea breaks and lunch, batch status and status description, up to three
examiners (number, type and name), and the creation and update audit
information. A read-only detail view (Cmd 03) and record-by-record navigation
(roll-up / roll-down) are available. When the user presses Cmd 07 (Confirm
Print), the controller picks the print job queue from a system option,
submits the batch print job (SXM637) to that queue with the selected batch
number, and then shows a job-status display for the submitted job.

Source basis: staged members SXM636CL.CLP (57 lines), SXM636.RPG (437
lines), SXM636FM.DSPF (135 lines) in
01_SOURCE_FILE\SXM636CL_Print_Licencee_Exam_Schedule. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence area (columns 1-6) carries house
change markers that are stored as invalid high bytes in the staged copy (each
renders as a replacement character; the Complete Functional Specification
Appendix B listing shows them as '~'). Those markers are not comment markers;
a line is a comment only when column 7 is '*'. Ground truth verified for
SXM636.RPG: 437 lines, 109 comment lines (column 7 = '*'), 0 commented-out
code lines with column 7 = '-'. Fourteen of the column-7 '*' comment lines do
hold old code that was disabled by commenting out (two blocks of seven lines
each of the school authorization check; see BR-015).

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

The Print Licencee Exam Schedule menu option produces a printed listing of a
licencee examination schedule batch. The user is presented with a single
detail screen. The examination batch number is the key input: it can be typed
in, looked up with Cmd 02 (a search program), or stepped through with
roll-up / roll-down. Once a batch is selected and valid, the screen is filled
with the full schedule for that batch -- centre and date, studio, examination
code and name, start and end times, tea break 1 and 2, lunch break, the batch
status with its description, up to three examiners (reference number, type
and name), and who created and last updated the schedule and when. Cmd 03
opens a deeper, view-only detail of the batch. Cmd 07 confirms the print: the
batch number is handed to the controller, which submits the actual print job
to a configured job queue and then displays the job-status screen.

| Program | Type | Purpose |
|---|---|---|
| SXM636CL | CL controller | access check (SGM580); run the selection screen; on Confirm Print pick the job queue from system option 8228 (MENU16), submit the batch print job SXM637 with the batch number (SBMJOB), and show the job status display (MSGJOBQ) |
| SXM636 | Interactive RPG | one detail screen: enter / search / navigate the examination batch number, validate it against the schedule master, display the full schedule (enriched with centre name, exam name, status description, examiner names), open the Cmd 03 detail view, and return the batch number (or a cancel outcome) to the controller |
| SXM636FM | Display file | the detail screen (title "Print Licencee Exam Schedule Listing"); legends Cmd 01 = Return, Cmd 02 = Srch Schedule Batch, Cmd 03 = View Detail, Cmd 07 = Confirm Print; roll-up / roll-down |
| SXM637 | Batch print program (submitted by the controller) | the actual printing of the licencee exam schedule listing for the submitted batch. Source not staged: report content and layout are Unable to determine from source code |
| SXM558 | Search program (called by the screen) | the Cmd 02 search that returns an examination schedule batch number into the screen field. Source not staged |
| SXM542 | Detail program (called by the screen) | the Cmd 03 view-only detail of an examination schedule batch (called with the option meaning "display only"). Source not staged |

The module performs no update to any master file: the staged programs are
read-only with respect to all master files. The only side effect of a
successful Confirm Print is the submission of the batch print job to the job
queue.

## 2. How to Access This Module

This module is offered as menu option "Print Licencee Exam Schedule"
(S No 695) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SXM636'); a user who fails the check never sees the screen. The
selection and detail work run in the user's interactive job; the printing
itself runs as a batch job on the job queue selected from system option 8228,
and after submission the user is shown a job-status display for that job.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 695) | (option number not confirmed from source) | SXM636CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SXM636-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Print Licencee Exam Schedule Screen | P0 | BR-001, BR-002 |
| US-002 | Enter or Search the Exam Schedule Batch Number | P0 | BR-003, BR-004, BR-005 |
| US-003 | Review the Full Schedule Detail on the Screen | P0 | BR-006, BR-007 |
| US-004 | Open the Exam Schedule Detail View (Cmd 03) | P1 | BR-008 |
| US-005 | Step Through Schedule Records with Roll-Up / Roll-Down | P2 | BR-009 |
| US-006 | Confirm Print: Submit the Batch Print Job | P0 | BR-010, BR-012, BR-013, BR-014 |
| US-007 | Cancel Without Printing | P1 | BR-011 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SXM636'. If the check does not return OK, the controller ends
immediately: no screen, no print, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk.

Source: SXM636CL.CLP -- RTVUSRPRF followed by CALL PGM(SGM580) with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SXM636'; IF &CANCOD *NE 'OK' THEN GOTO END (ENDPGM).

### BR-002: The screen opens with an empty batch number and no pre-loaded schedule

The selection screen opens with the examination batch number field empty and
all detail areas blank: the screen program takes the system date (with
century, converted to day/month/year display), reads the menu control record
(for the screen control lines; a miss does not stop the run -- the result
indicator is never tested), and displays. Nothing is defaulted or pre-loaded
from the schedule master; the user must enter or search a batch number before
any schedule is shown. The screen shows the program reference 'SXM636' and
the title "Print Licencee Exam Schedule Listing".

Source: SXM636.RPG -- CHAIN MENUCTL (miss indicator 99 never tested); CALL
'DATE10'; CALL 'DAT507' (DMY to YMD); START tag with EXFMT SCRN1; no
subfile load at start. SXM636FM.DSPF -- title and 'SXM636' label.

### BR-003: Cmd 02 looks up a schedule batch number through the search program

Cmd 02 (Srch Schedule Batch, F2) first blanks the batch number field, then
calls the schedule batch search program SXM558, which returns a batch number
into the screen field (or leaves it at zero if the user returns without a
selection). Control then falls through to the normal validation pass
(BR-004/BR-005), so a search result is immediately validated and the schedule
is displayed on the next screen display. SXM558 is not staged: the search
screen it presents and its selection options are Unable to determine from
source code.

Source: SXM636.RPG -- key KB block: Z-ADD *ZERO ES#; CALL 'SXM558' PARM ES#;
the block ends without jumping back to the display tag, so the subsequent
validation and screen-fill statements run in the same pass.

### BR-004: The examination batch number is mandatory

On every screen pass after the command handling (Cmd 02, Cmd 03, roll-up,
roll-down all return to the display first, so this check governs plain Enter
and Cmd 07 as well): if the batch number field is blank or zero,
"Examination Schedule Batch# cannot be blank !" is shown, the batch number
field is locked (reverse video + cursor), and the screen re-displays. The
print cannot be confirmed while the batch number is empty.

Source: SXM636.RPG -- ES# IFEQ 0 branch: MOVEL ERR,1 to the error line,
SETON indicator 21 (field lock), GOTO START.

### BR-005: The batch number must exist in the exam schedule master

For a non-blank batch number, the schedule record is chained to the exam
schedule master (SXMSDH) on every screen pass. When the record is found, the
screen is filled with the full schedule detail (BR-006). When the record is
not found, every detail area of the screen is cleared and "Examination
Schedule Batch# not exist, please check!" is shown with the batch number
field locked; the screen re-displays. A batch that cannot be resolved never
reaches the print confirmation.

Source: SXM636.RPG -- GETREC subroutine: CHAIN SXMSDH by ES#; the found
branch fills all screen areas; the not-found branch zeros and blanks every
detail field, MOVEL ERR,2 to the error line, SETON indicator 21, GOTO START.

### BR-006: The screen displays the full schedule for the selected batch

For the selected batch the screen shows, from the schedule master and its
lookups:

- Centre name (from the school master for the schedule's school; blank when
  the school has no master record) and the schedule date (converted from
  year-month-day to day/month/year);
- the studio number;
- the examination code and examination name (from the exam master for the
  schedule's exam number; both blank when the exam has no master record);
- the session start time and end time;
- tea break 1 start/end, lunch break start/end, tea break 2 start/end;
- the schedule status (single character) with its description looked up in
  the code table file under the table name for schedule statuses; a status
  with no table row shows a blank description;
- up to three examiner slots: for each slot the examiner reference number,
  then the resolved examiner number, type and name (BR-007);
- creation audit (user number, user name, date, time) and update audit (user
  number, user name, date, time), the dates converted to day/month/year and
  the user names looked up in the school user file (blank when the user has
  no record).

Source: SXM636.RPG -- GETREC subroutine: CHAIN SFCMST by the schedule school
(SFFRDS to the centre name); DAT507 on the schedule date; Z-ADD of studio,
times, breaks; CHAIN SGMEXM by the schedule exam number (code and name,
blanked on a miss); TBLFLD chain on table 'SXSSTS' + status (description or
blank); per-examiner chains (BR-007); CHAIN SCHUSR by the created-by and
updated-by user numbers (names or blank).

### BR-007: Examiners are resolved by type: satellite teacher or regular teacher

Each of the three examiner slots of the schedule is resolved in two steps.
First, the slot's examiner reference number is chained to the exam
enrollment file: on a hit the examiner number and a one-character type are
taken from the enrollment record; on a miss the examiner number is set to
zero and the type left blank. Second, the type decides the name lookup: type
'0' chains the satellite (licencee) teacher file and assembles the name
(first, last, other) with the shared name utility SST508; any other type
chains the regular teacher master and assembles the name the same way. A
miss in the name lookup leaves the name blank. (A slot whose enrollment
record is missing takes the non-'0' path with examiner number zero, so its
name ends up blank.)

Source: SXM636.RPG -- GETREC, three blocks for examiner slots 1-3:
CHAIN SXMENR by the slot reference (hit: resource number and type from the
enrollment record; miss: zero number, blank type); IF type = '0' -> CHAIN
SXMTCH + CALL 'SST508' (satellite names); ELSE -> CHAIN STCMST + CALL
'SST508' (teacher names); misses blank the name field. Copy-paste defect in
the second block: its satellite-teacher branch (RPG lines 282-292) assembles
the name into the FIRST slot's name area (SNAME to EXNER1) instead of the
second slot's own area (EXNER2); the second slot's name area is then left as
it was, and only the second block's regular-teacher branch writes EXNER2.

### BR-008: Cmd 03 opens a read-only detail view for a found batch

Cmd 03 (View Detail, F3) first requires a non-blank batch number (otherwise
message 01, BR-004). It then chains the schedule master: when the batch is
found, the detail program SXM542 is opened with the batch number, the exam
master's reporting time and from/to dates, the exam base number, a
one-character option set to '2' (display only -- selection not allowed) and
the exam type; the screen then re-displays. When the batch is not found,
message 02 (BR-005) is shown instead. SXM542 is not staged: what the detail
view shows and checks is Unable to determine from source code.

Source: SXM636.RPG -- key KC block: ES# IFEQ 0 -> ERR,1; CHAIN SXMSDH; the
found branch: MOVEL '2' OPT, CALL 'SXM542' with seven parameters, GOTO
START; the not-found branch: ERR,2. The comment "Display Only" sits directly
above the call.

### BR-009: Roll-up / roll-down steps through the schedule master with wrap-around

The display file maps roll-up and roll-down to their indicators. On roll-up
the program reads the next schedule record; at the end of the file it
repositions to the first record and reads it (wrap-around). On roll-down the
program reads the previous record; at the beginning of the file it
repositions past the last record and reads the last record (wrap-around). In
both cases the batch number of the record now positioned is copied into the
screen field and the screen re-displays; the normal pass then validates the
new batch and reloads the detail (BR-004/BR-005). Navigation is free-form:
there is no restriction to a single school or a single exam (see BR-015).

Source: SXM636.RPG -- indicator 88 block: READ, on end-of-data Z-ADD 0 ES# +
SETLL SXMSDH + READ, then Z-ADD SXSBCH ES#, GOTO START. Indicator 89 block:
READP, on failure MOVEL *HIVAL ES# + SETGT SXMSDH + READP, then Z-ADD SXSBCH
ES#, GOTO START. SXM636FM.DSPF -- ROLLUP(88), ROLLDOWN(89).

### BR-010: Cmd 07 (Confirm Print) hands the selected batch back to the controller

On Cmd 07 (Confirm Print, F7) -- and only after the batch number has passed
the BR-004 and BR-005 checks on that pass -- the screen program sets its
outcome code to 'KG' (confirm) and returns to the controller with the
selected batch number. The controller then submits the print job (BR-012).
Any other key (plain Enter) simply re-displays the screen after validation;
nothing is printed.

Source: SXM636.RPG -- after the GETREC fill and the (disabled) authorization
key list: NKG GOTO START; otherwise MOVEL 'KG' KEY1, END tag, SETON LR,
return. SXM636FM.DSPF -- CF07 (F7 = *INGK = Cmd 07).

### BR-011: Cmd 01 (Return) cancels without printing

Cmd 01 (Return, F1) at any time ends the screen with outcome 'KA' (cancel);
the controller sees the non-confirm outcome and ends the run without
submitting any job and without any message.

Source: SXM636.RPG -- key KA block: MOVEL 'KA' KEY1, GOTO END. SXM636CL.CLP
-- IF &KEY1 *EQ 'KA' THEN GOTO END (ENDPGM).

### BR-012: Confirm Print submits the batch print job to the configured job queue

After a confirm return, the controller reads system option 8228 through the
shared option program MENU16, which returns the job queue name; the batch
number (8-digit numeric) is converted to a character string and the batch
print job is submitted: job name SXM637, on the returned job queue, running
CALL PGM(SXM637) with the batch number as its single parameter. The controller
does not check MENU16's result: if the option returns a blank or invalid job
queue name, the submission behaves as the system default for SBMJOB with such
a queue (Unable to determine from source code). The print job itself (SXM637)
is not staged: what it prints and its layout are Unable to determine from
source code.

Source: SXM636CL.CLP -- CHGVAR &CTLQS VALUE(8228); CALL PGM(MENU16) PARM(&CTLQS
&CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL); CHGVAR &JOBQ VALUE(&CTLQAL); CHGVAR
&ES#C VALUE(&ES#); SBMJOB CMD(CALL PGM(SXM637) PARM(&ES#C)) JOB(SXM637)
JOBQ(&JOBQ).

### BR-013: After submission the job-status display is shown

Immediately after the SBMJOB, the controller calls the shared job-status
display program MSGJOBQ with the job name 'SXM637'. MSGJOBQ (staged) takes
the job name as its parameter, gets the system date (DATE10), reads the menu
control lines (MENU13) and waits for user input on its screen (MSGJOBFM). The
screen itself (MSGJOBFM) is not staged: what the job-status display shows and
how the user leaves it are Unable to determine from source code.

Source: SXM636CL.CLP -- CALL PGM(MSGJOBQ) PARM('SXM637'). Staged MSGJOBQ.CLP
-- PGM &JOBNAM; DCLF MSGJOBFM; CALL DATE10; CALL MENU13; SNDRCVF RCDFMT(SCRN1).

### BR-014: The printed report is produced outside the staged members

The staged members contain no report layout: the report content, column
layout, sorting and any per-school or per-exam filtering all live in SXM637,
which is not staged: Unable to determine from source code. The staged
evidence for the print intent is the screen legend "Cmd 07 = Confirm Print",
the module name, and the controller's SBMJOB/MSGJOBQ wiring (BR-012/BR-013).

Source: SXM636FM.DSPF legend lines; SXM636CL.CLP SBMJOB/MSGJOBQ; SXM637 not
found in staging.

### BR-015: The per-school authorization restriction is disabled in the staged source

The staged source contains a per-school authorization check that has been
commented out in both places where it existed: before Cmd 03 detail access
and in the main validation path. The remaining live code only builds the key
(internal user number from the access check + the schedule's school number)
into a key list; the chain of the school user authorization file (SCHUAL) and
the rejection with "You are not authorised to access this school." (message
03) are gone. Consequently, in the staged source, any user who passes the
program-level access check (BR-001) can view and print the schedule of ANY
school's examination batch -- there is no per-school restriction. Whether the
live system has this restriction re-implemented elsewhere is Unable to
determine from source code.

Source: SXM636.RPG -- live: KLIST KEYSTR (KFLD INNUMB, KFLD STRNO) in the
main path. Commented out (column 7 = '*' comment lines holding old code):
two blocks, one in the Cmd 03 section and one in the main path, each reading
SETOF 96 / CHAIN SCHUAL by KEYSTR / on hit MOVEL ERR,3 + SETON 21 + GOTO
START. Message 03 "You are not authorised to access this school." is defined
in the message table and is never raised by live code.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Print Licencee Exam Schedule" from the menu; the
   controller SXM636CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SXM636'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the menu control record, takes the system date
   and opens the detail screen with an empty batch number.
4. The user enters a batch number, searches one (Cmd 02, via SXM558) or steps
   through schedules with roll-up / roll-down.
5. Every pass validates: a blank batch number shows message 01 and locks the
   field; an existing batch number fills the screen with the full schedule
   (centre, date, studio, exam, times, breaks, status and description,
   examiners, audit); a non-existing batch number clears the screen and shows
   message 02.
6. Cmd 03 (View Detail) opens the read-only detail program SXM542 for a found
   batch (option "display only"); a blank or non-existing batch raises
   message 01 / 02 instead.
7. Cmd 07 (Confirm Print) with a valid batch returns the batch number and
   outcome 'KG' to the controller. Cmd 01 (Return), or Cmd 07 while a
   validation message is showing, ends the screen without printing.
8. On a confirm return, the controller reads system option 8228 (MENU16) for
   the job queue name and submits the batch print job SXM637 with the batch
   number.
9. The controller shows the job-status display for job 'SXM637' (MSGJOBQ)
   and then ends.

```mermaid
flowchart TD
    A["Menu S695: Print Licencee Exam Schedule"] --> B["Controller SXM636CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SXM636"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no print"]
    D -- "yes" --> F["Screen SXM636: empty batch number, detail areas blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I{"Cmd 02 search / Cmd 03 detail / roll-up / roll-down"}
    I -- "Cmd 02" --> J["SXM558 returns a batch number into the screen field"]
    I -- "Cmd 03, batch found" --> K["SXM542 read-only detail view, then re-display"]
    I -- "Cmd 03, blank or not found" --> M
    I -- "roll-up or roll-down" --> L["Move to adjacent schedule record with wrap-around, re-display"]
    J --> M["Validate: blank batch shows message 01; existing batch fills the detail screen; unknown batch clears the screen and shows message 02"]
    K --> M
    L --> M
    M --> N{"Cmd 07 Confirm Print pressed"}
    N -- "no" --> F
    N -- "yes" --> O["Batch number and confirm outcome returned to controller"]
    O --> P["Read system option 8228 via MENU16 for the job queue name"]
    P --> Q["SBMJOB: submit batch print job SXM637 with the batch number on that job queue"]
    Q --> R["MSGJOBQ: show the job-status display for job SXM637"]
    R --> S["End"]
```

## 6. Validation Rules

All validations run in the screen program on every screen pass after the
command handling (Cmd 02 falls through into them; Cmd 03 and roll-up /
roll-down always jump back to the display first); a failure loads the message
onto the screen error line (row 20), locks the batch number field, and
re-displays the screen. Confirm Print (Cmd 07) only takes effect on a pass in
which both checks succeed.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Batch number must be entered | Batch number blank or zero | "Examination Schedule Batch# cannot be blank !"; batch number field locked |
| V2 | Batch exists in the exam schedule master | Batch number not in SXMSDH | "Examination Schedule Batch# not exist, please check!"; all detail areas cleared; batch number field locked |

Note: the checks run in the order listed (V1 then V2) on every keypress
after command handling -- not only for Cmd 07 -- and Cmd 01 (Return) is
handled before all of them. The former V3 (per-school authorization, message
03) exists only in commented-out code (BR-015) and is not enforced.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Exam schedule (SXMSDH) | One record per examination schedule batch: school, date, studio, exam number, batch status, start/end and break times, three examiner references, created/updated audit | central entity: existence check (BR-005), source of every screen detail (BR-006), navigation order (BR-009); file definition not staged |
| Exam master (SGMEXM) | Exam number, code, name, base number, reporting time, dates, exam type | exam code/name fill (BR-006); Cmd 03 detail parameters (BR-008); file definition not staged |
| School master (SFCMST) | School number and centre name | centre name fill (BR-006); file definition not staged |
| Exam enrollment (SXMENR) | Enrollment record per examiner reference: resource number and one-character type | first step of examiner resolution (BR-007); file definition not staged |
| Satellite teacher (SXMTCH) | Licencee/satellite teacher names (first, last, other) | examiner name lookup for type '0' (BR-007); file definition not staged |
| Teacher master (STCMST) | Teacher names (first, middle/last, last/maiden) | examiner name lookup for other types (BR-007); file definition staged (other module folder) |
| School user (SCHUSR) | User number and user name | creator / updater names (BR-006); file definition staged (_SUBPROGRAMS) |
| School user authorization (SCHUAL) | User / school pairs for the per-school authorization check | referenced only by the commented-out check (BR-015); file definition not staged |
| Code table (TBLFLD) | Table name + code to description rows | schedule status description (table 'SXSSTS') (BR-006); file definition staged (_SUBPROGRAMS) |
| Menu control (MENUCTL) | Control record read once at start | screen control lines; not a gate (BR-002) |
| Print request (no physical file) | The accepted batch number + job queue option + job name | the logical output of the module (BR-010, BR-012) |

## 8. External Interfaces

### Programs Called by This Module

Controller (SXM636CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SXM636') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM636 | The selection/detail program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | Read system option 8228 (job queue name) | Available (CTLSRC, per project notes for sibling CLPs; no staged member) |
| SXM637 | The batch print program (submitted via SBMJOB) | Not found |
| MSGJOBQ | Job-status display for the submitted job | Available (CTLSRC; staged, _SUBPROGRAMS) |

Screen program (SXM636):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 (x4) | Date format conversion (DMY to YMD at start; YMD to DMY for schedule, created and updated dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM558 | Schedule batch search (Cmd 02) | Not found |
| SXM542 | Schedule detail view (Cmd 03, display only) | Not found |
| SST508 (x6) | Name assembly (first + last + other into a 40-character name) for the examiner lookups | Available (staged with real content in _SUBPROGRAMS) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM636FM | SXM636 | The detail screen (display file; declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDH | SXM636 | Exam schedule master (existence check, detail fill, navigation) | Not found (file definition not staged) |
| SGMEXM | SXM636 | Exam master (code/name fill; detail parameters) | Not found (file definition not staged) |
| SFCMST | SXM636 | School master (centre name) | Not found (file definition not staged) |
| SXMENR | SXM636 | Exam enrollment (examiner number and type per slot) | Not found (file definition not staged) |
| SXMTCH | SXM636 | Satellite teacher names (examiner type '0') | Not found (file definition not staged) |
| STCMST | SXM636 | Teacher names (examiner other types) | Available (definition staged in another module folder) |
| SCHUSR | SXM636 | School user names (created/updated by) | Available (staged, _SUBPROGRAMS) |
| TBLFLD | SXM636 | Code table (status description, table 'SXSSTS') | Available (MMSRC; staged, _SUBPROGRAMS) |
| MENUCTL | SXM636 | Control record read once at start | Available (CTLSRC; definition staged, _SUBPROGRAMS) |
| SCHUAL | SXM636 | School user authorization (commented-out check only) | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SXM636' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| View or print any school's schedule | No per-school check in the staged code | The school user authorization check (SCHUAL, message 03) is commented out (BR-015); any existing batch can be entered, viewed and printed |
| The print job itself | No password, ticket, or re-check in the staged source | SXM637 (the print program) is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SXM636' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'. The
  signed-in user ID is retrieved with RTVUSRPRF immediately before the check.
- The internal user number returned by the access check is passed to the
  screen program and is used only by the dead key list of the commented-out
  authorization check (BR-015).
- The menu control chain on the screen is not a gate (its miss indicator is
  never tested).
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Examination Schedule Batch# cannot be blank ! | Batch number left blank (or search returned nothing) |
| 2 | Examination Schedule Batch# not exist, please check! | Entered / selected batch not in the exam schedule master |
| 3 | You are not authorised to access this school. | Defined, never raised: the school user authorization check is commented out (BR-015) |

The message table declares 15 slots but defines only these three texts.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch print program not staged | SXM637 (the actual print program) is not staged; the report content, layout, sorting and any filtering are Unable to determine from source code | BR-012, BR-014; US-006 |
| Search/detail programs not staged | SXM558 (batch search) and SXM542 (detail view) are not staged; their screens and checks cannot be documented | BR-003, BR-008; US-002, US-004 |
| Per-school authorization disabled | The school user authorization check (SCHUAL, message 03) exists only in commented-out code in both places; as staged, any authorised user can view and print any school's exam schedule -- a data-exposure risk if the live system matches the staged source | BR-015; US-003, US-006 |
| Master file definitions not staged | SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-005 to BR-009 |
| Job queue option unchecked | The controller does not verify MENU16's result: a blank or invalid job queue name from system option 8228 goes straight into SBMJOB | BR-012; US-006 |
| Job-status screen unknown | MSGJOBFM (the MSGJOBQ screen) is not staged; what the user sees after submission is Unable to determine from source code | BR-013; US-006 |
| Navigation is unrestricted | Roll-up / roll-down walks the whole schedule master with wrap-around and no school, exam or status filter | BR-009; US-005 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | BR-002; US-001 |
| Staged RPG sequence-area markers corrupted | Columns 1-6 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (437 lines, 109 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM637** (and SXM558, SXM542) so the print report,
   the batch search and the detail view can be documented and tested before
   any replacement is scoped.
2. **Re-enable or deliberately retire the per-school authorization check**:
   either restore the commented-out SCHUAL check (message 03 already exists)
   or record that the restriction is intentionally removed; as staged the
   module exposes every school's exam schedules to every school user.
3. **Validate the job queue name** returned by system option 8228 before the
   SBMJOB, and surface a submission failure to the user.
4. **Remove the dead code**: the unused key list (internal user number +
   school number) left behind by the commented-out check, the unused
   work-area assignments, and the never-raised message 03 (or implement the
   check it describes).
5. **Consider a status filter on navigation** (e.g. only active schedule
   batches) so roll-up / roll-down does not walk voided or historical
   batches.
6. **Fill the screen time area** (or remove it) so the header is complete.
7. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date handling.
