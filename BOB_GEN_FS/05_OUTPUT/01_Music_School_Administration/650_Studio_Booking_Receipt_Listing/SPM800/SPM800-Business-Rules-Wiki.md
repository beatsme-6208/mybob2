# Studio Booking Receipt Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S650 | Primary Program: SPM800 | Controller: SPM800CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio Booking
Receipt Listing** module (menu S650). The module lets a school user request a print
of the studio (practice room) booking receipt listing for one year/month. The user
selects the print year/month and may additionally schedule the batch print job to
run on a later date and time; otherwise the print job is submitted to the batch
queue immediately. The actual listing is produced by a separate batch program
(SPM801JQ), whose source is not staged.

The content is derived strictly from the staged source:

- `SPM800CL.CLP` (controller, 81 lines)
- `SPM800.RPG` (main program, 265 lines; zero column 7 '-' lines, 75 column 7 '*'
  comment lines)
- `SPM800FM.DSPF` (display file, 64 lines, one record format SCRN1)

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
12. Modification History (Commented-Out Code)
13. Considerations for Modernisation

## 1. System Overview

**Studio Booking Receipt Listing** is a batch-print request module of the Music
School Administration System. Studio bookings are paid practice-room rentals, and
the receipt listing for a chosen year/month is a financial record kept by the
school. The module itself does not print anything on the interactive terminal:

1. The controller gates the user through the standard school-user authorisation
   check.
2. The main program displays one screen with the print Year/Month and an optional
   "Run at" date and time, defaulting the run date to the system date and the run
   time to zero.
3. The user either returns (Cmd 01) or accepts the print (Cmd 07) after all
   validation passes.
4. On acceptance, the controller obtains the batch job queue name from a system
   option (menu option 8228 via program MENU16) and submits a batch job that calls
   the print program **SPM801JQ** with the user's internal number and the
   year/month. If a run date and time were entered, the job is scheduled for that
   date/time; otherwise it is submitted immediately.
5. The controller then calls program MSGJOBQ (parameter 'SPM801JQ'), a job-queue
   status message display.

The interactive screen is titled "Studio Receipt Listing Printing" with the line
"To Print Studio Listing For" and fields Year/Month (yyyymm), Run at Date
(dd/mm/yyyy) and Run at Time (hh:mm:ss). The command hints shown are "Cmd 01 =
Return" and "Cmd 07 = Accept Print".

## 2. How to Access This Module

- Menu S650 "Studio Booking Receipt Listing" calls controller program **SPM800CL**.
- The controller retrieves the signed-in user profile (RTVUSRPRF) and runs the
  standard school-user authorisation check (program **SGM580**, group 'SCH',
  minimum access level 1, program name 'SPM800'). If the check does not return
  'OK', the controller ends without running the module.
- On success the controller calls program **SPM800** with five parameters: the
  user's internal number, a two-character command-key field (returned), the print
  year/month, the run-at date, and the run-at time.
- If SPM800 returns command key 'KA' (Return), the controller ends.
- Otherwise the controller looks up the batch job queue name (program **MENU16**,
  menu option 8228), submits the print batch job **SPM801JQ** (scheduled or
  immediate, section BR-008), and calls program **MSGJOBQ** with parameter
  'SPM801JQ'.

## 3. User Stories

Full stories with acceptance criteria are in `SPM800-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Choose the year/month to print and have it validated
- US-003 | Have a sensible default for the run date
- US-004 | Schedule the print job for a later date and time
- US-005 | Understand the run date and time validation messages
- US-006 | Have the print job submitted to the correct batch queue
- US-007 | See confirmation that the job was queued
- US-008 | Cancel out without submitting any print job

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller retrieves the signed-in user profile
(RTVUSRPRF RTNUSRPRF) and calls the school user authority check SGM580 with group
'SCH', the user profile, minimum access level 1 (variable initialised to 1), and
program name 'SPM800' (variable initialised to 'SPM800' -- it matches the module
program name; no mismatch). The returned parameters include the user's internal
number, user level, cancel code, school number, and special level. If the cancel
code is not 'OK', the controller jumps to its END label and ends; the module never
runs and no message is displayed by the controller itself.
Source: SPM800CL.CLP lines 34-37.

### BR-002: The Print Year/Month Is Mandatory
The print Year/Month is a six-digit value in YYYYMM form. If it is zero/blank, the
screen shows "Printing Year / Month must not be blank !" and re-displays. Note: in
the staged source this value is supplied as an input parameter from the controller
(initial value zero there) and the staged display file defines the Year/Month
field as blocked (display only, no key-in); see BR-012 and Known Gaps.
Source: SPM800.RPG lines 98-101 (zero check, error 01, SETON 21).

### BR-003: The Print Year/Month Must Form A Valid First-Of-Month Date And Be In
### The Allowed Year Range
The entered YYYYMM is converted to the first day of that month (day 01) in
YYYYMMDD form, then converted to DDMMYYYY form. That date is validated:
- it must be a valid calendar date (month 01-12, day within the month) via
  program SGM525; if invalid, the error "Year/Month must be in YYYYMM format."
  is shown;
- it must fall inside the allowed year range via program DAT506. DAT506 reads the
  from-year and to-year from records 9911 and 9912 of the system option file
  (OPTIONX) and returns the message "Year MUST be within <from> and <to>." when
  the year is out of range; that message is shown on the screen.
Source: SPM800.RPG lines 102-136 (date build, DAT507, SGM525, DAT506).

### BR-004: The Run At Date Defaults To Today And The Run At Time To Zero
On start-up the program loads the system date (with century) via DATE10 and
pre-fills the Run at Date field with today's date (DDMMYYYY), while the Run at
Time field is pre-filled with zero. The current system date is also converted
(YMD form) to derive the current YYYYMM used in comparisons.
Source: SPM800.RPG lines 46-79 (DATGET, DATCHG, DATE10, Z-ADD defaults, DAT507,
MOVEL CURYM).

### BR-005: Immediate Print Requires Both Run At Date And Run At Time Blank
If both the Run at Date and the Run at Time are zero (blank), all run date/time
validation is skipped and, on acceptance, the controller submits the print job
immediately (no scheduling). This is the only combination that produces an
immediate submission.
Source: SPM800.RPG lines 140-143 (skip branch); SPM800CL.CLP lines 67-76.

### BR-006: The Run At Date Is Mandatory When The Run At Time Is Present
If the Run at Date is zero/blank while a run time has been entered, the screen
shows "Invalid Run at Date entered." The intended pairing is enforced as:
- Run at Date blank + Run at Time zero = immediate print (BR-005);
- Run at Date blank + Run at Time present = error 02;
- Run at Date present + Run at Time zero = error 04 ("Run at Time can only be 0 if
  the Run at Date is blank.").
Source: SPM800.RPG lines 147-150 (date blank error) and 209-212 (time zero
error).

### BR-007: The Run At Date Must Be A Valid Calendar Date In The Allowed Year
### Range And Not In The Past
When the Run at Date is present:
- it is converted (DAT505) from DDMMYYYY to a six-digit date plus century;
- it must be a valid calendar date (program IDATE, format 'SYS'); if invalid,
  "Invalid Run at Date entered." is shown;
- it must be inside the allowed year range (program DAT506); if out of range, the
  DAT506 message "Year MUST be within <from> and <to>." is shown;
- it must not be before the current system date: the run date is converted to
  YMD form with century (DATCHG) and compared against the current century and
  current YMD date; a run date in an earlier century, or in the same century but
  an earlier day, is rejected with "Run at Date cannot be before Current Date."
Source: SPM800.RPG lines 151-205 (DAT505, IDATE, DAT506, DATCHG, century/date
comparisons).

### BR-008: On Acceptance The Print Job Is Submitted To The Batch Queue, Scheduled
### Or Immediate
When the user presses Cmd 07 (Accept Print) and all validation has passed, the
program returns command key 'KG' to the controller, which:
1. looks up the batch job queue name: menu option 8228 is fetched via program
   MENU16 (which chains the OPTIONS file on the option number) and the alpha
   value is used as the job queue name;
2. converts the user's internal number, the year/month, the run date and the run
   time to character form;
3. submits the batch job: SBMJOB CMD(CALL PGM(SPM801JQ) PARM(<internal number>
   <year/month>)) JOB(SPM801JQ) JOBQ(<job queue from option 8228>);
   - when both the run date and run time are non-zero, the job is additionally
     scheduled with SCDDATE (run date) and SCDTIME (run time);
   - otherwise the job is submitted immediately to the queue;
4. calls program MSGJOBQ with parameter 'SPM801JQ' (a job-queue status message
   display; its screen is provided by display file MSGJOBFM).
The print program SPM801JQ itself is not staged; the layout of the listing it
produces is "Unable to determine from source code."
Source: SPM800CL.CLP lines 50-78; SPM800.RPG lines 248-254 (KG return).

### BR-009: The Run At Time Must Be In Range And In The Future
When the Run at Date is present, the Run at Time must be present (BR-006) and is
validated as follows (time entered as a six-digit value, hours/minutes/seconds):
- it must not be negative and must not exceed 23:59:59, otherwise "Invalid Run at
  Time entered.";
- the staged code then derives minutes as (time DIV 100) and seconds as the full
  time value, rejecting each when greater than 59 ("Invalid Run at Time entered.").
  As written, these two checks reject any time whose hour or minute part is
  non-zero (for example 09:00:00: the minute test value is 900 and the second
  test value is 90000, both greater than 59). The only times that pass the staged
  logic are of the form 00:00:SS with SS 00-59 (and 00:00:00 is caught earlier by
  BR-006 when the date is present). See Known Gaps -- this looks like a defect in
  the staged listing; the exact production behaviour is "Unable to determine from
  source code."
- if the run date equals the current system date, the run time must be later than
  the current system time; otherwise "Invalid Run at Time entered." is shown.
Source: SPM800.RPG lines 207-244 (range check, DIV 100 / Z-ADD tests, past-time
comparison against QTIME).

### BR-010: Returning From The Screen Submits Nothing
Cmd 01 (Return) at any point before acceptance sets the returned command key to
'KA' and ends the program; the controller then ends without submitting any job.
The screen re-displays (looping back to the start) on every validation failure,
so the user can correct the input and retry.
Source: SPM800.RPG lines 89-92 (KA branch); SPM800CL.CLP line 46.

### BR-011: The Batch Job Receives The User And The Print Period Only
The batch print job SPM801JQ is called with exactly two parameters: the school
user's internal number (five-digit character) and the print year/month
(six-digit character). The run date/time are used only for job scheduling and are
not passed to the print program.
Source: SPM800CL.CLP lines 57-76.

### BR-012: The Entry Screen Fields Are Blocked In The Staged Display File
In the staged display file, the three input fields -- Year/Month, Run at Date,
and Run at Time -- are all coded with I/O type B (blocked: the value is displayed
but cannot be changed from the keyboard). The only editable interaction is the
command key (Cmd 01 / Cmd 07). Combined with BR-002 (year/month supplied by the
controller at zero) this means that, strictly on the staged source, the year/month
check always fails with error 01 and the module cannot be completed. This is most
likely a staging artifact of the DDS; the production display file or menu may
supply these values differently. See Known Gaps.
Source: SPM800FM.DSPF lines 37 (YYMM), 55 (XXRUND), 60 (XRUNTM); SPM800CL.CLP
line 14 (&YYMM initial 0).

### BR-013: The Menu Control File Is Chained At Start-Up
On start-up the program opens, chains, and closes the menu control file
(MENUCTL). No field value from the chained record is referenced anywhere in the
staged listing, and the chain error condition (99) is not tested; if the chain
fails the program simply continues. The practical effect of this chain is "Unable
to determine from source code."
Source: SPM800.RPG lines 40-42.

### BR-014: Validation Errors Are Shown On The Fixed Error Line And The Screen
### Redraws
Every validation failure copies the corresponding message from the program's
message table (messages 01-06, section 10) into the screen error line (line 20),
sets a field-condition indicator (21 for year/month errors, 22 for run date
errors, 23 for run time errors), and re-displays the screen. The indicators are
cleared (21-26 reset to zero) at the start of every screen pass, before the error
line is blanked. The staged display file does not show the corresponding CF21/CF22/
CF23 field conditions; the error line itself is displayed unconditionally, so the
messages are visible regardless. The additional display purpose of indicators
21-23 is "Unable to determine from source code."
Source: SPM800.RPG lines 83-85 (clear + blank), 98-101, 121-135, 147-150, 164-181,
194-244 (SETON 21/22/23); SPM800FM.DSPF line 27 (ERROR field).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S650 Studio Booking Receipt Listing] --> B[Controller SPM800CL]
    B --> C[SGM580 school user auth, level 1, program SPM800]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SPM800, load defaults: run date today, run time 0]
    E --> F[Screen: Year/Month, Run at Date, Run at Time]
    F --> G{Cmd 01 Return}
    G -- yes --> H[End with command KA, no job]
    G -- no --> I{Year/Month present, valid month, in year range}
    I -- no --> F
    I -- yes --> J{Run date and run time both blank}
    J -- yes --> K[Skip run date/time validation]
    J -- no --> L{Run date present, valid, in year range, not before today}
    L -- no --> F
    L -- yes --> M{Run time present, in range, not in the past}
    M -- no --> F
    M -- yes --> N{Cmd 07 Accept Print}
    N -- no --> F
    K --> N
    N -- yes --> O[Return command KG to controller]
    O --> P[Controller: fetch job queue name from menu option 8228 via MENU16]
    P --> Q{Run date and time non-zero}
    Q -- yes --> R[Submit SPM801JQ to job queue, scheduled with SCDDATE and SCDTIME]
    Q -- no --> S[Submit SPM801JQ to job queue immediately]
    R --> T[Call MSGJOBQ for SPM801JQ job status, end]
    S --> T
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Print Year/Month must not be zero/blank | 01 |
| V02 | Print Year/Month must form a valid calendar first-of-month date | 06 |
| V03 | Print Year/Month must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V04 | Run at Date: present when a run time is entered; must be a valid calendar date | 02 |
| V05 | Run at Date must be inside the allowed year range | DAT506 message |
| V06 | Run at Date must not be before the current system date | 03 |
| V07 | Run at Time: must be present when the run date is entered | 04 |
| V08 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged DIV/Z-ADD checks, see BR-009) | 05 |
| V09 | If the run date is today, the run time must be after the current system time | 05 |

## 7. Data Entities

Business names; physical file names in parentheses:

- School User Authority (via SGM580) -- signed-in user profile, 'SCH' group,
  minimum level 1, program 'SPM800'
- Menu Control (MENUCTL) -- chained at start-up; no staged field usage
- System Options (OPTIONS) -- menu option 8228: batch job queue name for the
  print job (read by MENU16)
- System Option Year Range (OPTIONX) -- option 9911 (from year) and 9912 (to
  year) for date range validation (read by DAT506)
- Print Run Request (in-session screen data) -- print year/month, run at date,
  run at time
- Batch Print Job (SPM801JQ on the job queue) -- the submitted job; parameters:
  user internal number, print year/month; scheduling: run date/time

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM800CL | School user authority check ('SCH', level 1, PRGNM 'SPM800') | Available (staged, real content) |
| SPM800 | SPM800CL | Main program (this module) | Available (staged) |
| MENU16 | SPM800CL | Look up menu option 8228 (job queue name) from the OPTIONS file | Available (staged, real content) |
| SPM801JQ | SPM800CL (via SBMJOB) | Batch print program for the studio booking receipt listing | Not found |
| MSGJOBQ | SPM800CL | Job-queue status message display (parameter 'SPM801JQ') | Available (CTLSRC) |
| DATGET | SPM800 | Retrieve current system date (CYYMMDD) | Not found (staged stub only) |
| DATCHG | SPM800 | Date format conversion (SYS to/from YMD) | Not found (staged stub only) |
| DATE10 | SPM800 | System date with century (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SPM800 | Date format conversion (DMY to YMD and back) | Available (CTLSRC) |
| SGM525 | SPM800 | Validate DDMMYYYY calendar date format | Available (staged, real content) |
| DAT506 | SPM800 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM800 | Convert DDMMYYYY to DDMMYY plus century | Available (staged, real content) |
| IDATE | SPM800 | Validate six-digit date (format 'SYS') | Available (staged, real content) |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (chained at start-up; no staged field usage) |
| SPM800FM | Display (record SCRN1, entry screen) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name; by SPM800CL call chain) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912) |

## 9. Security and Authorization

- Entry authorisation: controller SPM800CL retrieves the signed-in user profile
  and calls SGM580 with group 'SCH', minimum access level 1 (variable initialised
  to 1), and program name 'SPM800' (variable initialised to 'SPM800' -- matches
  the module program name, no mismatch quirk). Returned values include the user's
  internal number, user level, school number, and special level; the internal
  number is passed into SPM800 and later to the batch job. A non-'OK' cancel code
  ends the program at once (jump to END); no error message is displayed by the
  controller.
- There is no SGM527 (cross-school) check in this module and no additional
  menu-level or object-level control visible in the staged source; access is
  otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program's message table (number, text, typical
trigger):

| # | Text |
|---|---|
| 01 | Printing Year / Month must not be blank ! |
| 02 | Invalid Run at Date entered. |
| 03 | Run at Date cannot be before Current Date. |
| 04 | Run at Time can only be 0 if the Run at Date is blank. |
| 05 | Invalid Run at Time entered. |
| 06 | Year/Month must be in YYYYMM format. |

Plus, from the date range utility DAT506 (staged): "Year MUST be within <from>
and <to>." (from/to filled from system options 9911/9912).

## 11. Known Gaps and Business Risks

- **SPM801JQ (batch print program) is not staged.** The layout, content, and
  printer routing of the studio booking receipt listing are "Unable to determine
  from source code."
- **DATGET and DATCHG are staged only as 3-line stubs.** DATGET presumably
  returns the system date in CYYMMDD form (standard RTVDTTIM *DATE layout) and
  DATCHG converts between date formats; their exact internal behaviour is
  "Unable to determine from source code."
- **Menu option 8228 (job queue name) is data-driven.** If the option record is
  missing, MENU16 leaves the alpha value blank and SBMJOB receives a blank job
  queue name (the default job queue would then be used). The option content is
  not visible in the staged source.
- **Run time validation logic appears defective in the staged listing.** The
  minutes test computes (time DIV 100), i.e. the HHMM part, and rejects it when
  greater than 59; the seconds test assigns the full HHMMSS value and rejects it
  when greater than 59. As written, any time with a non-zero hour or minute
  (for example 09:00:00) fails with "Invalid Run at Time entered." The expected
  logic (MOD 100 extractions) is not present in the staged code; the exact
  production behaviour is "Unable to determine from source code."
- **Blocked screen fields.** All three input fields are coded B (blocked) in the
  staged display file (BR-012); combined with the controller supplying the
  year/month at zero, the staged source alone cannot complete a run. Most likely
  a staging artifact of the DDS, but not verifiable from this folder.
- **'SYS' date format ambiguity.** The run date converted by DAT505 (six-digit
  DDMMYY plus century) is passed to IDATE and DATCHG with format 'SYS', while the
  earlier DATCHG call passes the CYYMMDD value from DATGET in the same 'SYS'
  format. Since DATCHG is a stub, which six-digit layout 'SYS' denotes in the
  second call is "Unable to determine from source code." If 'SYS' is CYYMMDD
  (consistent with the first call), a DDMMYY value such as 201226 (20/12/2026)
  would be misread (month 22) and the not-before-today check would reject most
  dates.
- **MENUCTL chain has no visible purpose in the staged code** (BR-013) and its
  chain error is unhandled.
- **Job queue failure is silent.** Neither the MENU16 lookup nor the SBMJOB
  submission has an error check in the controller; if the job cannot be queued,
  the user only sees what MSGJOBQ subsequently reports.

## 12. Modification History (Commented-Out Code)

This RPG contains **zero** column 7 '-' lines, so there is no commented-out
(retired) code in the program; nothing is documented as removed. The 75 column 7
'*' lines are descriptive comments only (program header, section banners, and
inline notes such as "to retrieve current system date", "Validate Year and month
FROM", "to skip validation if run at date & time are zero", "to validate run at
date", "to validate run at date year", "to validate run at date <= current
date", "to validate run at time").

The final block (lines 256-264) is the E-table for the screen message field:
the "O* T A B L E S" and "**" lines are the structural markers of the E-table
section (not commented-out code), followed by the six message strings 01-06
listed in section 10.

CLP comments are the /* */ banner blocks (header, "Retrieve School User ID",
"Call initial program", the JOBQ note, and the SUBMIT SCHEDULE JOB note) and the
/* to submit job as batch job */ style notes; no retired CL statements are
present.

Header note (RPG lines 1-6): program name SPM800, description "Print School
Studio Payment Screen", date written 14/04/2004, written by TeeCH.

## 13. Considerations for Modernisation

- Pass the print year/month into the screen as an editable (or searched) field
  instead of a blocked field, or supply a sensible default (for example the
  current YYYYMM), so the entry is self-service from the terminal.
- Fix or confirm the run time validation (BR-009): extract minutes and seconds
  with MOD 100 so that normal clock times (for example 09:00:00) are accepted.
- Add error handling around the MENU16 lookup and the SBMJOB submission, and show
  the user a clear failure message when the job cannot be queued.
- Remove or document the purpose of the start-up MENUCTL chain; handle its chain
  error condition.
- Centralise the date format conversions (DATGET/DATCHG/DAT505/DAT507/IDATE)
  into one dated utility so that the 'SYS' format is defined in a single place.
- The batch listing layout lives in SPM801JQ; bringing that program under the
  same documentation standard would complete the module specification.
