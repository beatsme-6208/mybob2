# SMS To Cancel Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S691 |
| Menu name | SMS To Cancel Exam Schedule |
| Entry program (CLP) | SST593CL |
| Interactive program | SST593 |
| Display file | SST593FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule |
| Document date | 2026-12-21 |
| Companion module | S690 "SMS To Remind Licencee Exam Sched" (SST959) -- same screen-and-controller family; this module is the "cancel exam schedule" SMS variant with a candidate-counted listing |

---

## About This Document

This wiki describes, in business language, what the "SMS To Cancel Exam Schedule"
menu option (S691) does, the rules it enforces, and where its limits are. It is
written for business stakeholders and for the team that will replace or modernise
the AS/400 (IBM i) application. Every rule carries a source-evidence line pointing
at the staged source members (SST593CL.CLP, SST593.RPG, SST593FM.DSPF). Statements
that the staged source cannot prove are written exactly as "Unable to determine
from source code."

This module is a sibling of S690 (SST959, "SMS To Remind Licencee Exam Sched").
Both use the same controller pattern: an access check, one interactive selection
screen, a per-session work file, an SMS message-building program (SST594 here,
SST960 there) and a shared SMS sender (SST895 in both). The main business
differences in this module are: the listing only shows exam schedules that still
have at least one candidate (candidate count per batch, BR-010), the centre
status filter keeps every status except 'C' (whereas the sibling keeps only
'S'), and the SMS purpose is to inform candidates that the exam schedule is
cancelled (header note: hardcoded message template number 52).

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

This module lets an authorized school user send an SMS to the candidates of an
exam schedule batch to inform them that the exam schedule is cancelled.

The user picks the exam period (year/month) and optionally narrows the search by
exam code and exam centre. A subfile lists the matching exam schedule batches:
exam date, exam name, exam code, centre name, batch number, start and end times,
and the number of candidates of that batch that are still in an active status.
Batches without any such candidate do not appear in the list at all.

The user marks the row(s) to notify with X, may open a row's detail with I, and
accepts with Cmd 07. The batch number of the first X-marked row is handed back
to the controller, which then builds the SMS message batch for that batch (via
the message-building program SST594) into a private per-session work file and
hands the work file to the shared SMS sender (SST895). The actual SMS text and
delivery live in SST594 and SST895, whose sources are not staged: what is
assembled and how it is delivered is Unable to determine from source code.

The module writes no master data. It creates three per-session work file
members, and always removes them again before finishing. No other batch job is
submitted anywhere in the staged controller.

## 2. How to Access This Module

- Menu: Music School Administration, option S691 "SMS To Cancel Exam Schedule".
- The menu invokes the controller SST593CL, which first runs the standard
  school-user program access check (program SGM580) with the user group
  'SCH', minimum access level 1, and the program name 'SST593' (the module's
  own program name -- no cross-naming quirk).
- If the access check does not return 'OK', the module ends immediately without
  showing any screen.
- The selection screen (program SST593, display file SST593FM) is then shown.
  The screen header reads " SMS To Inform Exam Schedule Cancelled  " and shows
  the program tag 'SST593', the current date and time.
- All steps (screen, work file setup, message build, send) run in the user's
  own interactive job.

## 3. User Stories

See the standalone document `SST593-User-Stories.md` for full acceptance
criteria. Summary:

- US-001 | Enter the module securely (menu entry, access gate)
- US-002 | Browse exam schedule batches for an exam period
- US-003 | Narrow the list by exam code and exam centre
- US-004 | See, per batch, how many candidates are still active
- US-005 | Mark a batch to cancel-notify and confirm
- US-006 | View a batch's detail without selecting it
- US-007 | Retry when the SMS build fails
- US-008 | Leave the module without sending

## 4. Business Rules

### BR-001: Only authorized school users can reach the screen
Before any screen is shown, the controller retrieves the signed-in user and
calls the school-user access check (SGM580) with user group 'SCH', minimum
access level 1, inner-number 0 and program name 'SST593'. If the check does not
return 'OK', the controller ends the program immediately; no screen is shown
and no SMS is prepared.
Source: SST593CL.CLP lines 10-11, 27-31 (RTVUSRPRF; CALL PGM(SGM580)
PARM('SCH' ... &MINLVL=1 &INNBR=0 &PRGNM='SST593'); IF &CANCOD *NE 'OK'
GOTO ENDALL).

### BR-002: The exam period defaults to the current year/month
On entry, the system date (with century) is fetched and the exam period field
is defaulted to its YYYYMM part. The user may edit it; every validation rule in
this section re-runs each time the search action is performed.
Source: SST593.RPG lines 48-66 (DATE10 call; DAT507 conversion; exam-period
field = system date divided by 100; window start = period x 100 + 1, window
end = start + 30).

### BR-003: The exam period is required
If the exam period is zero (blank) when the search runs, the module displays
the message "Exam Period must not be blank." and locks the exam period field
(redisplay with the error indicator set).
Source: SST593.RPG lines 106-109 (exam period IFEQ *ZERO: error text 1,
SETON 21, GOTO START); SST593.RPG line 361 (message text 1).

### BR-004: The exam period must form a real calendar month
The module builds the first day of the entered month from the period (a
first-of-month date) and checks it with the shared calendar validator (SGM525).
If the derived date is not a valid calendar date, the message "Exam Period not
valid, please check." is displayed and the exam period field is locked. (As
staged, the date-build subfields overlap -- see Known Gaps; the intended
behaviour is to validate the first day of the entered month, as in the working
sibling modules.)
Source: SST593.RPG lines 27-31 (date-build subfields TEMDAT/TEMMM/TEMDD),
lines 111-133 (build first-of-month date; CALL SGM525; on failure error text
2 + lock).

### BR-005: The exam period year must be within the allowed year range
The derived first-of-month date is also checked with the shared year-range
validator (DAT506). If the year is outside the configured range, the
DAT506-supplied message (year range text) is displayed and the exam period
field is locked. The configured range itself is held by the utility and is
Unable to determine from source code (DAT506 not staged).
Source: SST593.RPG lines 134-143 (CALL DAT506 on the derived date; on failure
SETON 21 + re-display).

### BR-006: The search window is the period's first day plus 30 days
The listing covers exam dates from the first day of the period month to the
first day plus 30 days. Exam schedules dated after the end of that window are
not listed.
Source: SST593.RPG lines 59-66 and 145-150 (window start = period x 100 + 1;
window end = start + 30); lines 288-290 (row skipped when its exam date is
greater than the window end).

### BR-007: The exam code is optional and, if entered, must exist
Cmd 02 (Search Exam) runs the exam-code selection program (SXM505), which fills
the exam code field. If a code is present, it must exist in the exam master;
otherwise "Exam Code does not exist, please check." is displayed and the exam
code field is locked. A valid code restricts the listing to that exam code,
shows the exam name on the screen, and carries the code's school number for
the detail view.
Source: SST593.RPG lines 91-102 (CALL SXM505; chain to exam master) and
lines 154-171 (chain on exam code; miss: error text 3 + lock; hit: exam name,
school number); line 363 (message text 3); lines 292-295 (exam-code filter on
listing).

### BR-008: The exam centre is optional and, if entered, must exist
If an exam centre is entered, it must exist in the exam centre master;
otherwise "Exam centre not valid, please check." is displayed and the exam
centre field is locked. A valid centre restricts the listing to that centre
and shows the centre name on the screen.
Source: SST593.RPG lines 173-183 (chain on centre; miss: error text 8 + lock;
hit: centre name); line 368 (message text 8); lines 297-300 (centre filter on
listing).

### BR-009: The subfile lists matching exam schedule batches
The listing starts at the window start date in the exam schedule header file
and, row by row, keeps a schedule only if: its exam centre exists in the
centre master; its centre status is not 'C'; its exam date is on or before the
window end; it matches the exam code filter (if one is set); and it matches
the exam centre filter (if one is set). Each listed row shows the exam date,
exam code and name, centre name, batch number, start time, end time and the
candidate count.
Source: SST593.RPG lines 261-354 (NEWOPT/LDSFLE subroutines: sequential scan
from the window start; skip conditions at lines 281-300; field loading at
lines 302-324).

### BR-010: Only batches that still have an active candidate are listed
For every candidate row of a batch whose candidate status is 'C', the module
looks up the candidate's exam application and counts it when the application
status is 'A' or 'S'. A schedule row is displayed only when that count is
greater than zero -- batches with no such candidate are hidden entirely.
Source: SST593.RPG lines 325-347 (candidate-count loop over the detail file by
batch; application status check; row shown only when CAND# > 0).

### BR-011: Row actions are I (view) and X (select for SMS)
On each listed row the user may key I to open the batch detail (read-only,
via the detail program SXM542) or X to mark the batch for the SMS send. Any
other entry resets the row's marker and displays "Please key in X=SELECT and
I=VIEW Detail only." The view call passes an option flag meaning the detail is
for viewing only (selection is not allowed from that path).
Source: SST593.RPG lines 205-237 (per-row processing; invalid marker: error
text 6; 'I': option flag set and CALL SXM542; 'X': count); line 366 (message
text 6).

### BR-012: Accept returns the first X-marked batch; an empty selection ends silently
On Cmd 07 (Accept), the module scans the subfile for the first row marked X.
If found, the batch number of that row is returned to the controller together
with status 'OK'. If no row is marked X, the module ends without a selection
(status stays non-OK) and the controller ends the job. The message "No Records
available for select, please check." is defined in the program's message table
but is never displayed by the staged code, so an empty acceptance is not
flagged to the user.
Source: SST593.RPG lines 241-256 (second pass: first SEL = 'X' copies the batch
and sets status 'OK', GOTO END; otherwise SETON LR + RETRN); line 367 (message
text 7, never assigned); SST593CL.CLP lines 35-36 (non-OK ends the job).

### BR-013: Accept makes the controller build a per-session work file and call the SMS builder
After an 'OK' return, the controller obtains a free work member name (MBRGET),
adds it to the SMS batch list file (WRKLBL) as a logical member (WRKLBLL1) and
to the SMS message text file (WRKFIL), overrides all three files to that
member with shared access, and calls the SMS message builder SST594 with the
selected batch and the message header fields. What SST594 assembles (per-
candidate rows, per-recipient text, mobile-number resolution, the hardcoded
message template number 52 noted in the screen program's header) is Unable to
determine from source code (SST594 not staged).
Source: SST593CL.CLP lines 38-49 (MBRGET/ADDMBR('WRKLBL')/ADDLFMBR('WRKLBLL1'
'WRKLBL')/ADDMBR('WRKFIL')/three OVRDBF (SHARE(*YES)); CALL PGM(SST594)
PARM(&BATCH &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3)); SST593.RPG
header line 9 (template number 52 note).

### BR-014: A successful build is handed to the shared SMS sender
When the SMS builder returns 'OK', the controller calls the shared SMS sender
SST895 with the message header fields and the school number. SST895 is the
same shared sender used by the sibling module S690 and by other SMS modules.
Its source is not staged: the delivery mechanism, logging and the return
status (which the controller does not check) are Unable to determine from
source code.
Source: SST593CL.CLP lines 47-51 (IF &CANCO3 *NE 'OK' THEN GOTO END; CALL
PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2)); no
subsequent test of SST895's outcome in the staged CLP.

### BR-015: A failed build re-displays the selection screen for a retry
If the SMS builder does not return 'OK', the controller still performs the
cleanup (remove overrides, zap work members) and then goes back to the
selection screen so the user can adjust the selection and try again. The
module does not stop on a build failure.
Source: SST593CL.CLP lines 49 (GOTO END on non-OK), 53-58 (END cleanup; IF
&CANCO3 *NE 'OK' GOTO SCREEN1).

### BR-016: Every path after work-file creation ends with full cleanup
Whether the build succeeded or failed, the controller removes all file
overrides (DLTOVR FILE(*ALL)) and deletes the three work members (ZAPMBR on
WRKLBLL1, WRKLBL, WRKFIL) before the job ends. There is no MONMSG or other
error handler in the controller, so cleanup is guaranteed only when the
programs it calls return normally.
Source: SST593CL.CLP lines 53-60 (END label; ENDALL: ENDPGM; no MONMSG).

### BR-017: The user-profile lookup is computed but never used
The screen program chains the menu control file and the user preference file
for the signed-in user and derives an internal user number (menu user number
plus 50 when no preference record exists, otherwise zero). That value is never
referenced anywhere else in the program -- a dead assignment, apparently a
leftover of the program family this module was copied from.
Source: SST593.RPG lines 40-46 (CHAIN MENUCTL; CHAIN MENUPRF on the job user;
N95: Z-ADD menu-user plus 50; 95: Z-ADD 0); INUSR# is never read again in the
staged program.

### BR-018: The SMS content and delivery live outside the staged source
The screen program's header note records that the SMS message template number
is hardcoded (52). The template number, the message text, the per-recipient
mobile-number resolution, the delivery and the logging all live in the
unstaged programs SST594 and SST895: Unable to determine from source code.
Source: SST593.RPG header line 9 (NOTE: Hard code message template number 52);
SST594/SST895 have no staged source anywhere in 01_SOURCE_FILE.

### BR-019: The module runs entirely in the user's interactive job
There is no SBMJOB and no MSGJOBQ anywhere in the staged controller: the
selection screen, the work file setup, the message build and the send all run
in the user's own job. The module does not submit a batch job.
Source: SST593CL.CLP (full listing, 60 lines -- no SBMJOB, no MSGJOBQ).

### BR-020: The screen re-validates and reloads on every keystroke
All validations (period, code, centre) and the subfile reload re-run each time
the screen returns control (on every key the user presses that the program
does not specifically handle), and the accept test (F7) is also evaluated on
every pass. For large exam periods this means repeated full scans of the
schedule file on each keystroke.
Source: SST593.RPG lines 75-87 (START tag loop), 104-183 (validations inside
the loop), 239 (accept test NKG inside the loop).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A["Menu S691: SMS To Cancel Exam Schedule (SST593CL)"] --> B["RTVUSRPRF: get signed-on user"]
  B --> C["CALL SGM580: school user access check, group SCH, min level 1, PRGNM SST593"]
  C --> D{"Access code OK"}
  D -- "no" --> Z1["ENDPGM: no screen, no action"]
  D -- "yes" --> E["CALL SST593: selection screen, batch and status returned"]
  E --> F{"Screen status"}
  F -- "not OK: F1 cancel or accept with no X row" --> Z2["ENDPGM"]
  F -- "OK: F7 with an X row" --> G["MBRGET free member; ADDMBR and ADDLFMBR; OVRDBF WRKLBL, WRKLBLL1, WRKFIL"]
  G --> H["CALL SST594: build SMS batch into work files"]
  H --> I{"SST594 status OK"}
  I -- "yes" --> K["CALL SST895: shared SMS sender, behaviour unstaged"]
  I -- "no" --> J["Cleanup: remove all overrides; delete 3 work members"]
  K --> J
  J --> L{"SST594 status"}
  L -- "OK" --> Z3["ENDPGM: done"]
  L -- "not OK" --> E
```

## 6. Validation Rules

| # | Rule | When checked | Failure message (as worded in the program) |
|---|---|---|---|
| V1 | Access: signed-in user has school authority level at least 1 for program SST593 | before the screen, once per job | handled inside SGM580; the controller simply ends the job |
| V2 | Exam period is not blank | each search pass | "Exam Period must not be blank." |
| V3 | Exam period forms a valid calendar month (first-of-month date valid) | each search pass | "Exam Period not valid, please check." |
| V4 | Exam period year within the configured range | each search pass | message text supplied by DAT506 (range not staged) |
| V5 | Exam code, if entered, exists in the exam master | each search pass | "Exam Code does not exist, please check." |
| V6 | Exam centre, if entered, exists in the centre master | each search pass | "Exam centre not valid, please check." |
| V7 | Row marker is X or I only | per row, on accept pass | "Please key in X=SELECT and I=VIEW Detail only." |

Notes: the empty-selection message ("No Records available for select, please
check.") is defined but never shown (BR-012); two reporting-time messages are
defined but never used (they belong to the copied sibling's detail options).

## 7. Data Entities

Business names with the physical file name in parentheses. File layouts beyond
the fields used by this module are Unable to determine from source code (no
file DDS staged).

| Business entity | Physical file | Role in this module |
|---|---|---|
| Exam schedule batch (SXMSDHL3) | Exam schedule header listing view | source of the subfile rows: batch, exam code, centre, exam date, times |
| Exam candidate detail (SXMSDD) | Candidate detail rows per batch | candidate count per batch (status 'C') |
| Exam candidate application (SXMEAP) | Candidate application status | status 'A'/'S' counted per candidate |
| Exam master (SGMEXML1 / SGMEXM) | Exam code master and its listing view | exam code validation, exam name, school number |
| Exam centre (SFCSTR) | Exam centre master | centre validation, centre name, centre status, station name |
| Menu control (MENUCTL) | Menu control file | chained once on entry (no gate effect) |
| User preference (MENUPRF) | User preference file | chained on the job user; result unused (BR-017) |
| SMS batch list (WRKLBL / logical WRKLBLL1) | Per-session work file | SMS batch rows built by SST594 on accept; content not staged |
| SMS batch text (WRKFIL) | Per-session work file | Per-recipient message text built by SST594; content not staged |
| Display file (SST593FM) | Screen layout | 3 record formats: subfile rows, control screen, legend screen |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST593CL | School user access check (group SCH, min level 1, PRGNM 'SST593') | Available (staged; SCSRC) |
| SST593 | SST593CL | Interactive selection screen | Available (this module) |
| MBRGET | SST593CL | Free work member name for the session | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ADDMBR | SST593CL | Add the work member to WRKLBL and to WRKFIL | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ADDLFMBR | SST593CL | Add the logical member WRKLBLL1 | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ZAPMBR | SST593CL | Delete the three work members at the end | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SST594 | SST593CL | SMS message builder for the selected batch | Not found |
| SST895 | SST593CL | Shared SMS sender | Not found |
| DATE10 | SST593 | System date with century | Available (CTLSRC) |
| DAT507 | SST593 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| SXM505 | SST593 | Exam code search popup (Cmd 02) | Not found |
| SGM525 | SST593 | Calendar validity of the derived first-of-month date | Not found |
| DAT506 | SST593 | Year-range check on the derived date | Not found |
| SXM542 | SST593 | Batch detail view for I-selected rows (view-only option) | Not found |

### Database Files Used

| File | Use |
|---|---|
| SXMSDHL3 | Exam schedule header listing view (subfile source, sequential scan from window start) |
| SXMSDD | Candidate detail per batch (counted) |
| SXMEAP | Candidate application status (A/S counted) |
| SGMEXML1 / SGMEXM | Exam code master (validation, name, school number) |
| SFCSTR | Exam centre master (validation, names, status) |
| MENUCTL | Menu control (chained once) |
| MENUPRF | User preference (chained on job user) |
| WRKLBL / WRKLBLL1 / WRKFIL | Per-session work files (created and deleted each run) |
| SST593FM | Display file (screen) |

## 9. Security and Authorization

- Authorization is enforced once, in the controller, by SGM580 with user group
  'SCH', minimum access level 1 and PRGNM = 'SST593' (the module's own
  program name -- no cross-naming quirk, unlike a few other family CLPs).
- The user profile is retrieved with RTVUSRPRF and passed to SGM580; the
  controller does not itself test the user against any group table.
- The screen program's own MENUPRF chain (BR-017) has no security effect.
- There is no per-record security in the staged code. One message text
  ("You are not authorised to access this exam centre records.") exists in the
  message table but is never displayed by the staged program.
- IBM i object authority over the files still applies at the OS level.
- SGM580's on-screen failure presentation is outside the staged source:
  Unable to determine from source code.

## 10. Error Messages

Screen message table (SST593.RPG lines 361-369; displayed in the 60-character
error area of the screen):

| # | Text (verbatim) | Used by |
|---|---|---|
| 1 | Exam Period must not be blank. | BR-003 (blank period) |
| 2 | Exam Period not valid, please check. | BR-004 (SGM525 failure) |
| 3 | Exam Code does not exist, please check. | BR-007 (unknown exam code) |
| 4 | Reporting Time must not be blank. | dead -- never assigned (leftover of the copied sibling) |
| 5 | Reporting Time must not be >= 60 minutes. | dead -- never assigned (leftover of the copied sibling) |
| 6 | Please key in X=SELECT and I=VIEW Detail only. | BR-011 (invalid row marker) |
| 7 | No Records available for select, please check. | dead -- defined but never assigned (BR-012) |
| 8 | Exam centre not valid, please check. | BR-008 (unknown centre) |
| 9 | You are not authorised to access this exam centre records. | dead -- never assigned |

Controller-level outcomes (no message text of their own in the staged CLP):
access check failure (silent end), screen cancel (silent end), build failure
(retry loop, BR-015).

## 11. Known Gaps and Business Risks

| # | Gap / risk | Note |
|---|---|---|
| G1 | SMS builder SST594 not staged | Message assembly, mobile-number resolution and template 52 usage are Unable to determine from source code |
| G2 | SMS sender SST895 not staged | Delivery, logging and the unchecked return status are Unable to determine from source code |
| G3 | Search/detail helpers SXM505, SXM542, SGM525, DAT506 not staged | Popup, detail-view and validator behaviours are Unable to determine from source code beyond the call interface |
| G4 | Empty acceptance is silent | No X row + F7 ends the job with no user feedback (message 7 is dead); a user can believe the SMS went out when nothing was selected |
| G5 | Duplicate program name in the header | The RPG header says "PROGRAM NAME: SST953", which matches neither the file (SST593) nor the menu; copy-adapt artifact -- see Technical Observations in the Functional Specification |
| G6 | Overlapping date-build subfields | As staged, the first-of-month subfields overlap (month spans columns 1-60, day spans columns 7-80 of the 80-digit date field), so writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling modules (SST959/SFC809), so the staged layout is most likely a staging artifact; runtime behaviour: Unable to determine from source code |
| G7 | Centre status semantics | 'C' is excluded from the listing (row skip), while candidate detail status 'C' and application status 'A'/'S' are counted; the business meaning of the status letters is not documented in the staged source: Unable to determine from source code |
| G8 | No controller error handler | No MONMSG in the CLP: if MBRGET/ADDMBR/OVRDBF or a called program fails abnormally, the work members may be left behind (BR-016) |
| G9 | Dead code carried from the sibling | Unused user-profile assignment, unused key list, unused selection counter, dead message texts 4/5/7/9, unassigned detail parameters passed to SXM542 |
| G10 | Only the first X row is processed | When several rows are marked X, only the first one's batch is returned; the rest are silently ignored (no warning is shown) |

## 12. Considerations for Modernisation

1. **Expose the real SMS content and delivery.** The business-critical part of
   this module (what text the candidate receives, who it is sent to) lives in
   unstaged programs; any replacement must re-derive template 52 and the
   mobile-number resolution from the live system.
2. **Make the empty-selection case explicit.** Show the existing (currently
   dead) "No Records available for select" message when F7 is pressed without
   any X, and consider a confirmation step before sending a cancellation SMS.
3. **Replace the full-scan keystroke re-validation** (BR-020) with an explicit
   search action and cached results.
4. **Remove the dead code**: the unused user-profile assignment, the unused
   key list, the unused selection counter and the dead message texts (4, 5, 7,
   9), and fix the mislabelled program name in the header.
5. **Centralise SMS sending with logging and a checked return code**, and add
   a controller error handler (equivalent of MONMSG) so work members are
   cleaned up even on abnormal ends.
6. **Standardise the family.** S691/S690 (and the SFC809 sibling) share almost
   the entire program; a common "select exam schedule batch and send SMS"
   component with a purpose parameter would remove the per-module copies.
