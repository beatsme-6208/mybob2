# SMS To Remind Licencee Exam Sched

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the SMS To Remind Licencee Exam Sched
module (menu S690: controller program SST959CL, interactive program SST959,
display file SST959FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorised school user choose an exam schedule batch --
by exam period, and optionally by exam code and by exam centre -- and have
an SMS reminder of the exam schedule sent to the candidates of that batch.
The staged selection screen collects and validates the choice and hands the
selected exam batch to the controller; the controller then creates a
per-session work file, calls the message-building program SST960 for that
batch, and, when that program returns success, calls the shared SMS sender
SST895. Neither SST960 nor SST895 is staged, so the message-construction and
actual-SMS-sending half of the module is documented only as far as the call
wiring in the staged controller proves.

Source basis: staged members SST959CL.CLP (59 lines), SST959.RPG (357
lines), SST959FM.DSPF (117 lines) in
01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence area (columns 1-5) carries house
change markers that are stored as invalid high bytes in the staged copy
(each renders as a replacement character; the Complete Functional
Specification Appendix B listing shows them as '~'). Those markers are not comment markers;
a line is a comment only when column 7 is '*'. Ground truth verified for
SST959.RPG: 357 lines, 91 comment lines (column 7 = '*'), 0 commented-out
code lines (column 7 = '-').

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

The SMS To Remind Licencee Exam Sched menu option reminds exam candidates
about their upcoming licencee exam schedule by SMS. The user is presented
with a single selection screen. The exam period is defaulted to the current
year/month and can be edited; an exam code can be looked up with a search
command; an exam centre (school) can optionally be entered to restrict the
list. A list of matching exam schedules is then shown, each row carrying the
exam date, the exam code and name, the centre name, the batch number, the
exam start and end times, and the number of candidates in "S" status for
that batch. The user marks the row(s) to be reminded with X, may open a
detail view of a row with I, and accepts with Cmd 07.

On accept, the controller sets up a private work file for the session,
passes the selected exam batch to the message-building program SST960, and,
when that program returns OK, passes the assembled message header and work
file to the shared SMS sender SST895 (the same shared sender used by the
sibling SMS module S616 "To Inform GIRO Deduction Fail"). The screen legend
states the intent directly: "'X' - Sel rec to send SMS".

| Program | Type | Purpose |
|---|---|---|
| SST959CL | CL controller | access check (SGM580); run the selection screen; on accept create and override the per-session work members; call SST960 to build the SMS batch; call the shared SMS sender SST895 when SST960 returns OK; clean up (remove overrides, zap members) |
| SST959 | Interactive RPG | one selection screen: default and validate the exam period, exam code and exam centre; load the subfile of matching exam schedules with per-batch candidate counts; return the first X-selected batch or a cancel outcome |
| SST959FM | Display file | the selection screen (title "SMS To Remind Licencee Exam Schedule"); the subfile of exam schedules; legends Cmd 01 = Return, Cmd 02 = Search Exam, Cmd 07 = Accept, 'I' = View Details, 'X' = Sel rec to send SMS |
| SST960 | SMS message builder (called by the controller) | builds the SMS batch for the selected exam batch into the work files and returns the message header fields. Source not staged: content is Unable to determine from source code |
| SST895 | Shared SMS sender (called by the controller) | the actual SMS delivery (and logging, per the sibling module's screen notice). Source not staged: behaviour is Unable to determine from source code |

The module performs no update to any master file: it is a select-and-send
module. The staged screen program is read-only with respect to all master
files; the work files used by the send step are created and destroyed by the
controller for each session.

## 2. How to Access This Module

This module is offered as menu option "SMS To Remind Licencee Exam Sched"
(S No 690) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SST959'); a user who fails the check never sees the
screen. All subsequent work -- work file setup, message build, send -- runs
in the same interactive job: no batch job is submitted and no job-queue
announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 690) | (option number not confirmed from source) | SST959CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST959-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the SMS To Remind Licencee Exam Sched Selection Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Choose the Exam Period and Optional Filters | P0 | BR-005, BR-006, BR-007, BR-008 |
| US-003 | See the Matching Exam Schedules | P0 | BR-009 |
| US-004 | View an Exam Schedule in Detail | P1 | BR-010 |
| US-005 | Select the Exam Batch and Accept, or Cancel | P0 | BR-010, BR-011, BR-012 |
| US-006 | Have the SMS Reminder Built and Sent Automatically | P0 | BR-013, BR-014, BR-015, BR-016 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SST959'. If the check does not return OK, the controller ends
immediately: no screen, no send, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk.

Source: SST959CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SST959'; IF &CANCOD *NE 'OK' THEN GOTO ENDALL.

### BR-002: All work runs in the user's interactive job (no batch job)

Unlike listing modules that submit batch jobs, this controller never
submits a job: the selection screen, the work file setup, the message build
(SST960) and the send (SST895) all run in the user's own job. There is no
SBMJOB and no MSGJOBQ call anywhere in the staged controller.

Source: SST959CL.CLP -- no SBMJOB/MSGJOBQ statements; sequential CALL
PGM(SST959), then MBRGET/ADDMBR/ADDLFMBR and three OVRDBF overrides, then
CALL PGM(SST960), then CALL PGM(SST895).

### BR-003: The screen program resolves the user's internal user number (result unused)

At start, the screen program reads the menu control file (control record
chained; a miss does not stop the run -- the result indicator is never
tested) and looks up the signed-in user in the menu profile file. If the
user profile is not in the menu profile file, the internal user number field
is set from the menu profile user-number field; if it is found, the field is
set to zero. Either way, the field is never used anywhere else in the staged
program -- it is a dead assignment (apparently a leftover of a
user-preference feature), and the branch directions are reported exactly as
coded.

Source: SST959.RPG -- OPEN/CHAIN/CLOSE MENUCTL (miss indicator 99 never
tested); USERID CHAIN MENUPRF; on miss the profile user-number field is
copied into the internal number field, on hit zero is stored; the field is
not referenced again.

### BR-004: The exam period is defaulted to the current year/month and drives a fixed selection window

The exam period (six digits, YYYYMM) is defaulted to the current system
year/month at start. The selection window is derived from the period: from
the first day of that month to the first day plus 30 days. Whenever the
(possibly user-edited) period is valid, the window is recomputed from it;
when the period is invalid, the previous window values remain in place.

Source: SST959.RPG -- system date with century (DATE10) converted DMY to
YMD (DAT507); period default = system year/month (system date DIV 100);
window start = period x 100 + 1; window end = start + 30; the window is
recomputed in the period-valid branch on every pass.

### BR-005: The exam period is mandatory, must form a real month, and must be within the allowed year range

On every screen pass: a blank period is rejected with "Exam Period must not
be blank." A period that does not form a real calendar month (the
first-of-month date is built from it and checked by the shared calendar
validity program SGM525) is rejected with "Exam Period not valid, please
check." A period whose year is outside the configured allowed range (shared
year-range utility DAT506, which writes its own message text, "Year MUST be
within ... and ...", onto the error line) is rejected the same way with the
utility's own text shown instead of a program message. On any failure the
period field is locked and the screen re-displays.

Source: SST959.RPG -- zero test (message 1, lock indicator 21);
first-of-month construction (day 01), SGM525 validity (message 2, lock
indicator 21); DAT506 year range with the utility writing its message to
the error field (lock indicator 21).

### BR-006: Cmd 02 searches the exam code through the exam selection program

Cmd 02 (Search Exam, F2) calls the exam code selection program SXM505,
which returns the exam number into the screen field; the screen then blanks
the exam name and chains the exam master lookup file (SGMEXML1) by the
returned number. When the lookup finds the code, the program pre-fills the
exam name and the base number from the master record; when the lookup does
not find it, nothing is copied and the entered code is simply left on the
screen -- the code re-validation on the next screen pass (BR-007) then
rejects it. SXM505 is not staged: the selection screen it presents is
Unable to determine from source code.

Source: SST959.RPG -- key KB block: CALL 'SXM505' PARM WXMSNM; MOVEL blanks
to the name field; CHAIN SGMEXML1; the found (N95) branch copies the name
and base number from the master record.

### BR-007: An entered exam code must exist in the exam master

If an exam code is present, it is chained to the exam master lookup file on
every screen pass. A miss is rejected with "Exam Code does not exist,
please check." and the code field is locked. A hit fills the exam name and
the base number displayed on the screen; the base number is later passed to
the detail program. When no code is entered, the exam filter is simply not
applied to the list.

Source: SST959.RPG -- blank check, CHAIN SGMEXML1, miss branch message 3 +
lock indicator 22; hit branch copies the exam number, name and base number
into the screen fields.

### BR-008: An entered exam centre must exist in the school master

The exam centre (school number) is optional. When it is entered (non-zero),
it is chained to the school master on every screen pass; a miss is rejected
with "Exam centre not valid, please check." and the centre field is locked;
a hit fills the centre name displayed beside the field. When no centre is
entered, the centre filter is not applied to the list.

Source: SST959.RPG -- zero test, CHAIN SFCSTR, miss branch message 8 + lock
indicator 23; hit branch copies the school name.

### BR-009: The subfile of matching exam schedules is rebuilt whenever any input field changes

Whenever any input field is changed (the display file's change indicator),
the list is reloaded: the schedule file is positioned at the window start
date and scanned sequentially. A schedule row is listed only when all of
the following hold: its school exists in the school master; its schedule
status is 'S'; its date is on or before the window end (period first day +
30 days); and, when an exam code has been entered, the row's exam matches
the entered code; and, when an exam centre has been entered, the row's
school matches the entered centre. Each listed row shows: the exam date
(dd/mm/yyyy), the exam code and name (from the exam master), the centre
name (from the school master), the batch number, the exam start and end
times, and the candidate count -- the number of candidate records in 'S'
status for that batch in the candidate file.

Source: SST959.RPG -- change-indicator block re-enters the reload
subroutine; SETLL on the window start date; per-row school chain, status
test, date test, exam filter and centre filter; row fill including the
candidate count loop (only status 'S' rows counted).

### BR-010: The selection column accepts X (select), I (view detail) or blank

On every screen pass each subfile row's selection column is checked:
anything other than X, I or blank is cleared (the row is updated) and
"Please key in X=SELECT and I=VIEW Detail only." is shown. An 'I' opens the
exam schedule detail program SXM542 for that row, passing the batch, the
reporting time, the from and to dates, the base number, a one-character
option set to '2' (view, selection not allowed) and the exam type; the
selection mark is then cleared. SXM542 is not staged: what the detail view
shows is Unable to determine from source code. An 'X' marks the row for the
SMS reminder (it is counted internally).

Source: SST959.RPG -- per-row chain loop; invalid-mark branch (message 6,
clear, update); 'I' branch (option '2', CALL 'SXM542' with the seven
parameters, clear, update); 'X' counter.

### BR-011: Cmd 07 (Accept) hands back the first X-selected exam batch

On Cmd 07 (Accept, F7), the rows are walked in order and the first row still
marked 'X' determines the outcome: its batch number is returned to the
controller and the status is set to OK. If the user has marked several
rows, only the first selected row is returned (the internal count of X
marks is never used to accept more than one). If no row is marked 'X', the
program exits with the non-OK status and nothing is sent; the defined
message "No Records available for select, please check." is never raised
for this case.

Source: SST959.RPG -- key KG branch: row loop, first SEL = 'X' copies the
batch into the return field, sets status OK and returns; the X counter and
message 7 are defined but never assigned.

### BR-012: Cmd 01 (Return) cancels without sending

Cmd 01 (Return, F1) at any time ends the module with the non-OK status; the
controller then ends the run without creating work members or calling the
send programs.

Source: SST959.RPG -- key KA branch returns with the initial (non-OK)
status; SST959CL.CLP -- IF &CANCO2 *NE 'OK' THEN GOTO ENDALL.

### BR-013: Accept makes the controller build a per-session work file and call the message builder

After an OK return, the controller obtains a free member name (MBRGET),
adds it to the SMS batch list file (WRKLBL), adds it as the logical member
(WRKLBLL1) and to the message text file (WRKFIL), overrides all three files
to that member (shared), and calls the message-building program SST960 with
the selected batch. SST960 returns the message header fields (message
source, 6 chars; message type, 3 chars; reference source, 1 char; school
number, 3 digits; two message text fields, 256 and 203 chars) and a status.
If the status is not OK, the send step is skipped and the controller goes
straight to cleanup. What SST960 assembles -- the per-candidate rows, the
per-recipient message text, the recipient (mobile number) resolution, and
the hardcoded message template number 29 noted in the screen program's
header -- is Unable to determine from source code (SST960 not staged).

Source: SST959CL.CLP -- MBRGET/ADDMBR('WRKLBL')/ADDLFMBR('WRKLBLL1'
'WRKLBL')/ADDMBR('WRKFIL')/three OVRDBF (SHARE(*YES)); CALL PGM(SST960)
PARM(&BATCH &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3); IF
*NE 'OK' GOTO END. SST959.RPG header note: "Hard code message template
number 29".

### BR-014: The shared SMS sender is called only when the build succeeded

When SST960 returned OK, the controller calls the shared SMS sender SST895
with the returned message header (message source, type, school, reference
source, and the two text fields) against the overridden work files. SST895
is the same shared sender used by the sibling module S616 (To Inform GIRO
Deduction Fail), where the screen notice confirms that all sent SMS are
logged. The send and logging behaviour itself is Unable to determine from
source code (SST895 not staged); the controller does not check SST895's
result.

Source: SST959CL.CLP -- CALL PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH
&REFSRC &MSGTX1 &MSGTX2); no result check afterwards.

### BR-015: The controller always cleans up on every path after the work file was created

After the send step (or when the build failed), the controller removes all
file overrides and zaps the three work members, so the session leaves no
residue. The two early-exit paths (failed access check, or the screen
returning non-OK) occur before any member is created, so nothing needs
cleaning there.

Source: SST959CL.CLP -- END label: DLTOVR FILE(*ALL); ZAPMBR ('WRKLBLL1',
'WRKLBL', 'WRKFIL'); the early paths jump to ENDALL (ENDPGM) before the
member-creation block.

### BR-016: The SMS content and template are defined outside the staged members

The staged members contain no SMS text: the message template (the screen
program's header states template number 29 is hardcoded), the per-candidate
message assembly, the recipient (mobile number) resolution and the delivery
mechanism all live in SST960 and SST895, which are not staged: Unable to
determine from source code. The staged evidence for the send intent is the
screen legend "'X' - Sel rec to send SMS", the module name, and the
controller's SST960/SST895 call chain.

Source: SST959FM.DSPF legend lines; SST959CL.CLP call chain; SST960/SST895
not found in staging.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "SMS To Remind Licencee Exam Sched" from the menu; the
   controller SST959CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SST959'). If the check does not return OK, the run ends
   silently.
3. The selection screen program chains the menu control record, looks up
   the user profile, takes the system date, defaults the exam period to the
   current year/month, and loads the subfile of matching exam schedules for
   the period window.
4. The user confirms or edits the exam period, optionally searches an exam
   code (Cmd 02, via SXM505) and optionally enters an exam centre. Any
   field change rebuilds the subfile; every pass validates the period, the
   code and the centre, showing errors and locking the failing field.
5. The user marks row(s) with 'X' (select for SMS) and may mark a row 'I'
   to open its detail view (SXM542).
6. Cmd 07 (Accept) with at least one X mark returns the first X-selected
   exam batch to the controller with status OK. Cmd 01 (Return), or Cmd 07
   with no X mark, ends the screen with a non-OK status and nothing is
   sent.
7. On OK, the controller creates and overrides the per-session work
   members (WRKLBL/WRKLBLL1/WRKFIL) and calls SST960 with the selected
   batch; SST960 builds the SMS batch and returns the message header and a
   status.
8. If SST960 returned OK, the controller calls the shared SMS sender
   SST895 (behaviour: Unable to determine from source code). If SST960 did
   not return OK, the send step is skipped.
9. The controller removes all overrides and zaps the three work members,
   then ends.

```mermaid
flowchart TD
    A["Menu S690: SMS To Remind Licencee Exam Sched"] --> B["Controller SST959CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST959"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no send"]
    D -- "yes" --> F["Screen SST959: period defaulted to current YYYYMM, subfile loaded for the period window"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: non-OK status, nothing sent"]
    G -- "no" --> I["Validate period, exam code, exam centre; rebuild subfile on any field change"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept with an X-selected row"}
    K -- "no X selected" --> H
    K -- "yes" --> L["First X batch returned to controller with status OK"]
    L --> M["Create and override per-session work members WRKLBL, WRKLBLL1, WRKFIL"]
    M --> N["CALL SST960 with the selected batch: build SMS batch and message header"]
    N --> O{"SST960 status OK"}
    O -- "no" --> P["Skip send, go to cleanup"]
    O -- "yes" --> Q["CALL SST895 shared SMS sender with the message header: behaviour Unable to determine from source code"]
    Q --> P
    P --> R["Cleanup: remove overrides, zap work members, end"]
```

## 6. Validation Rules

All validations run in the screen program on every screen pass; a failure
loads the message onto the screen error line, locks the affected field, and
re-displays the screen. Accept (Cmd 07) takes effect only after a pass in
which every check succeeds and an X mark is present.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Exam period must be entered | Period blank | "Exam Period must not be blank."; period locked |
| V2 | Period forms a real calendar month | First-of-month date checked by SGM525 | "Exam Period not valid, please check."; period locked |
| V3 | Period year within allowed range | DAT506 on the derived date | Utility's own message ("Year MUST be within ... and ..."); period locked |
| V4 | Exam code exists (when entered) | Code not in exam master SGMEXML1 | "Exam Code does not exist, please check."; code locked |
| V5 | Exam centre exists (when entered) | School not in school master SFCSTR | "Exam centre not valid, please check."; centre locked |
| V6 | Selection column valid | Mark other than X, I or blank | "Please key in X=SELECT and I=VIEW Detail only."; mark cleared |

Note: the checks run in the order listed (V1-V3 on the period, V4 on the
code, V5 on the centre) on every keypress after the screen display -- not
only for Cmd 07 -- then the subfile row checks (V6 and the I/X handling),
and only then the Cmd 07 test itself.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Exam schedule (SXMSDHL3) | One row per scheduled exam session: school, date, status, exam, batch, start/end times | subfile source and filter set (BR-009); file definition not staged |
| Exam candidate (SXMSDD) | Candidate rows per exam batch with a status | per-row candidate count, status 'S' only (BR-009); file definition not staged |
| Exam master (SGMEXM, lookup via SGMEXML1) | Exam code, name, base number, reporting time, exam type | Cmd 02 lookup (BR-006), code validation (BR-007), row fill, detail parameters (BR-010); file definitions not staged |
| School master (SFCSTR) | School/centre number and name | centre validation (BR-008), row fill (BR-009); file definition not staged |
| SMS batch list (WRKLBL, logical WRKLBLL1) | Per-candidate SMS batch rows built by SST960 on accept | work file for the send step (BR-013/BR-014); content not staged |
| SMS batch text (WRKFIL) | Per-recipient message text built by SST960 on accept | work file for the send step; content not staged |
| Menu control (MENUCTL) | Control record read once at start | screen control line; not a gate (BR-003) |
| Menu profile (MENUPRF) | Signed-in user profile to internal user number | dead assignment (BR-003) |

## 8. External Interfaces

### Programs Called by This Module

Controller (SST959CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SST959') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST959 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MBRGET | Free work member name for the session | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDMBR | Add the work member to WRKLBL and to WRKFIL | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDLFMBR | Add the logical member WRKLBLL1 | Not found |
| SST960 | SMS message builder for the selected exam batch | Not found |
| SST895 | Shared SMS sender | Not found |
| ZAPMBR | Zap the three work members on cleanup | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |

Screen program (SST959):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start; YMD to DMY for the period check and the row dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM505 | Exam code selection (Cmd 02) | Not found |
| SGM525 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | Date year-range validation (supplies its own message) | Available (staged with real content in _SUBPROGRAMS) |
| SXM542 | Exam schedule detail view ('I' mark) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST959FM | SST959 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDHL3 | SST959 | Exam schedule rows (subfile source) | Not found (file definition not staged) |
| SXMSDD | SST959 | Candidate rows per batch (candidate count) | Not found (file definition not staged) |
| SGMEXML1 | SST959 | Exam master lookup by exam number | Not found (file definition not staged) |
| SGMEXM | SST959 | Exam master record (detail parameters) | Not found (file definition not staged) |
| SFCSTR | SST959 | School/centre master | Not found (file definition not staged) |
| MENUCTL | SST959 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| MENUPRF | SST959 | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| WRKLBL / WRKLBLL1 / WRKFIL | SST959CL (overrides); SST960, SST895 (use) | Per-session SMS work files | Not found (file definitions not staged; used by many staged SMS modules) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SST959' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter any exam centre | The school must exist in the school master | No per-school authorization check exists in the staged code; any existing centre can be entered, listed and selected |
| The send step itself | No password, ticket, or re-check in the staged source | The build (SST960) and send (SST895) programs are not staged: their internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SST959' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- The menu control chain on the screen is not a gate (its miss indicator is
  never tested).
- The error text "You are not authorised to access this exam centre
  records." is defined in the program's message table but is never raised in
  the staged members; such a check would live in an unstaged program, if at
  all: Unable to determine from source code.
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Exam Period must not be blank. | Period left blank |
| 2 | Exam Period not valid, please check. | The period does not form a real calendar month (SGM525 failure) |
| 3 | Exam Code does not exist, please check. | Entered code not in the exam master |
| 4 | Reporting Time must not be blank. | Defined, never raised in the staged members (reporting time belongs to the exam master / detail program) |
| 5 | Reporting Time must not be >= 60 minutes. | Defined, never raised in the staged members |
| 6 | Please key in X=SELECT and I=VIEW Detail only. | Invalid selection mark on a subfile row |
| 7 | No Records available for select, please check. | Defined, never raised: an accept with no X mark simply exits with the non-OK status |
| 8 | Exam centre not valid, please check. | Entered centre not in the school master |
| 9 | You are not authorised to access this exam centre records. | Defined, never raised in the staged members |

In addition, the shared year-range utility (DAT506) supplies its own message
text (pattern "Year MUST be within ... and ..." with the configured
from/to years inserted) for year-range failures; that text is displayed on
the screen error line.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| SMS send half not staged | SST960 (message build, template 29, per-candidate assembly, recipient resolution) and SST895 (delivery and logging) are not staged; every aspect of the send step is Unable to determine from source code | BR-013, BR-014, BR-016; US-006 |
| Detail/search programs not staged | SXM505 (exam code search) and SXM542 (schedule detail) are not staged; their screens and checks cannot be documented | BR-006, BR-010; US-002, US-004 |
| Master file definitions not staged | SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-006 to BR-009 |
| Only the first X mark is honoured | Several rows can be marked X, but the first one in row order is the only batch returned; the X count is computed but never used, and the "No Records available for select" message is never shown | BR-011; US-005 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-005 to BR-008 |
| No page navigation on the subfile | The subfile holds 12 rows (11 displayed) and the reload walks the whole qualifying set, but no paging command is defined and the subfile record number is reset to the first row on each reload; rows beyond the first page are not reachable on screen | BR-009; US-003 |
| User profile result dead | The MENUPRF lookup result is assigned (miss: from the profile field; hit: zero) and never used; the MENUCTL chain is not a gate | BR-003 |
| Send result not checked | The controller does not check SST895's result; a failed send is invisible to this module as coded | BR-014; US-006 |
| No error handling around work file setup | No check after MBRGET/ADDMBR/ADDLFMBR/OVRDBF; a failed setup surfaces as a system message outside this module's control | BR-013; US-006 |
| Exam-period first-of-month construction overlaps | As staged, the date-build subfields overlap (TEMMM spans columns 1-60, TEMDD spans columns 7-80 of the 80-digit date field), so writing day 01 into TEMDD overwrites the year-month digits previously written into TEMMM; under literal column semantics the derived date would be 00000001 (invalid) and the validity check (message 2) would fail for every period. The identical idiom exists in the working sibling module SFC809 (680), so the staged layout is most likely a staging artifact and the live system treats the date as the first of the entered month. Actual runtime behaviour: Unable to determine from source code | BR-004, BR-005; US-002 |
| Staged RPG sequence-area markers corrupted | Columns 1-5 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (357 lines, 91 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SST960 and SST895** (or confirm SST895's behaviour
   from the sibling SMS modules) so the SMS pipeline -- template 29,
   per-candidate message assembly, recipient resolution, delivery and
   logging -- is documented before any replacement is scoped.
2. **Honour or restrict multi-selection**: either send all X-marked batches
   or force a single selection, and raise the existing "No Records available
   for select, please check." message when accept is pressed with no X.
3. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
4. **Remove the dead code**: the unused user-profile assignment, the
   untested menu-control chain, and the four never-raised messages (or
   implement the checks they describe, e.g. the centre authorization of
   message 9).
5. **Add paging** (or limit the reload to one page) so more than 11
   qualifying schedules can be selected.
6. **Check the result of the send program** and surface a send failure to
   the user.
7. **Replace the shared date utilities** (DATE10, DAT507, SGM525, DAT506)
   and the overlapping-subfield date construction with native IBM i date
   handling.
