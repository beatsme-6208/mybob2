# Reg Fee Details Download By Date
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Reg Fee Details
Download By Date** module (menu S656). The module lets a school user request a
download of school registration fee details for a date range, for one school, for
all schools the user is authorised for, or for several schools selected at once.
The requested data is delivered as a CSV file sent by email to the requesting user
(the screen carries the note "Note: Receive Data in CSV format thru email"). The
interactive program only collects and validates the selection; the actual
extraction and email delivery are performed by a separate batch program
(**SPM171JQ**), whose source is not staged.

The content is derived strictly from the staged source:

- `SPM170CL.CLP` (controller, 76 lines)
- `SPM170.RPG` (main program, 429 lines; zero column 7 '-' lines, 96 column 7 '*'
  comment lines)
- `SPM170FM.DSPF` (display file, 99 lines, one record format SCRN1)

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
12. Considerations for Modernisation

## 1. System Overview

**Reg Fee Details Download By Date** is a data-download request module of the
Music School Administration System. School registration fee details (the fees
recorded against school registration activity) are extracted for a from/to date
range and delivered to the requester as a CSV file by email. The module itself
does not extract or email anything on the interactive terminal:

1. The controller reserves a work-file member for the run (programs MBRGET,
   ADDMBR, file override on the school-selection work file WRKDLC).
2. The main program checks that the signed-in user has an employee master record
   and a registered email address, then displays one selection screen: School
   (number, with a name line), Date From, Date To (both dd/mm/yyyy), and an
   optional Run at Date / Run at Time for scheduling the batch job.
3. The user can select the school by entering a school number (single school),
   leaving it blank (all authorised schools), or pressing Cmd 02 to open the
   school multi-selection subfile (several schools, stored in the work file).
4. After all validation passes, Cmd 07 (Accept Selections) records the selection
   and returns 'ACCEPT  ' to the controller; Cmd 01 (Return) returns 'CANCEL  '.
5. On acceptance the controller looks up the batch job queue name (system option
   8228 via program MENU16) and submits the batch job **SPM171JQ** with the
   from date, to date, school mode, and work-file member name. If a Run at Date
   was entered the job is scheduled for that date/time; otherwise the job is
   submitted immediately and the controller loops back to take another selection
   in the same session. The controller then calls program MSGJOBQ (parameter
   'SPM171JQ'), a job-queue status message display.

The interactive screen is titled "Sch Reg Fee Details Download By - Date" with
the note "Note: Receive Data in CSV format thru email". The command hints shown
are "Cmd 01 = Return", "Cmd 02 = Multi School" and "Cmd 07 = Accept Selections".

## 2. How to Access This Module

- Menu S656 "Reg Fee Details Download By Date" calls controller program
  **SPM170CL**.
- The controller performs **no authorisation call** (no SGM580, no GETUSR, no
  user-group check). This deviates from the standard SGM580 pattern of the
  system; entry access is enforced by the calling menu and IBM i object
  authority (see section 9).
- The controller reserves a work-file member: MBRGET returns the next available
  work-file member name, ADDMBR creates that member on the school-selection work
  file (WRKDLC), and the file is overridden to that member for the session.
- The controller calls program **SPM170** with six parameters (all initially
  blank/zero): date from, date to, school mode (one character), run at date,
  run at time, and a cancel/accept code (returned).
- SPM170 checks the employee master record and the email address of the
  signed-in user (errors 16/15), displays the selection screen, and validates
  every entry (school, dates, run date/time).
- On Cmd 01 the program returns 'CANCEL  '; the controller deletes the reserved
  work-file member (ZAPMBR) and ends.
- On Cmd 07 the program returns 'ACCEPT  '; the controller looks up the job
  queue (option 8228 via MENU16), submits the batch job **SPM171JQ**
  (scheduled when a run date was entered, immediate otherwise), calls MSGJOBQ to
  display the job status, and then either ends (scheduled path) or loops back to
  the start with a fresh work-file member (immediate path) so that further
  downloads can be requested in the same session.

## 3. User Stories

Full stories with acceptance criteria are in `SPM170-User-Stories.md`.

- US-001 | Have my prerequisite records verified before the module runs
- US-002 | Have my school access checked when I pick a specific school
- US-003 | Choose one school, all authorised schools, or several schools
- US-004 | State the from/to date range and have it validated
- US-005 | Schedule the download for a later date and time
- US-006 | Submit the download and see the job-queue confirmation
- US-007 | Submit several downloads in one session
- US-008 | Cancel out without leaving a stray work-file member

## 4. Business Rules

### BR-001: No Controller-Level Authorisation (Deviation)
The controller SPM170CL contains no SGM580, GETUSR, or any other user
authorisation call before it runs the module. Entry to the module is therefore
enforced by the calling menu and by IBM i object authority only. School-level
authorisation is instead enforced inside the RPG program (BR-007, and inside
SST632 in multi-select mode). This deviates from the standard SGM580 school-user
gate used by most modules in this system and is flagged as a deviation.
Source: SPM170CL.CLP lines 1-76 (no auth call present); SPM170.RPG lines 360-363
(SGM527 call).

### BR-002: A Work-File Member Is Reserved For Each Run
Before the selection screen runs, the controller obtains the next available
work-file member name (program MBRGET, backed by the MBRROLL counter file),
creates the member on the school-selection work file WRKDLC (program ADDMBR,
ADDPFM with retry), and overrides WRKDLC to that member for the session. The
member carries the user's school selection (single school or multi-school list)
to the batch job, which receives the member name as a parameter. Members created
for accepted runs are not deleted by the controller; only the member reserved for
the run in which the user cancels is deleted (BR-017).
Source: SPM170CL.CLP lines 32-34 (MBRGET, ADDMBR, OVRDBF).

### BR-003: The User Must Have An Employee Master Record
On start-up, and again on every screen pass, the program chains the employee
master file (SYSEMP) on the user's company number and staff number. If no record
is found, the screen shows "You do not have employee master record." and the
screen re-displays; the module cannot proceed. The staff number comes from the
user's menu preference record (chained on the signed-in user profile); if that
record does not exist the staff number is zero and the employee chain fails. The
company number comes from the first record of the general ledger control file
(GLCNTL); if that file has no record the company number is zero and the employee
chain fails as well.
Source: SPM170.RPG lines 44-50 (MENUPRF chain, GLCNTL read), 54-58 (start-up
SYSEMP chain, error 16), 78-83 (per-pass re-check).

### BR-004: The User Must Have A Registered Email Address
Because the download is delivered by email, the employee master record must
carry a non-blank email address. If the email address is blank, the screen shows
"You do not have email address,not allow to process." (verbatim, including the
missing space) and the screen re-displays; the module cannot proceed.
Source: SPM170.RPG lines 59-64 (start-up email check, error 15), 84-90 (per-pass
re-check).

### BR-005: The School Selection Is One Of Three Modes
The School entry accepts three mutually exclusive modes:
- a specific school number (three digits, key-in) -- single-school mode;
- a blank school number -- "all authorised schools" mode (the name line shows
  "(Blank = all authorised schools)");
- Cmd 02 (Multi School) -- opens the school multi-selection subfile (program
  SST632). If one or more schools are selected the name line shows
  "Multi-selected", the school number field is protected and hidden from further
  key-in, and the selection is carried in the work file; if nothing is selected
  the screen falls back to all-authorised-schools mode.
Source: SPM170.RPG lines 95-109 (Cmd 02 branch), 340-371 (CHKSTR single-school
branch); SPM170FM.DSPF lines 35-45 (school field conditions); E-table lines 410-412
(DSC messages).

### BR-006: A Single School Must Exist In The School Table
In single-school mode with a school number entered, the program chains the
school table (TBLSTR) with a key list of staff number and store/school number.
If the chain fails, the screen shows "School selected does not exist." and
re-displays. On success the school name is shown in the name line. Note: the
staged TBLSTR definition is keyed on school number only, while the code chains
with a two-field key list; the effective key matching is "Unable to determine
from source code" (see Known Gaps).
Source: SPM170.RPG lines 342-357 (KEYSTR, CHAIN TBLSTR, error 01).

### BR-007: The User Must Be Authorised For The Selected School
In single-school mode, after the school is confirmed to exist, the program calls
the school access authority check SGM527 with the staff number and the school
code. If the result is not 'Y', the screen shows "You are not authorised to
access this school." and re-displays. In multi-select
mode this check is not repeated by SPM170; the multi-select subfile SST632 filters
the schools it lists through an active-school chain (TBLSTX) and calls the same
access check (SGM527); its older SCHUAL file declaration and SCHUAL chain are
commented out in the staged source. Several of SST632's filter and call lines, and
of SGM527's sales-team loop, carry "|" marks in columns 1-5 -- change markers, not
column-7/column-8 comment markers -- so under the strict fixed-format rule those
lines remain active lines, while the surrounding C* lines are commented out; the
intended active filter beyond the user/school authority record is therefore
"Unable to determine from source code."
Source: SPM170.RPG lines 359-368 (SGM527 call, error 02); SST632.RPG GETDTA /
SGM527.RPG staged source.

### BR-008: The Date From Is Mandatory, In DDMMYYYY Format, And In The Allowed Year Range
The Date From field (dd/mm/yyyy) is validated on every screen pass:
- if it is zero/blank: "Date from must not be blank !";
- it is converted from day-month-year form to year-month-day form (program
  DAT507);
- it must be a valid calendar date in DDMMYYYY form (program SGM525, which
  returns 'Y' when the date is invalid); otherwise "Date from must be in
  DDMMYYYY format.";
- it must fall inside the allowed year range (program DAT506, which reads the
  from-year and to-year from records 9911 and 9912 of the option file OPTIONX);
  if out of range, the DAT506 message "Year MUST be within <from> and <to>." is
  shown on the screen error line.
The converted from date (YYYYMMDD form) is what is passed to the batch job.
Source: SPM170.RPG lines 115-149.

### BR-009: The Date To Is Mandatory, In DDMMYYYY Format, And In The Allowed Year Range
The Date To field (dd/mm/yyyy) is validated exactly as the Date From:
- if zero/blank: "Date to must not be blank !";
- it is converted to YYYYMMDD form (DAT507);
- it must be a valid DDMMYYYY calendar date (SGM525); otherwise "Date to must be
  in DDMMYYYY format.";
- it must be inside the allowed year range (DAT506); if out of range the DAT506
  message is shown.
Source: SPM170.RPG lines 152-184.

### BR-010: The Date From Must Not Be After The Date To
When both dates are present and individually valid, the from date (YYYYMMDD) must
be less than or equal to the to date; otherwise the screen shows "Date from must
be <= date to." and re-displays.
Source: SPM170.RPG lines 187-191.

### BR-011: An Immediate Download Is The Default
If both the Run at Date and the Run at Time are zero/blank, all run date/time
validation is skipped and, on acceptance, the controller submits the batch job
immediately (no scheduling). This is the default state of the screen (both
fields start blank). Only the blank/blank combination produces an immediate
submission; any other combination must pass the run date/time rules (BR-012,
BR-013).
Source: SPM170.RPG lines 197-202 (skip branch); SPM170CL.CLP lines 55, 66-72.

### BR-012: The Run At Date Must Be Present, Valid, In Range, And Not In The Past
When the Run at Date is not zero/blank:
- if the Run at Date is zero/blank while a run time has been entered: "Invalid
  Run at Date entered.";
- it is converted (DAT505) from DDMMYYYY to a six-digit date plus century and
  must be a valid calendar date (program IDATE, format code 'SYS'); if invalid,
  "Invalid Run at Date entered.";
- it must be inside the allowed year range (DAT506); if out of range, the DAT506
  message is shown;
- it must not be before the current system date: the date is converted to
  year-month-day form with century (DATCHG) and compared with the current
  century and date; an earlier century, or the same century with an earlier day,
  is rejected with "Run at Date cannot be before Current Date."
Source: SPM170.RPG lines 206-262.

### BR-013: The Run At Time Must Be Present, In Range, And In The Future
When a Run at Date is present, the Run at Time (entered as a six-digit
HHMMSS value) must be present and is validated as follows:
- if the time is zero while a run date is present: "Run at Time can only be 0 if
  the Run at Date is blank.";
- it must not be negative and must not exceed 23:59:59, otherwise "Invalid Run
  at Time entered.";
- the staged code then derives minutes as (time DIV 100) and seconds as the full
  time value, rejecting each when greater than 59 ("Invalid Run at Time
  entered."). As written, the minute test value is the HHMM part and the second
  test value is the full HHMMSS part, so the only times that pass these checks
  are of the form 00:00:SS with SS 01-59 (00:00:00 is caught earlier by the
  zero check). Any time with a non-zero hour or minute (for example 09:00:00)
  fails. See Known Gaps -- this looks like a defect in the staged listing; the
  exact production behaviour is "Unable to determine from source code.";
- if the run date equals the current system date, the run time must be later
  than the current system time; otherwise "Invalid Run at Time entered."
Source: SPM170.RPG lines 266-301.

### BR-014: On Acceptance The Selection Is Recorded And 'ACCEPT  ' Is Returned
When Cmd 07 (Accept Selections) is pressed and all validation has passed, the
program runs the selection-recording subroutine:
- single-school mode with a school number entered: the school mode is set to
  'Y' (specific school) and the selection is recorded in the work file using a
  write-if-absent pattern -- the program chains the work file on the school
  number and writes the record (school number, remaining fields zero/blank) only
  when no matching record exists; an existing record is left as it is;
- blank school: the school mode is set to 'N' (all authorised schools);
- multi-select mode: the mode was already set to 'Y' by the multi-select
  subfile, and the work file was already written by that subfile (which also
  removes rows for schools no longer selected); the subroutine does not alter
  it.
The program then returns the code 'ACCEPT  ' to the controller and ends.
Source: SPM170.RPG lines 305-310 (accept branch), 319-336 (WRTDTA subroutine).

### BR-015: The Batch Job Is Submitted To The Configured Queue With Four Parameters
On acceptance the controller:
1. looks up the batch job queue name: system option 8228 is fetched via program
   MENU16 (which chains the OPTIONS file on the option number and returns the
   record values by reference) and the returned alpha value (10 characters) is
   used as the job queue name;
2. converts the from date and to date to character form (both are YYYYMMDD,
   eight digits);
3. submits the batch job: SBMJOB CMD(CALL PGM(SPM171JQ) PARM(<from date> <to
   date> <school mode> <work-file member name>)) JOB(SPM171JQ)
   JOBQ(<queue from option 8228>);
   - when the run at date is non-zero, the job is additionally scheduled with
     SCDDATE (run date, six digits) and SCDTIME (run time, six digits);
   - otherwise the job is submitted immediately to the queue.
The school mode parameter is 'Y' when a specific school or a multi-school
selection was made (the detail is in the named work-file member) and 'N' when
all authorised schools are to be processed. The batch program SPM171JQ itself is
not staged; the content, layout, and email delivery of the CSV it produces are
"Unable to determine from source code."
Source: SPM170CL.CLP lines 47-72.

### BR-016: The Immediate Path Loops For Further Runs
After an immediate submission the controller calls MSGJOBQ for the job status,
clears all file overrides, and jumps back to the start label: a new work-file
member is reserved, SPM170 is run again with fresh (zeroed) parameters, and the
user sees the selection screen again. The user can therefore submit several
download runs in one session. The scheduled path does not loop: it calls
MSGJOBQ and ends the program.
Source: SPM170CL.CLP lines 55-72 (IMMED1 loop), 32-37 (start label).

### BR-017: On Cancel The Reserved Work-File Member Is Deleted
Cmd 01 (Return) at any point before acceptance sets the returned code to
'CANCEL  ' and ends SPM170. The controller then deletes the work-file member
reserved for that run (program ZAPMBR on WRKDLC) and ends. Members created for
runs already accepted earlier in the session are not deleted by the controller
(the batch jobs need them); whether the batch job deletes its own member is
"Unable to determine from source code."
Source: SPM170.RPG lines 72-75 (CANCEL code); SPM170CL.CLP lines 39-41, 74.

### BR-018: Validation Failures Re-Display The Screen With The Error On The Error Line
Every validation failure copies the corresponding message from the program's
message table (messages 01-16, section 10) into the screen error line (row 21),
sets the field-highlight condition for the offending field (school number, date
from, date to, run at date, or run at time), and re-displays the screen. At the
start of every screen pass the error line is blanked and the highlight
conditions are cleared, so the user corrects the input and retries. The employee
record and email checks (BR-003, BR-004) are repeated on every screen pass as
well.
Source: SPM170.RPG lines 68-70 (clear + blank), and the SETON points at lines
80-88, 117-148, 154-190, 207-300; SPM170FM.DSPF lines 84 (error line), 39-45,
53-63, 73-80 (field conditions).

### BR-019: The Screen Title And Control String Come From The Menu Control File
On start-up the program opens, chains, and closes the menu control file
(MENUCTL). The screen's centre-title and control-string display fields share
their names with menu control fields (CTLCTR, CTLSCR), so a successful chain
fills the screen title area from the file. The chain is keyed by a two-field key
list that holds zero values at that point, and the staged menu control
definition does not show a key, so whether the chain finds a record is "Unable
to determine from source code"; the chain error condition is ignored either
way, and the title fields simply remain blank on failure.
Source: SPM170.RPG lines 36-42; SPM170FM.DSPF lines 23 (CTLCTR), 86 (CTLSCR);
MENUCTL.pf (staged, fields CTLNAM/CTLCTR/CTLSHT/CTLSCR/CTLUS1-5, no key).

### BR-020: The Batch Job Is The Sole Delivery Mechanism
Nothing is printed or displayed as the download result by the interactive
program. The delivered artifact is a CSV file sent by email to the requesting
user, produced by the batch program SPM171JQ (hence the email-address gate in
BR-004). The selection screen states this explicitly: "Note: Receive Data in CSV
format thru email". The exact report content and the email mechanics are
"Unable to determine from source code." (SPM171JQ not staged).
Source: SPM170FM.DSPF lines 93-94 (screen note); SPM170CL.CLP lines 58-61, 66-69
(SPM171JQ submission).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S656 Reg Fee Details Download By Date] --> B[Controller SPM170CL]
    B --> C[Reserve work-file member: MBRGET, ADDMBR, OVRDBF WRKDLC]
    C --> D[Run SPM170 with blank parameters]
    D --> E[Check employee master record and email address]
    E --> F[Screen: School, Date From, Date To, Run at Date, Run at Time]
    F --> G{Employee record found and email present}
    G -- no --> H[Error 16 or 15 shown, re-display]
    H --> F
    G -- yes --> I{Cmd 01 Return}
    I -- yes --> J[Return CANCEL, controller deletes member, end]
    I -- no --> K{Cmd 02 Multi School}
    K -- yes --> L[SST632 school multi-select subfile]
    L --> M[Mode Y if schools selected, N otherwise]
    M --> N
    K -- no --> N{School number entered}
    N -- no --> O[Mode N, all authorised schools]
    N -- yes --> P{School exists in TBLSTR}
    P -- no --> Q[Error 01, re-display]
    Q --> F
    P -- yes --> R{User authorised for school via SGM527}
    R -- no --> S[Error 02, re-display]
    S --> F
    R -- yes --> T[Mode Y, school name displayed]
    O --> U{Date From present, valid format, in year range}
    T --> U
    M --> U
    U -- no --> F
    U -- yes --> V{Date To present, valid format, in year range}
    V -- no --> F
    V -- yes --> W{Date From less than or equal to Date To}
    W -- no --> F
    W -- yes --> X{Run at Date and Run at Time both blank}
    X -- yes --> Y[Skip run date and time validation]
    X -- no --> Z{Run date and time valid and not in the past}
    Z -- no --> F
    Z -- yes --> Y
    Y --> AA{Cmd 07 Accept Selections}
    AA -- no --> F
    AA -- yes --> AB[Record selection in work file, return ACCEPT]
    AB --> AC[Controller: job queue name from option 8228 via MENU16]
    AC --> AD{Run at Date non-zero}
    AD -- yes --> AE[Submit SPM171JQ scheduled with SCDDATE and SCDTIME]
    AD -- no --> AF[Submit SPM171JQ immediately]
    AE --> AG[Call MSGJOBQ for SPM171JQ status, end]
    AF --> AH[Call MSGJOBQ for SPM171JQ status]
    AH --> C
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Employee master record exists for the user (company + staff) | 16 |
| V02 | Employee master record carries a non-blank email address | 15 |
| V03 | Single-school mode: the school exists in the school table (TBLSTR) | 01 |
| V04 | Single-school mode: the user is authorised for the school (SGM527) | 02 |
| V05 | Date From must not be zero/blank | 05 |
| V06 | Date From must be a valid DDMMYYYY calendar date | 06 |
| V07 | Date From must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V08 | Date To must not be zero/blank | 07 |
| V09 | Date To must be a valid DDMMYYYY calendar date | 08 |
| V10 | Date To must be inside the allowed year range | DAT506 message |
| V11 | Date From must be less than or equal to Date To | 09 |
| V12 | Run at Date: present when a run time is entered; valid calendar date | 11 |
| V13 | Run at Date must be inside the allowed year range | DAT506 message |
| V14 | Run at Date must not be before the current system date | 12 |
| V15 | Run at Time: must be present when the run date is entered | 13 |
| V16 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged minute/second checks, see BR-013) | 14 |
| V17 | If the Run at Date is today, the Run at Time must be after the current system time | 14 |

## 7. Data Entities

Business names; physical file names in parentheses:

- Menu Control (MENUCTL) -- screen title and control string (chained at
  start-up)
- User Menu Preference (MENUPRF) -- staff number for the signed-in user profile
- General Ledger Control (GLCNTL) -- the user's company number (first record)
- Employee Master (SYSEMP) -- employee record and email address (chain key:
  company number + staff number); file definition not staged
- School Master (TBLSTR) -- school number and name; existence and name lookup
- School Selection Work File (WRKDLC) -- per-run work-file member holding the
  selected school(s); members created and deleted by ADDMBR/ZAPMBR
- Work-File Name Counter (MBRROLL) -- next available member name (used by
  MBRGET); file definition not staged
- System Options (OPTIONS) -- option 8228: batch job queue name (read by MENU16)
- System Option Year Range (OPTIONX) -- options 9911 (from year) and 9912 (to
  year) for date validation (read by DAT506); file definition not staged
- Download Run Request (in-session screen data) -- date from, date to, school
  mode, run at date, run at time
- Batch Download Job (SPM171JQ on the job queue) -- the submitted job;
  parameters: from date, to date, school mode, work-file member name
- CSV Email Delivery (output of SPM171JQ, not staged) -- the CSV file emailed
  to the requester

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM170 | SPM170CL | Main program (this module) | Available (staged) |
| MBRGET | SPM170CL | Next available work-file member name (MBRROLL counter) | Available (staged, real content) |
| ADDMBR | SPM170CL | Add the work-file member to WRKDLC (ADDPFM with retry) | Available (staged, real content) |
| ZAPMBR | SPM170CL | Delete the work-file member on cancel (RMVM with retry) | Available (staged, real content) |
| MENU16 | SPM170CL | Look up menu option 8228 (job queue name) from the OPTIONS file | Available (staged, real content) |
| SPM171JQ | SPM170CL (via SBMJOB) | Batch extraction and CSV email of registration fee details | Not found |
| MSGJOBQ | SPM170CL | Job-queue status message display (parameter 'SPM171JQ') | Available (CTLSRC) |
| SST632 | SPM170 | School multi-selection subfile (Cmd 02); writes selections to WRKDLC | Available (staged, real content) |
| SGM527 | SPM170 | School access authority check (staff number + school code) | Available (staged, real content) |
| DAT507 | SPM170 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM525 | SPM170 | Validate DDMMYYYY calendar date (returns Y when invalid) | Available (staged, real content) |
| DAT506 | SPM170 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM170 | Convert DDMMYYYY to six-digit date plus century | Available (staged, real content) |
| IDATE | SPM170 | Validate six-digit date (format 'SYS') | Available (staged, real content) |
| DATCHG | SPM170 | Date format conversion (SYS to YMD with century) | Not found (staged stub only) |
| DATGET | SPM170 | Retrieve current system date | Not found (staged stub only) |
| DATE10 | SPM170 | System date with century (DDMMYYYY) | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM170FM | Display (record SCRN1, selection screen) |
| MENUCTL | Read (chained at start-up for title/control string; chain key not traceable) |
| MENUPRF | Read (chained on signed-in user profile -- staff number) |
| GLCNTL | Read (first record -- company number) |
| SYSEMP | Read (chained on company + staff -- record existence, email address); definition not staged |
| TBLSTR | Read (chained -- school existence and name) |
| WRKDLC | Update (per-run work-file member; members managed by ADDMBR/ZAPMBR) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912); definition not staged |
| MBRROLL | Read/Update (by MBRGET -- member name counter); definition not staged |

## 9. Security and Authorization

- Entry authorisation: **none in the controller.** SPM170CL contains no SGM580,
  GETUSR, or other user-group check (flagged as a deviation from the system
  standard). Entry access is enforced by the calling menu and by IBM i object
  authority.
- School-level authorisation: the RPG program calls SGM527 (staff number +
  school code) for a single-school selection; a result other than 'Y' is
  rejected with error 02. SGM527 returns 'Y' when a user/school authority
  record (SCHUAL) exists for the staff number and school code. Its staged
  listing additionally contains a sales-team/staff (MKTSLP) loop with an
  active-school (TBLSTX) chain; parts of that section are C*-commented, several
  remaining lines carry '|' marks in columns 1-5 (change markers, which do not
  disable a line under the strict fixed-format rule), and the program's own
  change note "Only Check TBLSTX since only chk access auth" (16/10/14) points
  to a TBLSTX-focused follow-on check; the effective behaviour of that section
  is "Unable to determine from source code." In
  multi-select mode the per-school filtering is performed inside SST632 through
  an active-school (TBLSTX) chain and a call to SGM527; the older SCHUAL file
  declaration and SCHUAL chain in SST632 are commented out, and several of the
  filter/call lines carry '|' change markers, so the exact active filter is
  "Unable to determine from source code." In
  all-authorised-schools mode (blank
  school) no per-school check is made by the staged interactive code; the scope
  of the batch job in that mode is "Unable to determine from source code."
  (SPM171JQ not staged).
- Prerequisite records: an employee master record (SYSEMP) must exist for the
  user (error 16) and must carry a non-blank email address (error 15), because
  the result is delivered by email.
- The signed-in user profile is obtained from the system window (I-spec on the
  SDS window) and used to chain the user menu preference file for the staff
  number; if the preference record is missing the staff number is zero and the
  employee check fails.

## 10. Error Messages

Messages as defined in the program's message table (the table declares 17
messages of 60 characters; 16 are listed, message 17 is absent):

| # | Text |
|---|---|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Date from must not be blank ! |
| 06 | Date from must be in DDMMYYYY format. |
| 07 | Date to must not be blank ! |
| 08 | Date to must be in DDMMYYYY format. |
| 09 | Date from must be <= date to. |
| 10 | Please enter 'Y' or 'N'. |
| 11 | Invalid Run at Date entered. |
| 12 | Run at Date cannot be before Current Date. |
| 13 | Run at Time can only be 0 if the Run at Date is blank. |
| 14 | Invalid Run at Time entered. |
| 15 | You do not have email address,not allow to process. |
| 16 | You do not have employee master record. |

Messages 03, 04, and 10 are declared but not referenced by any code in the
staged listing (leftover messages). In addition, the date range utility DAT506
(staged) supplies: "Year MUST be within <from> and <to>." (from/to filled from
system options 9911/9912), written directly to the screen error line.

The school name line uses a separate three-message table: "(Blank = all)",
"(Blank = all authorised schools)", "Multi-selected". Message 1 is not used by
the staged code; message 2 is the default and the blank-school text, and
message 3 is shown in multi-select mode.

## 11. Known Gaps and Business Risks

- **SPM171JQ (batch extraction/email program) is not staged.** The content,
  layout, scope, and email mechanics of the CSV download are "Unable to
  determine from source code."
- **No controller-level authorisation (BR-001).** Deviation from the standard
  SGM580 gate; entry is controlled by the menu and object authority only.
- **The employee/email preconditions can only be cleared outside this module.**
  Errors 15 and 16 are re-checked on every screen pass; when they fire the
  screen simply re-displays with the error, so the user cannot correct the
  underlying data from within the module. The only exit is Cmd 01 (Return),
  which cancels the run -- effectively a soft lock for users with a missing
  employee record or a blank email address.
- **Work file is a shared multi-purpose file.** WRKDLC is used by several
  modules for different purposes; the staged JDA definition (WRKDLC.pf,
  "Delivery Charge Work File") keys on store number + department number and
  carries charge amount fields. SPM170 and SST632 use only the store/school
  number field and leave the rest zero/blank. What the batch job reads back from
  the member is "Unable to determine from source code." (SPM171JQ not staged).
- **File definitions not staged.** SYSEMP (employee master), MKTSLP (sales
  team/staff), TBLSTX (school status/active flag), OPTIONX (year range options)
  and MBRROLL (member name counter) have no staged file definition; their exact
  fields are "Unable to determine from source code."
- **Work-file and school-table staged definitions differ from how the code
  uses them.** The staged TBLSTR definition is the JDA "MMS Store Table" keyed
  on school number only, while the code chains it with a two-field key list
  (staff number, store/school number); whether the production school table
  carries that key, and how OPM matches the key lists, is "Unable to determine
  from source code." (The same two-field key list is also defined in the staged SST632 source, but there its only chained use is retired in the staged listing: SST632 reads the school table sequentially and delegates the authority check to SGM527.)
- **Run time validation logic appears defective in the staged listing
  (BR-013).** The minutes test computes (time DIV 100), i.e. the HHMM part, and
  rejects it when greater than 59; the seconds test assigns the full HHMMSS
  value and rejects it when greater than 59. As written, only times of the form
  00:00:01 to 00:00:59 pass, so scheduling a download for a normal clock time
  (for example 09:00:00) would be rejected with "Invalid Run at Time entered."
  The expected logic (MOD 100 extractions) is not present; the exact production
  behaviour is "Unable to determine from source code."
- **DATGET and DATCHG are staged only as 3-line stubs.** DATGET presumably
  returns the system date and DATCHG converts between date formats; their exact
  behaviour and the 'SYS' six-digit layout are "Unable to determine from source
  code." IDATE validates the run date with format code 'SYS', but the value it
  receives was produced by DAT505 in DDMMYY form; whether 'SYS' denotes DDMMYY
  or another layout cannot be confirmed.
- **The MENUCTL chain key is not traceable (BR-019)** and its chain error is
  ignored; the screen title fields may be blank if the chain fails.
- **Menu option 8228 (job queue name) is data-driven.** If the option record is
  missing, MENU16 leaves the alpha value blank and SBMJOB receives a blank job
  queue name. Neither the MENU16 lookup nor the SBMJOB submission has an error
  check; a queue failure is silent apart from what MSGJOBQ subsequently shows.
- **Work-file member lifecycle.** Members of accepted runs are not deleted by
  the controller (only the member of a cancelled run is). Whether SPM171JQ
  deletes its own member after completion is "Unable to determine from source
  code."; if not, members accumulate in WRKDLC.
- **Leftover definitions.** Error messages 03/04/10 and DSC message 1 are
  declared but unused; control function 04 is defined in the display file but
  no Cmd 04 handling exists in the program; the I-spec window fields (user
  date/time string fragments) and the current-YYYYMM value computed in
  initialisation are never referenced; indicator 23 is reset but never set. The
  display file TEXT reads "Event performance reporting selection screen", which
  does not match this module (copy artifact).
- **Commented-out / retired code.** The RPG contains zero column 7 '-' lines,
  so there is no commented-out (retired) RPG code. The 96 column 7 '*' lines
  are descriptive comments only (program header, section banners, and inline
  notes such as "Cmd 01 = Return", "Cmd 02 = Select school", "Multi-Select
  School", "Check employee master rec", "Validate entered data", "Validate
  date from & date to", "to skip validation if run at date & time are zero",
  "to validate run at date", "to validate run at date year", "to validate run
  at date <= current date", "To validate run at time", and the WRTDTA / CHKSTR
  / INIT subroutine banners). The final block (lines 409-429) is the E-table
  for the screen message fields: the "** DSC" and "** ERR" lines are the
  structural markers of the E-table section (not commented-out code), followed
  by the three school-name-line messages and the sixteen error messages listed
  in section 10. The CLP contains one commented-out statement: line 43,
  `/* GOTO INTERACT */` -- a retired branch to an INTERACT label that no longer
  exists in the controller (no INTERACT label is defined anywhere in the
  staged CLP). The remaining CLP comments are the header banner (lines 1-8) and
  the section note "RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ"
  (line 45); no other retired CL statements are present.

## 12. Considerations for Modernisation

- Add the standard SGM580 (or GETUSR) authorisation gate to the controller, as
  used by the rest of the system.
- Fix or confirm the run time validation (BR-013): extract minutes and seconds
  with MOD 100 so that normal clock times (for example 09:00:00) are accepted,
  or remove the broken checks and rely on the range check alone.
- Stage and confirm the DDS for SYSEMP, TBLSTR (the production school table),
  TBLSTX, MKTSLP, OPTIONX and MBRROLL; replace the stubbed DATGET/DATCHG with
  one dated date utility so the 'SYS' format is defined in a single place.
- Add error handling around the MENU16 lookup and the SBMJOB submission, and
  show the user a clear failure message when the job cannot be queued.
- Define the work-file member lifecycle end to end (deletion after the batch
  job completes) to avoid member accumulation in WRKDLC; consider replacing the
  shared multi-purpose work file with a module-specific selection object.
- Provide a user-facing escape or clear instruction for the employee/email
  preconditions (currently a re-display loop with only Cmd 01 as exit).
- Remove the leftover messages, fields, indicators and the unused CF04, and
  correct the display file TEXT to describe this module.
- Bringing SPM171JQ under the same documentation standard (once its source is
  staged) would complete the module specification.
