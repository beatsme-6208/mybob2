# Lic/Sat Pre-Exam Preparation Rpt

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Lic/Sat Pre-Exam Preparation Rpt module
(menu S693: controller program SFC805CL, interactive program SFC805, display
file SFC805FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorized school user select the criteria for the
Licensee/Satellite Pre-Exam Preparation Report: an exam centre (optional --
blank means all exam centres), an examination period (YYYYMM), an examination
code, and which of the two summary reports to print (by examination candidates
and/or by teaching teachers). The staged selection screen collects and
validates the choice and returns the chosen report type(s) to the controller;
the controller then submits a batch job (SFC805JQ) to a configurable job queue
and announces the job-queue status. SFC805JQ, which actually assembles and
prints the report, is not staged, so the report-generation half of the module
is documented only as far as the staged controller's call wiring proves.

Source basis: staged members SFC805CL.CLP (72 lines), SFC805.RPG (286 lines),
SFC805FM.DSPF (97 lines) in
01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-5) carries
house change markers that are stored as invalid high bytes in the staged copy
(the Complete Functional Specification Appendix B listing shows them as '~').
Those markers are not comment markers; a line is a comment only when column 7
is '*'. Ground truth verified for SFC805.RPG: 286 lines, 64 comment lines
(column 7 = '*'), 0 commented-out code lines (column 7 = '-'). The 26 affected
bytes sit in columns 2 and 5 of the sequence-number area on 26 lines; every
affected line remains active code.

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

The Lic/Sat Pre-Exam Preparation Rpt menu option produces a preparation report
for Licensee/Satellite (franchise) examination centres before an examination.
The user is presented with a single selection screen on which they:

- see the examination period (six digits, YYYYMM) -- mandatory;
- optionally choose an exam centre (a licensee/satellite school), either by
  keying it or via Cmd 02 (Search Store, through the school-enquiry program
  SFC667); leaving it blank means the report covers all exam centres;
- choose an examination code, either by keying it or via Cmd 03 (Search Exam
  Code, through the exam-code selection program SXM505) -- mandatory;
- mark with X the summary report(s) to print: "Summary Report By Examination
  Candidates" and/or "Summary Report By Teaching Teachers" -- at least one
  must be marked;
- accept with Cmd 07, or return with Cmd 01.

On accept, the controller submits a batch job (SFC805JQ) to the job queue
configured for the menu (option 8228 via the menu-option program MENU16),
passes it the institution, exam centre, period, exam number and the chosen
report type (1 = by candidates, 2 = by teachers, 3 = both), and then calls the
shared job-queue announcer MSGJOBQ to report the submitted job's status. The
staged screen program is read-only with respect to every master file: it
performs no update; the report is produced entirely by the batch job, whose
source is not staged.

| Program | Type | Purpose |
|---|---|---|
| SFC805CL | CL controller | access check (SGM580); run the selection screen; on accept resolve the job queue (MENU16), submit the batch job SFC805JQ and announce it (MSGJOBQ) |
| SFC805 | Interactive RPG | one selection screen: validate the exam centre, period, exam code and report-type selection; return the chosen report type and outcome to the controller |
| SFC805FM | Display file | the selection screen (title "Print Lic/Sat Pre Exam Preparation-Rpt"); legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = Srch Exam Code, Cmd 07 = Accept |
| SFC805JQ | Batch job program (submitted by the controller) | assembles and prints the pre-exam preparation report for the chosen criteria. Source not staged: content and layout are Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Lic/Sat Pre-Exam Preparation Rpt"
(S No 693) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC805'); a user who fails the check never sees the screen. The
selection screen runs in the user's interactive job; only the report
generation is submitted as a separate batch job (SFC805JQ) after the user
accepts.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 693) | (option number not confirmed from source) | SFC805CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC805-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Lic/Sat Pre-Exam Preparation Rpt Selection Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Choose the Exam Centre, Period, Exam Code and Report Type | P0 | BR-005 to BR-011 |
| US-003 | Accept to Submit the Report Job, or Return | P0 | BR-012, BR-013 |
| US-004 | Have the Pre-Exam Preparation Report Generated in Batch | P1 | BR-013 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC805'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name -- no
cross-naming quirk.

Source: SFC805CL.CLP -- RTVUSRPRF followed by CALL PGM(SGM580) PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC805'; IF &CANCOD *NE 'OK' THEN GOTO CMDLBL(END).

### BR-002: The screen is interactive; only the report is a batch job

Unlike a fully synchronous module, this controller runs the selection screen
in the user's interactive job, but -- after the user accepts -- submits the
report as a separate batch job (SBMJOB) and then announces the job-queue
status (MSGJOBQ). There is no work-file allocation (no MBRGET/ADDMBR/OVRDBF)
in this controller: the job is submitted to the job queue configured for the
menu and runs independently of the user's session.

Source: SFC805CL.CLP -- CALL PGM(SFC805); IF &KEY1 *EQ 'KA' THEN GOTO END
(cancel); otherwise CHGVAR &CTLQS 8228; CALL PGM(MENU16) PARM(&CTLQS &CTLQDS
&CTLQST &CTLQNV &CTLQED &CTLQAL); CHGVAR &JOBQ &CTLQAL; SBMJOB
CMD(CALL PGM(SFC805JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SFC805JQ)
JOBQ(&JOBQ); CALL PGM(MSGJOBQ) PARM('SFC805JQ').

### BR-003: The screen date is shown in the header (the time area displays blank)

At start the screen program calls the shared date program DATE10 to fill the
current system date (with century) shown on row 1. For the row-2 time area
the program computes the current time into an internal field via the OPM time
operation, but the display file's named area for that position carries a
different name, so the time area is not filled and displays blank on every
pass (a cosmetic defect as coded; see the Complete Functional Specification,
Technical Observations). These header values are display-only; they are not
used in any selection or validation.

Source: SFC805.RPG -- CALL 'DATE10' PARM SCDATE (with century) and the OPM
TIME operation into TTIME; SFC805FM.DSPF rows 1-2 (the row-2 named area is
TIME, which does not match TTIME, so the area is not filled).

### BR-004: The user's institution franchise status gates the report-type selection

At start the screen program scans the signed-in institution's school records
(SCHUALL1) keyed by the institution number returned by the access check. If it
finds a school record that is flagged as a franchise (franchise flag = 'Y')
and carries the school code 150, it sets an internal indicator that makes the
two report-type selection options (by candidates / by teachers) visible on the
screen; if no such record is found, those selection options are not displayed.
The precise business meaning of the franchise flag and the code 150 is part of
the franchise/licensee gating and is Unable to determine from source code
(SCHUALL1's staged definition is a logical file; the field semantics are not
stated here).

Source: SFC805.RPG -- SETLL/READE SCHUALL1 on the institution number; per
record, if the franchise flag equals 'Y' and the school code equals 150, set
indicator 14 and go to the screen; SFC805FM.DSPF shows the two report-type
fields under the not-14 indicator.

### BR-005: The exam centre is optional; if entered it must exist and the user must be authorized for it

The exam centre (a licensee/satellite school) is optional: leaving it blank
means the report covers all exam centres (the centre description defaults to
"Blank for all Exam Centre" and no error is raised). When an exam centre is
entered (non-zero), it is chained to the franchise master (SFCMST): a miss is
rejected with "Exam centre does not exist, please check." and the centre field
is locked; a hit fills the centre name shown beside the field. In addition,
the (institution, exam centre) pair is chained to the franchise-authorization
file (SFRUAL): a miss is rejected with "You are not authorised to access this
exam centre." and the centre field is locked.

Source: SFC805.RPG -- blank branch copies message 1 into the centre
description; non-zero branch: CHAIN SFCMST (miss = message 2 + lock), then
CHAIN SFRUAL on the (institution, centre) key (miss = message 3 + lock).

### BR-006: Cmd 02 (Srch Store) searches the exam centre through the school-enquiry program

Cmd 02 (Srch Store, F2) resets the exam centre to zero and calls the
school-enquiry program SFC667, which returns the chosen centre number (and its
location) into the screen fields. If the user cancels that search (a zero is
returned), the centre field is simply blanked and the screen re-displays. If a
centre is returned, it is chained to the franchise master: a hit fills the
centre name; a miss shows "Exam centre does not exist, please check." and
locks the field. The returned centre is then subject to the same existence and
authorization validation as a keyed centre (BR-005) on the next screen pass.

Source: SFC805.RPG -- key KB block: zero the centre, CALL 'SFC667' PARM
centre and location; if zero, blank the description and re-display; otherwise
CHAIN SFCMST (found: copy the franchise description; not found: message 2 +
lock). SFC667 is staged (SFC667CL_LicensesSatellite_School_Enquiry); what that
program presents is outside this module's staged members.

### BR-007: Cmd 03 (Srch Exam Code) searches the examination code through the exam-code selection program

Cmd 03 (Srch Exam Code, F3) calls the examination-code selection program
SXM505, which returns the chosen exam code into the screen field. If the user
cancels that search (a blank is returned), the exam-name area is blanked and
the screen re-displays. When a code is returned, it is chained to the exam
master lookup (SGMEXML1): on a hit the exam number and exam name are filled.
The returned code is then re-validated on the next screen pass (BR-010).
SXM505 is not staged: the selection screen it presents is Unable to determine
from source code.

Source: SFC805.RPG -- key KC block: CALL 'SXM505' PARM exam; if blank, blank
the name and re-display; otherwise CHAIN SGMEXML1 and, on a hit, copy the exam
number and exam name.

### BR-008: The examination period is mandatory and must form a real calendar month

The examination period (six digits, YYYYMM) is mandatory on every screen pass:
a blank (zero) period is rejected with "Exam Period must not be blank." and
the period field is locked. A non-zero period is converted to the first day of
that month and checked by the shared calendar-validity program SGM525; an
invalid month is rejected with "Invalid date keyed in." and the period field
is locked.

Source: SFC805.RPG -- zero test (message 4 + lock); otherwise build the
first-of-month date and CALL 'SGM525' (failure = message 6 + lock).

### BR-009: At least one candidate must exist for the chosen exam centre and period

When both an exam centre and an examination period are supplied (centre
non-zero and period non-zero), the program positions the examination
application file (SXMEAPL2) on the (centre, period) key and reads forward; if
at least one record exists, the check passes. If no record is found, the run
is rejected with "No candidate found for this PERIOD." and the period field is
locked. When the exam centre is blank, this candidate-existence check is
skipped.

Source: SFC805.RPG -- when the centre is non-zero and the period is non-zero:
SETLL/READE SXMEAPL2 on the (centre, period) key; a hit sets an internal
"found" flag and proceeds; otherwise (not found) message 5 + lock.

### BR-010: The examination code is mandatory and must exist in the exam master

The examination code (eight characters) is mandatory: a blank code is rejected
with "Examination Code must not be blank." and the code field is locked. A
non-blank code is chained to the exam master lookup (SGMEXML1): a hit fills
the exam number and exam name displayed on the screen; a miss zeroes the exam
number, blanks the name, is rejected with "Examination Code not found, please
check." and locks the code field.

Source: SFC805.RPG -- blank test (message 7 + lock); otherwise CHAIN SGMEXML1
(found: copy the exam number and name; not found: zero the number, blank the
name, message 8 + lock).

### BR-011: At least one report type must be selected, and each must be marked with X

The user selects which summary report(s) to print with two one-character
options: "Summary Report By Examination Candidates" and "Summary Report By
Teaching Teachers". At least one must be marked; if both are blank the screen
is rejected with "Please select by 'X' only." and both option fields are
locked. Any option that is marked must carry exactly 'X'; a non-X, non-blank
mark is rejected with the same message and the offending option field is
locked. On accept the chosen option(s) determine the report type returned to
the controller: candidates only = type 1, teachers only = type 2, both = type
3.

Source: SFC805.RPG -- the by-candidates field blank AND the by-teachers field
blank -> message 9 + lock both; by-candidates non-blank and not 'X' -> message
9 + lock; by-teachers non-blank and not 'X' -> message 9 + lock; on accept the
type is set to '3' (both), '1' (candidates) or '2' (teachers).

### BR-012: Cmd 07 (Accept) hands back the chosen report type; Cmd 01 (Return) cancels

On Cmd 07 (Accept, F7), after every validation passes, the chosen report
type (1, 2 or 3) is set and the screen returns to the controller, which then
submits the batch job (BR-013). The outcome marker carries the cancel value
only after Cmd 01; on accept it is left blank, and the controller's test for
the cancel value treats blank as "not cancelled" and proceeds to submit. On
Cmd 01 (Return, F1) at any time, the screen ends with the cancel outcome; the
controller then ends the run without submitting any job. Any other keypress
(including plain Enter) re-runs the validations and re-displays the screen.

Source: SFC805.RPG -- key KA branch sets the outcome to the cancel marker and
returns; the accept path sets the type (3, 1 or 2) and returns on each
branch -- the trailing assign of a 'KG' accept marker is unreachable dead
code (line 270), so on accept the outcome marker stays blank.
SFC805CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END (no job on cancel).

### BR-013: On accept the controller submits the report job to the menu's job queue and announces it

After an accepted return, the controller looks up the job queue configured for
the menu (menu-option program MENU16 with option number 8228), converts the
numeric selection values to their character forms, submits the batch job
SFC805JQ (job name SFC805JQ) to that job queue with the institution number,
exam centre, examination period, exam number and report type as parameters,
and then calls the shared job-queue announcer MSGJOBQ for 'SFC805JQ' to report
the submitted job's queue status. SFC805JQ is not staged: how the report is
assembled, filtered, laid out and spooled is Unable to determine from source
code.

Source: SFC805CL.CLP -- CHGVAR &CTLQS 8228; CALL PGM(MENU16); CHGVAR &JOBQ
&CTLQAL; CHGVAR for the character forms; SBMJOB CMD(CALL PGM(SFC805JQ)
PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SFC805JQ) JOBQ(&JOBQ); CALL
PGM(MSGJOBQ) PARM('SFC805JQ').

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Lic/Sat Pre-Exam Preparation Rpt" from the menu; the
   controller SFC805CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC805'). If the check does not return OK, the run ends silently.
3. The selection screen program chains the menu control record, calls DATE10
   for the header date, and scans the institution's school records (SCHUALL1)
   to determine whether the report-type selection options are shown.
4. The user chooses or keys the exam centre (Cmd 02 via SFC667, optional,
   blank = all), the examination period (YYYYMM), and the examination code
   (Cmd 03 via SXM505, mandatory), and marks the report type(s) with X. Every
   keypress validates the centre, period, candidate existence, code and
   report selection, showing errors and locking the failing field.
5. Cmd 07 (Accept) with all validations passing returns the chosen report
   type (1, 2 or 3) to the controller (the outcome marker carries the cancel
   value only after Cmd 01; on accept it stays blank). Cmd 01 (Return) ends
   the screen with the cancel outcome and nothing is submitted.
6. On accept, the controller resolves the job queue (MENU16, option 8228),
   submits the batch job SFC805JQ with the chosen criteria and report type,
   and announces the job-queue status (MSGJOBQ). The report itself is
   produced by SFC805JQ: Unable to determine from source code.

```mermaid
flowchart TD
    A["Menu S693: Lic/Sat Pre-Exam Preparation Rpt"] --> B["Controller SFC805CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC805"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no job"]
    D -- "yes" --> F["Screen SFC805: header date via DATE10; franchise scan decides whether the report-type options are shown"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I["Validate centre, period, candidate existence, exam code, report selection; lock and re-display on failure"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept pressed"}
    K -- "no" --> F
    K -- "yes" --> L["Chosen report type 1, 2 or 3 returned to the controller"]
    L --> M["Resolve job queue via MENU16 option 8228"]
    M --> N["SBMJOB SFC805JQ with institution, centre, period, exam, type to the job queue"]
    N --> O["MSGJOBQ announces the SFC805JQ job-queue status; report produced by the batch job, Unable to determine from source code"]
```

## 6. Validation Rules

All validations run in the screen program on every keypress after the screen
is displayed (they are not gated on the accept key); a failure loads the
message onto the red error line, locks the affected field, and re-displays the
screen. The field locks are cleared before each display pass.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Exam centre exists (when entered) | Centre not in the franchise master SFCMST | "Exam centre does not exist, please check."; centre locked |
| V2 | User authorized for the centre (when entered) | (Institution, centre) not in the franchise-authorization file SFRUAL | "You are not authorised to access this exam centre."; centre locked |
| V3 | Exam period entered | Period blank (zero) | "Exam Period must not be blank."; period locked |
| V4 | Period forms a real calendar month | First-of-month date checked by SGM525 | "Invalid date keyed in."; period locked |
| V5 | Candidate exists for centre and period (when both entered) | No record in SXMEAPL2 for the (centre, period) key | "No candidate found for this PERIOD."; period locked |
| V6 | Exam code entered | Code blank | "Examination Code must not be blank."; code locked |
| V7 | Exam code exists (when entered) | Code not in the exam master SGMEXML1 | "Examination Code not found, please check."; code locked |
| V8 | Report type selected | Both options blank | "Please select by 'X' only."; both options locked |
| V9 | Report option valid | An option marked with anything other than X | "Please select by 'X' only."; the offending option locked |

The accept test (Cmd 07) runs only after a pass in which every check above
succeeds; on a successful accept the report type is returned. Cancel (Cmd 01)
is handled before any of the above.

## 7. Data Entities

| Entity (physical/logical file) | Description | Rule |
|---|---|---|
| Franchise school (SCHUALL1) | The signed-in institution's school records; a franchise flag and a school code gate the report-type selection | BR-004; logical definition staged (SCHUALL1.lf) |
| Franchise master (SFCMST) | Licensee/satellite school master: centre number and name | Centre existence check and name fill (BR-005, BR-006); definition not staged |
| Franchise authorization (SFRUAL) | Authorization of a user's institution to a given centre | Centre authorization check (BR-005); definition not staged |
| Exam application (SXMEAPL2) | Examination applications keyed by (centre, period) | Candidate-existence check (BR-009); definition not staged |
| Exam master (SGMEXML1) | Exam code, number and name | Cmd 03 lookup (BR-007), code validation (BR-010); definition not staged |
| Report job (SFC805JQ output) | The generated pre-exam preparation report | Produced by the batch job, not staged (BR-013) |
| Menu control (MENUCTL) | Control record read once at start | Screen control lines; not a gate (BR-003 area) |

Note: this module writes no master data file from the staged members. The only
side effect staged here is the submission of the batch job SFC805JQ; the
report it produces is outside the staged source.

## 8. External Interfaces

### Programs Called by This Module

Controller (SFC805CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SFC805') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC805 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | Resolve the job queue from the menu option (8228) | Available (SCSRC) -- staged in SST930_Print_Student_IU_Transaction |
| SFC805JQ | Batch report generator (submitted by SBMJOB) | Not found |
| MSGJOBQ | Announce the submitted job's queue status | Available (CTLSRC; staged, _SUBPROGRAMS) |

Screen program (SFC805):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century (header) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC667 | Exam centre (school) search (Cmd 02) | Available (SCSRC) -- staged in SFC667CL_LicensesSatellite_School_Enquiry |
| SXM505 | Examination code search (Cmd 03) | Not found |
| DAT507 | Date format conversion (YMD to DMY) for the period check | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM525 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC805FM | SFC805 | The selection screen (display file) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC805 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SCHUALL1 | SFC805 | Institution's school records (franchise gate) | Available; definition staged (SCHUALL1.lf in _SUBPROGRAMS) |
| SFCMST | SFC805 | Franchise master (centre existence) | Not found (file definition not staged) |
| SFRUAL | SFC805 | Franchise authorization (centre access) | Not found (file definition not staged) |
| SXMEAPL2 | SFC805 | Exam applications (candidate existence) | Not found (file definition not staged) |
| SGMEXML1 | SFC805 | Exam master lookup (exam code validation) | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC805' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter an exam centre | The (institution, centre) pair must exist in the franchise-authorization file SFRUAL | A real per-centre authorization check exists in the staged screen program (message 3); a centre not in SFRUAL cannot be selected |
| Submit the report job | No password, ticket, or re-check in the staged source | The batch job SFC805JQ is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SFC805' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check.
- Unlike a purely listing module, this one does submit a batch job
  (SBMJOB SFC805JQ) after accept and announces it (MSGJOBQ); the job queue is
  the one configured for the menu (option 8228 via MENU16).
- The menu-control chain on the screen is not a gate (its miss indicator is
  never tested).
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Blank for all Exam Centre | Centre left blank: defaults the centre description to "all exam centres" (not an error) |
| 2 | Exam centre does not exist, please check. | Entered/searched centre not in the franchise master SFCMST |
| 3 | You are not authorised to access this exam centre. | The (institution, centre) pair not in the franchise-authorization file SFRUAL |
| 4 | Exam Period must not be blank. | Period left blank |
| 5 | No candidate found for this PERIOD. | No exam-application record for the (centre, period) |
| 6 | Invalid date keyed in. | The period does not form a real calendar month (SGM525 failure) |
| 7 | Examination Code must not be blank. | Code left blank |
| 8 | Examination Code not found, please check. | Entered code not in the exam master SGMEXML1 |
| 9 | Please select by 'X' only. | No report type marked, or a report option marked with anything other than X |

All nine defined messages are referenced by the staged screen program (there
are no dead message strings in this module's message table).

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Report generator not staged | SFC805JQ (the batch job that assembles, filters, lays out and spools the pre-exam preparation report) is not staged; every aspect of the report content is Unable to determine from source code | BR-013; US-004 |
| Exam-code search not staged | SXM505 (Cmd 03 exam-code selection) is not staged; the screen it presents cannot be documented | BR-007; US-002 |
| Master file definitions not staged | SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-005 to BR-010 |
| Franchise gate constants opaque | The franchise flag value 'Y' and the school code 150 that enable the report-type selection are not explained in the staged source; their business meaning is Unable to determine from source code | BR-004; US-001 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-005 to BR-011 |
| Period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling module SST959 (S690), so this is most likely a staging artifact and the live system treats the date as the first of the entered month. Actual runtime behaviour: Unable to determine from source code | BR-008; US-002 |
| Job-queue status unchecked | The controller submits the job and calls MSGJOBQ but does not check whether the submission succeeded; a failed submission surfaces through MSGJOBQ only | BR-013; US-003 |
| Staged RPG sequence-area markers corrupted | Columns 2 and 5 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (286 lines, 64 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC805JQ** (and, if needed, SXM505) so the report
   pipeline -- selection filters, report layout, spool destination and the two
   report variants (by candidates / by teachers) -- is documented before any
   replacement is scoped.
2. **Run accept-only validations on accept**, so a plain Enter never produces
   error messages.
3. **Document or remove the franchise gate constants** (the franchise flag
   value 'Y' and the school code 150) that decide whether the report-type
   selection is available, or derive them from a maintained configuration.
4. **Check the job submission result** (SBMJOB) and surface a failed
   submission to the user, rather than relying only on the MSGJOBQ announcer.
5. **Replace the shared date utilities** (DATE10, DAT507, SGM525) and the
   overlapping-subfield date construction with native IBM i date handling.
6. **Stage the master file definitions** (SFCMST, SFRUAL, SXMEAPL2, SGMEXML1)
   so the field-level behaviour of the centre, authorization, candidate and
   exam-code checks can be fully documented.

---
