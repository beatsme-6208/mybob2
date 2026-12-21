# Licensee/Satellite Tch Payroll Lst

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite Tch Payroll Lst
module (menu S676: controller program SFC703CL, interactive program SFC703,
display file SFC703FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request the Licensee/Satellite Teacher
Payroll List for a chosen payroll month. The user picks the range of
Licensee/Satellite (franchise) Ids -- pre-filled from the Ids the user is
authorized for -- optionally narrows the run to one teacher, optionally
marks the Additional Feature flag to receive the report as a PDF e-mail
attachment, and accepts. The controller then submits the batch payroll
listing job SFC704JQ to the configured print job queue and announces the
submission. The screen only collects and validates the selection; the actual
payroll listing is produced by the batch job.

Source basis: staged members SFC703CL.CLP (71 lines), SFC703.RPG (302 lines),
SFC703FM.DSPF (76 lines) in
01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst. No live system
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

The Licensee/Satellite Tch Payroll Lst menu supports the monthly payroll
cycle for Yamaha's Licensee and Satellite (franchise) teaching network. The
user chooses the Licensee/Satellite Id range to report on (Id From and Id
To), the payroll month (Teacher Payroll YYYYMM), optionally a single Teacher#
to produce the payroll list for one teacher only, and optionally marks the
Additional Feature flag 'X' to receive the report in PDF format through an
e-mail attachment. On Accept the controller submits the batch listing
program SFC704JQ to the print job queue configured in system option 8228,
and the user is told the job was queued.

| Program | Type | Purpose |
|---|---|---|
| SFC703CL | CL controller | Access check (SGM580, program name 'SFC703'); run the selection screen; resolve the print job queue from system option 8228; submit the batch listing job SFC704JQ immediately; announce the submission (MSGJOBQ) |
| SFC703 | Interactive RPG | One selection screen: resolve the user's internal user number and authorized Licensee/Satellite Ids, pre-fill and validate Id From / Id To / payroll month / Teacher# / Additional Feature flag, verify that payroll data exists for the selection, return the accept or cancel outcome |
| SFC703FM | Display file | The selection screen (green-screen title: 'Licensee/Satellite Teacher Payroll List') |
| SFC704JQ | Batch listing program (job) | Produces the actual teacher payroll listing (spool; PDF e-mail when the flag is marked -- Unable to determine from source code). Source not staged: content, layout and data scope are Unable to determine from source code |

The module performs no updates to any master or working file: all seven of
its data files are read-only inputs; it is a pure request-and-submit module.
Unlike sibling listing modules such as S651 (Month-End Exam Receipt
Listing), this screen offers no schedule date/time: the job is always
submitted for immediate processing.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite Tch Payroll Lst"
(S No 676) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SFC703'); a user who fails the check never sees the
screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 676) | (option number not confirmed from source) | SFC703CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC703-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee/Satellite Teacher Payroll Selection Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose the Licensee/Satellite Id Range | P0 | BR-003 to BR-010 |
| US-003 | Choose the Payroll Month | P0 | BR-011 to BR-014 |
| US-004 | Optionally Narrow the Run to One Teacher | P1 | BR-015 |
| US-005 | Opt to Receive the Report as a PDF E-mail Attachment | P1 | BR-016, BR-017 |
| US-006 | Accept the Selection or Cancel the Run | P0 | BR-018, BR-019, BR-020 |
| US-007 | Have the Payroll Job Submitted and Announced Automatically | P0 | BR-019, BR-021 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC703'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own).

Source: SFC703CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC703'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The screen re-resolves the user's internal number from the user profile table

Independently of the entry access check, the screen program resolves the
signed-in job's user profile against the user profile table MENUPRF. If the
profile is found, the table's user number is used; if it is not found, the
internal user number is taken as 0. The access check's own user number is
returned to the controller but is never used there and is never passed to
the screen program or to the batch job.

Source: SFC703.RPG -- SDS user profile (offsets 254-263) CHAINed to MENUPRF;
not-found indicator 99 sets user number 0, otherwise MENUSR is taken. The
CLP's &INNBR from SGM580 appears in no later CLP statement.

### BR-003: Id From and Id To are pre-filled from the user's authorized Licensee/Satellite list

When the user has a non-zero internal user number, the screen reads the
Licensee user-access file SFRUAL for every Licensee/Satellite Id the user is
authorized for. Id From is pre-filled with the first entry and Id To with
the last entry of that list, and both franchise descriptions are displayed
next to the Id fields from the master SFCMST. If the user number is 0 (user
profile not in MENUPRF), the fields are pre-filled as 0 (no authorized Id
record is found).

Source: SFC703.RPG -- user number non-zero block: SETLL/READE loop over
SFRUAL; first SFRUAL Id stored to WFIDFR, each subsequent Id stored to
WFIDTO; CHAIN SFCMST fills WFRDSC and WTODSC descriptions.

### BR-004: A Licensee/Satellite Id From must be entered

If Id From is left at zero, "Licensee/Satellite Id From must be entered."
is shown and the field is locked.

Source: SFC703.RPG -- WFIDFR zero test, message 05, field lock indicator 23.

### BR-005: The Id From must be an Id the user is authorized for

The user number plus the entered Id From must exist in the Licensee
user-access file SFRUAL. If the pair is not found, "You are not authorised
to access this Id.Pls check." is shown and the field is locked.

Source: SFC703.RPG -- key list KUAL1 (user number + WFIDFR) CHAIN SFRUAL,
not-found -> message 08, lock 23.

### BR-006: The Id From must exist in the Licensee/Satellite master

The entered Id From must exist in the Licensee/Satellite (franchise) master
SFCMST; its description is displayed beside the field. If it does not
exist, "Licensee/Satellite Id not valid Id." is shown and the field is
locked.

Source: SFC703.RPG -- CHAIN SFCMST on WFIDFR; found -> WFRDSC = SFFRDS;
not found -> blank description, message 07, lock 23.

### BR-007: A Licensee/Satellite Id To must be entered

If Id To is left at zero, "Licensee/Satellite Id To must be entered." is
shown and the field is locked.

Source: SFC703.RPG -- WFIDTO zero test, message 06, field lock indicator 24.

### BR-008: The Id To must be an Id the user is authorized for

The user number plus the entered Id To must exist in SFRUAL; otherwise
"You are not authorised to access this Id.Pls check." is shown and the
field is locked.

Source: SFC703.RPG -- key list KUAL2 (user number + WFIDTO) CHAIN SFRUAL,
not-found -> message 08, lock 24.

### BR-009: The Id To must exist in the Licensee/Satellite master

The entered Id To must exist in SFCMST (description displayed); otherwise
"Licensee/Satellite Id not valid Id." is shown and the field is locked.

Source: SFC703.RPG -- CHAIN SFCMST on WFIDTO; not found -> blank
description, message 07, lock 24.

### BR-010: The Id To must not be lower than the Id From

If Id To is less than Id From, the run is rejected with the message
"Licensee/Satellite Id To must >= Licensee/Satellite Id To." (the message
text repeats "Id To" twice -- it means to require Id To >= Id From) and
both Id fields are locked. Only the two endpoints of the range are checked
against the user's authorized list; Licensee/Satellite Ids lying between
the endpoints are not individually authorization-checked on the screen.

Source: SFC703.RPG -- WFIDTO < WFIDFR test, message 09, locks 23 and 24.

### BR-011: A payroll month must be entered

The Teacher Payroll YYYYMM field is mandatory. If it is left at zero,
"Printing Year / Month must not be blank !" is shown and the field is
locked.

Source: SFC703.RPG -- PYYMM zero test, message 03, field lock indicator 21.

### BR-012: The payroll month must form a real calendar month

The entered six-digit value is read as year-month: day 01 is appended to
form a full date, converted to day/month/year form, and its calendar
validity is checked by the shared date-validity program SGM525. An
impossible month (for example month 13) is rejected with "Year/Month must
be in YYYYMM format." and the field is locked.

Source: SFC703.RPG -- YYYYMM + day 01 built into an 8-digit date, DAT507
YMD-to-DMY conversion, SGM525 validity call, message 02, lock 21.

### BR-013: The payroll year must fall within the allowed year range

The derived month date is also checked by the shared year-range utility
(DAT506). Outside the allowed range, the utility's own message text is
shown on the error line and the field is locked.

Source: SFC703.RPG -- DAT506 called with the DMY month date and the screen
error line as its message parameter; on failure lock 21 is set and the
screen re-displays.

### BR-014: A future payroll month is not allowed

The payroll month must not be later than the current system month. The
current month is allowed. A later month is rejected with "Payroll YYYYMM
not allow for future month !" and the field is locked.

Source: SFC703.RPG -- PYYMM compared with the current YYYYMM derived from
the system date (strictly-greater test), message 01, lock 21.

### BR-015: The Teacher# is optional; when entered it must be a valid teacher

Teacher# 0 (blank) means all teachers -- the description line then shows
"Blank for all". When a Teacher# is entered it must exist in the teacher
master extension file STCMSX; the teacher's alias name is displayed beside
the field. An unknown Teacher# is rejected with "Teacher# is not valid."
and the field is locked. The presence check of payroll data (BR-018) does
not take the Teacher# into account.

Source: SFC703.RPG -- WTCHN zero branch resets the hint "Blank for all"
(table entry DSC 01); otherwise CHAIN STCMSX, not-found -> message 11,
lock 25; found -> WTCHT = STASNM (44-character alias name, displayed in a
40-character field).

### BR-016: The PDF-by-e-mail option is offered only to users with an e-mail address

The "Additional Feature" block (label, option box and the explanation "To
receive report in PDF format through E-mail attachment") is shown on the
screen only when the shared e-mail check program SGM670 reports that the
signed-in user has an e-mail address (check indicator 18). SGM670 itself
looks the user up in the user profile table and tests the employee master
e-mail field. Without an e-mail address the option is not displayed and
cannot be marked.

Source: SFC703.RPG -- indicator 18 switched off, SGM670 called, indicator
18 switched on when the returned flag is 'Y'; SFC703FM.DSPF -- the label
(row 15), the ADD1 option box (row 17) and the explanation (row 17) are
conditionally displayed on indicator 18. SGM670 is staged (Available).

### BR-017: The Additional Feature flag can only be marked X

The Additional Feature field accepts blank or 'X' only; anything else is
rejected with "Please select by 'X' only." and the field is locked. The
flag value is handed unchanged to the controller and on to the batch job;
what the job does with it is Unable to determine from source code.

Source: SFC703.RPG -- ADD1 not-blank-and-not-'X' test, message 04, lock 22;
SFC703CL.CLP -- &ADDFLG passed to SBMJOB PARM.

### BR-018: Payroll data must exist for the chosen month and Id range

Before the run can be accepted, the Licensee/Satellite payroll data file
SFLPRD must contain at least one payroll/royalty record for the chosen
month whose Licensee/Satellite Id falls within the entered Id range. If no
such record exists, "Payroll/Royalty records not found, please check !" is
shown and the payroll month field is locked. The check uses only month and
the Id range -- the Teacher# does not narrow it.

Source: SFC703.RPG -- SETLL on key month + Id From against SFLPRD, read-equal
loop over the month, records with Id greater than Id To stop the scan; when
no qualifying record was found, message 10, lock 21.

### BR-019: Accept hands the selections to the batch payroll job

On accept (Cmd 07) with all validations passing, the controller looks up the
configured print job queue name from system option 8228 (via the shared
option-lookup program MENU16) and submits the batch payroll listing program
SFC704JQ as job SFC704JQ on that queue, passing Id From, Id To, the payroll
month, the Teacher# and the Additional Feature flag (all in character
form). The job is always submitted immediately -- there is no scheduling
capability in this module -- and no user identity is passed to the job.

Source: SFC703CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, job queue taken
from the option's alpha value; SBMJOB CMD(CALL PGM(SFC704JQ) PARM(&FIDFRC
&FIDTOC &PYYMMC &TCH#C &ADDFLG)) JOB(SFC704JQ) JOBQ(&JOBQ); no SCDDATE or
SCDTIME on the SBMJOB.

### BR-020: Return cancels without submitting anything

Cmd 01 (Return) at any time ends the module. The interactive program returns
the cancel outcome to the controller, which ends the program immediately; no
job is submitted. The module holds no temporary data that needs cleaning up
(no files are written anywhere in the module).

Source: SFC703.RPG -- Cmd 01 handler sets the command key to KA and returns;
SFC703CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END.

### BR-021: The submission is announced to the user

After submission, the controller calls the shared job-queue message program
(MSGJOBQ) with the job reference 'SFC704JQ', so the user sees a
confirmation that the job was queued.

Source: SFC703CL.CLP -- CALL MSGJOBQ PARM('SFC704JQ') after the SBMJOB,
before ENDPGM.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite Tch Payroll Lst" from the menu; the
   controller SFC703CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC703'). If the check does not return OK, the run ends
   silently.
3. The screen program resolves the job's user profile in the user profile
   table, reads the screen control record, fetches the system date and time
   for the screen header, and asks SGM670 whether the user has an e-mail
   address (this decides whether the Additional Feature block appears).
4. Id From and Id To are pre-filled with the first and last of the user's
   authorized Licensee/Satellite Ids; the Teacher# hint shows "Blank for
   all".
5. The user adjusts the Id range, enters the payroll month (YYYYMM),
   optionally a Teacher#, optionally marks the Additional Feature flag X,
   and presses Cmd 07 (Accept Print).
6. The screen validates everything (Id range authorization and existence,
   ordering, month validity/range/futurity, teacher existence, flag
   character, payroll-data existence); on any failure the message is shown,
   the affected field is locked, and the screen is re-displayed.
7. On a fully passing accept, the screen returns the accept outcome with the
   validated values to the controller.
8. The controller reads system option 8228 for the print job queue name,
   submits job SFC704JQ immediately on that queue (Id range, month,
   Teacher#, flag), and displays the job-queued confirmation.
9. The batch job SFC704JQ later produces the Licensee/Satellite teacher
   payroll listing (content and layout: Unable to determine from source
   code -- SFC704JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite Tch Payroll Lst"] --> B["Controller SFC703CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC703"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Selection screen: Id From and Id To pre-filled from authorized list, Payroll YYYYMM, Teacher#, Additional Feature shown when user has email"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "no" --> J["Screen re-displayed"]
    J --> F
    I -- "yes" --> K{"All validations pass"}
    K -- "no" --> L["Error message shown, affected field locked"]
    L --> J
    K -- "yes" --> M["Accept outcome returned to controller"]
    M --> N["Print job queue read from system option 8228"]
    N --> O["Submit batch job SFC704JQ immediately on that queue"]
    O --> P["Job-queued confirmation shown via MSGJOBQ"]
    P --> Q["End; batch job produces the payroll listing"]
```

## 6. Validation Rules

All validations run in the interactive program; they execute on every
screen return (plain Enter as well as Cmd 07), not only on the accept key.
Any failure loads the message onto the screen error line, locks the
affected field(s), and re-displays the screen. Accept is processed only
after a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From = 0 | "Licensee/Satellite Id From must be entered."; Id From locked |
| V2 | Id From authorized for this user | user number + Id From not in user-access file | "You are not authorised to access this Id.Pls check."; Id From locked |
| V3 | Id From exists in Licensee master | Id From not in franchise master | "Licensee/Satellite Id not valid Id."; Id From locked |
| V4 | Id To must be entered | Id To = 0 | "Licensee/Satellite Id To must be entered."; Id To locked |
| V5 | Id To authorized for this user | user number + Id To not in user-access file | "You are not authorised to access this Id.Pls check."; Id To locked |
| V6 | Id To exists in Licensee master | Id To not in franchise master | "Licensee/Satellite Id not valid Id."; Id To locked |
| V7 | Id To not lower than Id From | Id To < Id From | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." (verbatim, source typo); both Id fields locked |
| V8 | Payroll month must be entered | Payroll YYYYMM = 0 | "Printing Year / Month must not be blank !"; month locked |
| V9 | Month forms a real calendar month | year/month + day 01 validity (SGM525) | "Year/Month must be in YYYYMM format."; month locked |
| V10 | Month year within allowed range | DAT506 on the derived month date | message supplied by the shared year-range program; month locked |
| V11 | Month not in the future | Payroll YYYYMM later than current month | "Payroll YYYYMM not allow for future month !"; month locked |
| V12 | Teacher# exists when entered | Teacher# not in teacher master extension | "Teacher# is not valid."; Teacher# locked |
| V13 | Additional Feature flag blank or X | flag other than blank or X | "Please select by 'X' only."; flag locked |
| V14 | Payroll data exists for the selection | no payroll/royalty record for month with Id inside range | "Payroll/Royalty records not found, please check !"; payroll month locked |

Note: when the Additional Feature block is not displayed (user without an
e-mail address), the flag cannot be marked and passes V13 as blank.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User profile (MENUPRF) | Maps the signed-in AS/400 profile to the internal user number (and default menu, job queue, GL company); read at screen start | drives the pre-fill and the authorization checks; user number 0 when the profile is absent |
| User access / authorized Licensee list (SFRUAL, file definition not staged) | Licensee/Satellite Ids the internal user number is authorized for | pre-fill (BR-003) and authorization (BR-005, BR-008) |
| Licensee/Satellite master (SFCMST, file definition not staged) | Licensee/Satellite (franchise) master; holds the 3-digit Id and its 40-character description (SFFRDS) | existence check and description display (BR-006, BR-009) |
| Teacher master extension (STCMSX) | Teacher master extension file: teacher number (5-digit key), alias name (44), citizenship | Teacher# existence and alias display (BR-015) |
| Licensee/Satellite payroll data (SFLPRD, file definition not staged) | Monthly Licensee/Satellite payroll/royalty records keyed by month and Licensee/Satellite Id (Id field SFLLID); which program populates this file is outside this module's source: Unable to determine from source code | existence check (BR-018); read by this module only |
| Menu control (MENUCTL) | Control record read once at start; its two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Id From, Id To, payroll month, Teacher#, Additional Feature flag, job queue | passed to SFC704JQ on accept; nothing is written to disk by this module |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC703CL | Access check (user group 'SCH', minimum level 1, program 'SFC703') | Available (staged, _SUBPROGRAMS - SAVED) |
| SFC703 | SFC703CL | The selection program (this module) | Available -- staged with this module |
| MENU16 | SFC703CL | System option 8228 lookup (print job queue name) | Available (staged, SST930 module folder - real content) |
| SFC704JQ | SFC703CL (SBMJOB) | Batch licensee/satellite teacher payroll listing job | Not found |
| MSGJOBQ | SFC703CL | Job-queued confirmation message | Available (CTLSRC; staged copy in _SUBPROGRAMS) |
| DAT508 | SFC703 | Screen date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SFC703 (twice) | Date format conversion (DMY to YMD at start; YMD to DMY in the month check) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM670 | SFC703 | E-mail address check for the signed-in user (drives the Additional Feature display) | Available (staged, _SUBPROGRAMS - SAVED; its own file SYSEMP is Not found) |
| SGM525 | SFC703 | Calendar date validity check (payroll month) | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SFC703 | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS - real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC703FM | SFC703 | The selection screen (file-level PRINT attribute, no output specification in the RPG references it) | Available -- staged with this module |
| MENUPRF | SFC703 (directly), SGM670 (inside) | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC703 | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SFRUAL | SFC703 | Authorized Licensee/Satellite Ids per user (pre-fill + authorization) | Not found (file definition not staged; used by the program as an externally described keyed file) |
| SFCMST | SFC703 | Licensee/Satellite (franchise) master -- Id descriptions and existence | Not found (file definition not staged) |
| STCMSX | SFC703 | Teacher master extension -- teacher alias name | Available; file definition staged (STCMSX.pf in the SST930 module folder) |
| SFLPRD | SFC703 | Monthly Licensee/Satellite payroll/royalty data (existence check) | Not found (file definition not staged) |
| OPTIONS | MENU16 (called by SFC703CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC703' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter an Id From / Id To | The Id must be on the user's authorized Licensee/Satellite list (SFRUAL, keyed by the internal user number from MENUPRF) | Only the two endpoints of the range are checked; Ids between them are not individually checked on the screen (see Known Gaps) |
| PDF-by-e-mail option | Signed-in user must have an e-mail address (SGM670) | The block is hidden without an e-mail address |
| Run the job | No additional in-program check in the staged source | The batch job receives no user identity at all; any per-user restriction of the listing itself is Unable to determine from source code (SFC704JQ not staged) |

Risk note: the listing covers Licensee/Satellite teacher payroll (salary)
data. The screen enforces authorization only on the two entered Id
endpoints, and the job parameter set carries no user number, so whether the
batch listing is restricted to the user's authorized Ids is Unable to
determine from source code. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All eleven entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Payroll YYYYMM not allow for future month ! | Payroll month later than the current month |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 03 | Printing Year / Month must not be blank ! | Payroll month left at zero |
| 04 | Please select by 'X' only. | Additional Feature flag holds something other than blank or X |
| 05 | Licensee/Satellite Id From must be entered. | Id From left at zero |
| 06 | Licensee/Satellite Id To must be entered. | Id To left at zero |
| 07 | Licensee/Satellite Id not valid Id. | The entered Id does not exist in the Licensee master |
| 08 | You are not authorised to access this Id.Pls check. | The user number + Id pair is not on the authorized list |
| 09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | Id To less than Id From (message text contains a source typo: the second "Id To" should read "Id From") |
| 10 | Payroll/Royalty records not found, please check ! | No payroll/royalty record exists for the month within the Id range |
| 11 | Teacher# is not valid. | The entered Teacher# does not exist in the teacher master extension |

In addition, the shared year-range utility (DAT506) supplies its own
message text for year-range failures; that text is displayed verbatim on
the screen when it flags the month. The screen also uses a one-entry
description table whose entry 01 is "Blank for all", shown as the Teacher#
description when no teacher is specified.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch payroll job not staged | SFC704JQ is not in staging: the payroll listing content, layout, per-teacher data sources, and the exact meaning of the Additional Feature (PDF e-mail) flag inside the job cannot be documented. The whole report-generation half of this module is Unable to determine from source code. | BR-017, BR-019; US-007 |
| Range-endpoint-only authorization | The screen checks only the entered Id From and Id To against the user's authorized list. A user authorized for, say, Id 101 and Id 901 can submit the range 101-901, and every Id in between passes the screen. The job receives no user identity, so any remaining restriction must live inside the non-staged batch job. | BR-005, BR-008, BR-010; US-002, US-007 |
| Users not in the profile table | The screen resolves the internal user number from MENUPRF by the job profile; a profile not in MENUPRF yields user number 0, for which an authorization record in SFRUAL is highly unlikely -- such a user cannot pass the Id authorization checks (message 08). | BR-002, BR-005; US-001, US-002 |
| Payroll data files not defined in staging | SFRUAL, SFCMST and SFLPRD file definitions are not staged; only the fields the program references can be attested. The population path of SFLPRD (monthly payroll data) is outside this module's source. | BR-003, BR-006, BR-018 |
| Data-existence check ignores the teacher filter | The "records found" pre-check (BR-018) tests only month + Id range. A valid Teacher# inside a month that has payroll data for other teachers passes the pre-check; whether the batch job then produces an empty or teacher-filtered list is Unable to determine from source code. | BR-015, BR-018; US-004 |
| Source typo in message 09 | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." repeats Id To; the check itself (Id To >= Id From) is correct. Reported as-is. | BR-010 |
| Commented-out legacy check | The original single-record month existence check (CHAIN on month + one old error text) is commented out and replaced by the range scan that is active today -- noted here so the change is not mistaken for dead behaviour. | BR-018 |
| Payroll data visible without century-safe month | The month is a free numeric YYYYMM; validity comes only from the calendar and year-range checks above. | BR-012, BR-013 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC704JQ** (the batch payroll listing generator, and
   its PDF/e-mail behaviour for the Additional Feature flag) so the
   end-to-end report behaviour, including per-user scoping, is known.
2. **Move the range authorization into the data layer.** Check every Id in
   the requested range against the user's authorized list (or pass the
   authorized Id list to the job) instead of validating only the endpoints.
3. **Pass the user identity to the batch job.** The job currently receives
   only Ids, month, teacher and flag; carrying the internal user number
   would allow server-side scoping and audit.
4. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   and the SGM670 e-mail check with native IBM i / platform services.
5. **Fix message 09 text** ("Id To must >= Licensee/Satellite Id From") and
   stage the SFRUAL, SFCMST and SFLPRD file definitions.
6. **Consider a schedule option** (as in sibling listing modules) or drop
   the assumption that payroll runs are always immediate.
