# Studio Booking Receipt Listing -- Complete Functional Specification
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S650 | Primary Program: SPM800 | Controller: SPM800CL | Screen: SPM800FM (record SCRN1)

---

## 1. Overview

### 1.1 Purpose
The **Studio Booking Receipt Listing** module lets a school user request a print
of the studio (practice room) booking receipt listing for one year/month. Studio
bookings are paid practice-room rentals, and the receipt listing for a chosen
year/month is a financial record kept by the school. The module is a batch-print
request: it collects the print period and an optional run date/time, then
submits a batch job to a configured job queue. The actual listing is produced by
the batch print program **SPM801JQ**, whose source is not staged; the layout of
the printed listing is "Unable to determine from source code."

### 1.2 Scope
In scope: controller program SPM800CL, main program SPM800, display file
SPM800FM (one record format), and the job submission logic. Out of scope: the
batch print program SPM801JQ (not staged) and the report layout it produces.

Source basis (staged, verified):
- SPM800CL.CLP (81 lines)
- SPM800.RPG (265 lines; zero column 7 '-' lines; 75 column 7 '*' comment lines)
- SPM800FM.DSPF (64 lines)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

### 1.3 Actors
- **School administration user** -- signed-in user authorised for the 'SCH'
  school user group at access level 1 or higher; requests, validates, and
  submits the print run.
- **Batch system** -- job queue that receives and runs the print job at the
  scheduled date/time, or immediately.

### 1.4 Entry
Menu S650 "Studio Booking Receipt Listing" calls controller program **SPM800CL**
directly (the menu control file is not chained by the controller).

## 2. Access and Authorization

Exact controller authentication (SPM800CL.CLP lines 4-37):

1. `RTVUSRPRF RTNUSRPRF` retrieves the signed-in user profile.
2. The minimum access level is initialised to **1** (decimal, variable pre-set
   to 1 before the call).
3. The school user authority check is invoked:
   `CALL PGM(SGM580) PARM('SCH' <user profile> <min level> <internal number>
   <user level> <program name> <cancel code> <school number> <special level>)`
   - group: **'SCH'**
   - program name parameter: **'SPM800'** (variable initialised to 'SPM800' --
     it matches the module program name; no mismatch quirk)
   - returned values: user's internal number (5 digits), user level, cancel
     code, school number, special level.
4. **Failure path:** if the returned cancel code is not **'OK'**, the
   controller jumps to its END label and ends. The module never runs: no
   screen is shown, no message is displayed by the controller, and no job is
   submitted.
5. On success the controller calls program SPM800 with five parameters: the
   user's internal number, a two-character command-key field (returned), the
   print year/month, the run at date, and the run at time.

There is **no SGM527** (cross-school) check in this module, and no additional
menu-level or object-level control visible in the staged source; access is
otherwise enforced by the calling menu and IBM i object authority.

## 3. Screen Layout (SPM800FM, record SCRN1, 24 x 80)

| Row | Col | Element | Type | Description |
|---|---|---|---|---|
| 1 | 1 | literal "SPM800" | O | program id, white |
| 1 | 18 | Centre title (CTLCTR) | O | menu centre title (40 chars, white, reverse video) |
| 1 | 63 | literal "Date.:" | O | white |
| 1 | 70 | System date (SYSDAT) | O | 8-digit, displayed DD/MM/YY, yellow, underlined |
| 2 | 18 | Screen title | O | "Studio Receipt Listing Printing" (white, reverse video) |
| 2 | 63 | literal "Time.:" | O | white |
| 2 | 70 | System time (TIME) | O | HH:MM:SS, yellow, underlined |
| 5 | 16 | literal "To Print Studio Listing For" | O | underlined |
| 7 | 16 | literal "Year / Month.......:" | O | white |
| 7 | 38 | Print Year/Month (YYMM) | B | 6-digit, zero-decimal, edited Z (blocked: display only in staged DDS) |
| 7 | 47 | literal "(yyyymm)" | O | white |
| 11 | 16 | literal "Run at Date.........:" | O | white |
| 11 | 38 | Run at Date (XXRUND) | B | 8-digit, displayed DD/MM/YYYY (blocked in staged DDS) |
| 11 | 49 | literal "(dd/mm/yyyy)" | O | white |
| 12 | 16 | literal "Run at Time.........:" | O | white |
| 12 | 38 | Run at Time (XRUNTM) | B | 6-digit, displayed HH:MM:SS (blocked in staged DDS) |
| 12 | 49 | literal "(hh:mm:ss)" | O | white |
| 20 | 11 | Error message (ERROR) | O | 60 chars, high intensity; blanked by a field condition (indicator 21) |
| 21 | 2 | Control string (CTLSCR) | O | 78 chars, white |
| 22 | 2 | literal "Cmd 01 = Return" | O | white |
| 22 | 59 | literal "Cmd 07 = Accept Print" | O | red |

Screen attributes: CHGINPDFT(CS), PRINT, CF01, CF07, CF02. The three entry
fields (Year/Month, Run at Date, Run at Time) are coded I/O type B (blocked) in
the staged display file -- see section 8, BR-012; the field conditions on rows
7/11/12 (indicators 21/22/23) highlight the relevant field in reverse video and
pink when the corresponding error condition is set.

## 4. Input Fields (Business View)

| Field | Required | Format | Default | Rules |
|---|---|---|---|---|
| Print Year/Month | Yes | 6-digit YYYYMM | zero (supplied by the controller) | Must not be blank/zero; must form a valid calendar first-of-month date; year must be inside the allowed year range (system options 9911 to 9912). |
| Run at Date | Paired with Run at Time | 8-digit DD/MM/YYYY | system date (today) | Valid calendar date; inside the allowed year range; must not be before the current system date. Mandatory when a Run at Time is entered. |
| Run at Time | Paired with Run at Date | 6-digit HH:MM:SS | zero | Mandatory when a Run at Date is entered; must be in range 00:00:00-23:59:59 (plus the staged minute/second range checks, see BR-009); if the Run at Date is today, must be after the current system time. |
| Command key | Yes | 2 digits | -- | 01 = Return, 07 = Accept Print. |

## 5. Command Line

| Cmd | Function | Effect |
|---|---|---|
| 01 | Return | Cancel at any point: the program returns command 'KA' to the controller, which ends. No job is submitted. |
| 07 | Accept Print | Runs all validations. On any failure the screen re-displays with the error message. On success the program returns command 'KG'; the controller submits the batch print job (scheduled or immediate) and displays the job-queue status. |

## 6. Processing Flow

### Step 1 -- Controller authentication (SPM800CL)
The controller retrieves the signed-in user profile and runs the SGM580 school
user check (section 2). A non-'OK' cancel code ends the controller at once.
On success it calls SPM800 with the internal number, a blank command-key
field, the year/month (zero), and blank run date/time.

### Step 2 -- Main program initialisation (SPM800)
1. The menu control file (MENUCTL) is opened, chained, and closed; no field
   value from the chained record is used in the staged listing (BR-013).
2. The current system date is retrieved (DATGET) and converted to
   year-month-day form with century (DATCHG).
3. The system date with century (DATE10, DDMMYYYY) is pre-filled into the
   Run at Date field; the Run at Time field is pre-filled with zero.
4. The current system date is converted to YMD form (DAT507) and the first
   six digits (current YYYYMM) are kept for comparisons.

### Step 3 -- Screen loop (per display pass)
1. At the start of every pass, the field-condition indicators (21-26) are
   cleared and the error line is blanked.
2. The screen is displayed.
3. **Cmd 01 (Return):** the returned command key is set to 'KA' and the
   program ends (no validation, no job).
4. **Print Year/Month validation** (applied to Cmd 07 and to any other
   non-Return command pass):
   - blank/zero -> message 01 ("Printing Year / Month must not be blank !");
   - the value is converted to the first day of the month in YMD and then DMY
     form (DAT507) and checked:
     - not a valid calendar date (SGM525) -> message 06 ("Year/Month must be
       in YYYYMM format.");
     - year outside the allowed range (DAT506, options 9911/9912) -> the
       DAT506 message ("Year MUST be within <from> and <to>.") is shown.
5. **Run date/time skip test:** if both the Run at Date and the Run at Time
   are zero, all run date/time validation is skipped (immediate print path).
6. **Run at Date validation** (only when not skipped):
   - date blank/zero -> message 02 ("Invalid Run at Date entered.");
   - date converted to six-digit form plus century (DAT505) and checked as a
     valid calendar date in 'SYS' format (IDATE) -> invalid: message 02;
   - year range check (DAT506) -> the DAT506 message is shown;
   - converted to YMD with century (DATCHG) and compared with the current
     century and date -> earlier than today: message 03 ("Run at Date cannot
     be before Current Date.").
7. **Run at Time validation** (only when not skipped):
   - time zero while a date is present -> message 04 ("Run at Time can only be
     0 if the Run at Date is blank.");
   - time outside 00:00:00-23:59:59 -> message 05 ("Invalid Run at Time
     entered.");
   - staged minute/second range checks (time DIV 100 and the full time value,
     each rejected when greater than 59) -> message 05; see BR-009 for the
     defect observation on these staged checks;
   - if the run date equals today, the run time must be later than the current
     system time -> otherwise message 05.
8. On any failure the corresponding message is copied to the error line, the
   matching field-condition indicator is set (21 = year/month, 22 = run date,
   23 = run time), and the screen re-displays (the user corrects and retries).
9. When all validation passes, the program waits for the next command; Cmd 07
   with clean input proceeds to Step 4.

### Step 4 -- Accept (SPM800)
On Cmd 07 after clean validation the returned command key is set to 'KG' and
the program ends.

### Step 5 -- Controller submission (SPM800CL)
1. If the command key is 'KA' (Return), the controller ends (no job).
2. The batch job queue name is looked up: menu option **8228** is fetched via
   program **MENU16** (which chains the OPTIONS file on the option number) and
   the returned alpha value (10 chars) is used as the job queue name.
3. The user's internal number, the year/month, the run date, and the run time
   are converted to character form.
4. The batch job is submitted:
   `SBMJOB CMD(CALL PGM(SPM801JQ) PARM(<internal number> <year/month>))
   JOB(SPM801JQ) JOBQ(<queue from option 8228>)`
   - when both the run date and run time are non-zero, the job is additionally
     scheduled with SCDDATE (run date) and SCDTIME (run time);
   - otherwise (both blank) the job is submitted immediately.
5. The controller calls program **MSGJOBQ** with parameter 'SPM801JQ' to
   display the job-queue status, then ends.

## 7. Validation and Error Messages

### 7.1 Validation summary

| # | Rule | Error shown |
|---|---|---|
| V01 | Print Year/Month must not be zero/blank | 01 |
| V02 | Print Year/Month must form a valid calendar first-of-month date | 06 |
| V03 | Print Year/Month must be inside the allowed year range | DAT506 message |
| V04 | Run at Date: present when a run time is entered; must be a valid calendar date | 02 |
| V05 | Run at Date must be inside the allowed year range | DAT506 message |
| V06 | Run at Date must not be before the current system date | 03 |
| V07 | Run at Time: must be present when the run date is entered | 04 |
| V08 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged DIV/Z-ADD checks, see BR-009) | 05 |
| V09 | If the run date is today, the run time must be after the current system time | 05 |

### 7.2 Error messages (verbatim from the program message table)

| # | Text |
|---|---|
| 01 | Printing Year / Month must not be blank ! |
| 02 | Invalid Run at Date entered. |
| 03 | Run at Date cannot be before Current Date. |
| 04 | Run at Time can only be 0 if the Run at Date is blank. |
| 05 | Invalid Run at Time entered. |
| 06 | Year/Month must be in YYYYMM format. |

Plus, from the date range utility DAT506 (staged): "Year MUST be within
<from> and <to>." (from/to filled from system options 9911/9912).

## 8. Business Rules (complete Business Rules Wiki embedded below; identical to SPM800-Business-Rules-Wiki.md)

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

## 9. User Stories (complete User Stories embedded below; identical to SPM800-User-Stories.md)

# Studio Booking Receipt Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Studio Booking Receipt Listing**
module (menu S650, program SPM800 / controller SPM800CL). Every story is
traceable to the staged source (`SPM800CL.CLP`, `SPM800.RPG`, `SPM800FM.DSPF`).
Acceptance criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S650 -- Studio Booking Receipt Listing |
| Primary Program | SPM800 |
| Controller | SPM800CL |
| Menu | S650 Studio Booking Receipt Listing |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SPM800CL.CLP (81L), SPM800.RPG (265L), SPM800FM.DSPF (64L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Security | US-001, US-002, US-003 |
| Epic 2: Scheduling the Batch Print | US-004, US-005 |
| Epic 3: Submission and Confirmation | US-006, US-007, US-008 |

## How to Access This Module

Menu S650 "Studio Booking Receipt Listing" runs controller SPM800CL. After the
school user authorisation check (SGM580, group 'SCH', minimum level 1, program
'SPM800') succeeds, the user sees a single screen titled "Studio Receipt Listing
Printing" with the line "To Print Studio Listing For" and fields for Year/Month
(yyyymm), Run at Date (dd/mm/yyyy, pre-filled with today), and Run at Time
(hh:mm:ss, pre-filled with zero). The command hints are "Cmd 01 = Return" and
"Cmd 07 = Accept Print".

## Epic 1: Entry and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority
before anything runs, so that only authorised school users can request studio
receipt listings.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school
  authority check (SGM580, group 'SCH', minimum level 1, program 'SPM800').
- If the check does not return 'OK', the controller ends immediately and no
  screen is shown.
- On success, my internal user number is available to the module and is later
  passed to the batch print job.

### US-002 | Choose the year/month to print and have it validated
As a **school administration user**, I want to state which year/month the studio
booking receipt listing should cover, so that I get the right financial period.
Acceptance criteria:
- The Year/Month is expressed as six digits in YYYYMM form.
- If it is blank/zero, the message "Printing Year / Month must not be blank !"
  is shown and I can re-enter.
- If it does not form a valid calendar first-of-month date, the message "Year/
  Month must be in YYYYMM format." is shown.
- If the year is outside the allowed year range (system options 9911 to 9912),
  the message "Year MUST be within <from> and <to>." is shown.
- The accepted year/month is passed to the batch print job.

### US-003 | Have a sensible default for the run date
As a **school administration user**, I want the Run at Date field pre-filled
with today's date and the Run at Time pre-filled with zero, so that I see the
current state before I choose to schedule or run immediately.
Acceptance criteria:
- On screen entry, the Run at Date shows today's date (dd/mm/yyyy) and the Run
  at Time shows zero.
- The screen also displays the system date and time in the header.

## Epic 2: Scheduling the Batch Print

### US-004 | Schedule the print job for a later date and time
As a **school administration user**, I want to enter a future Run at Date and
Run at Time so that the listing is printed by the batch system at a convenient
moment.
Acceptance criteria:
- I can enter a Run at Date (dd/mm/yyyy) and a Run at Time (hh:mm:ss).
- The Run at Date must be a valid calendar date; otherwise "Invalid Run at Date
  entered." is shown.
- The Run at Date must be within the allowed year range; otherwise the year
  range message is shown.
- The Run at Date must not be before the current system date; otherwise "Run at
  Date cannot be before Current Date." is shown.
- When I accept, the controller schedules the batch job with SCDDATE (run date)
  and SCDTIME (run time).

### US-005 | Understand the run date and time validation messages
As a **school administration user**, I want clear, specific messages when my
run date/time combination is inconsistent, so that I can correct it quickly.
Acceptance criteria:
- Run at Date blank with a Run at Time entered: "Invalid Run at Date entered."
- Run at Date present with Run at Time zero: "Run at Time can only be 0 if the
  Run at Date is blank."
- Run at Time outside 00:00:00-23:59:59, or failing the staged minute/second
  range checks: "Invalid Run at Time entered." (see Business Rules BR-009 for
  the defect observation on the staged checks).
- If the Run at Date is today and the Run at Time is already past the current
  system time: "Invalid Run at Time entered."
- Any failure returns me to the same screen with the message on the error line.

## Epic 3: Submission and Confirmation

### US-006 | Have the print job submitted to the correct batch queue
As a **school administration user**, I want the print job to go to the job
queue configured for this purpose, so that it runs with the school's batch
setup.
Acceptance criteria:
- On Cmd 07 (Accept Print), the controller looks up menu option 8228 (via
  MENU16) and uses its value as the batch job queue name.
- The job SPM801JQ is submitted with exactly two parameters: my internal user
  number and the print year/month.
- If both the Run at Date and Run at Time are blank, the job is submitted
  immediately; otherwise it is scheduled.

### US-007 | See confirmation that the job was queued
As a **school administration user**, I want a confirmation display about the
queued print job after I accept, so that I know the request was taken.
Acceptance criteria:
- After the job is submitted, the controller calls MSGJOBQ with parameter
  'SPM801JQ', which displays the job-queue status for that job.

### US-008 | Cancel out without submitting any print job
As a **school administration user**, I want to leave the module at any point
without submitting a print job, so that a mistaken entry cannot trigger a
batch run.
Acceptance criteria:
- Cmd 01 (Return) at any time before acceptance ends the run; the module
  returns command key 'KA' and the controller ends without submitting anything.
- Validation failures never submit a job; they only re-display the screen.

## 9A. Entity Relationship Diagram (complete ERD embedded below; identical to SPM800-ERD.md)

# Studio Booking Receipt Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio Booking Receipt Listing (SPM800CL / SPM800)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, OPTIONS, OPTIONX, SPM800FM (display)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School User | via SGM580 (user profile) | User profile name | The signed-in user; authorisation gate and owner of the print request |
| Menu Control | MENUCTL | Control key | Chained at start-up; no staged field usage |
| System Option | OPTIONS | Option number (8228) | Batch job queue name for the print job (read by MENU16) |
| Year Range Option | OPTIONX | Option number (9911 / 9912) | Allowed from-year and to-year for date validation (read by DAT506) |
| Print Run Request | in-session screen data | n/a (not stored) | The user's selection: print year/month, run at date, run at time |
| Batch Print Job | job entry SPM801JQ | Job name SPM801JQ | The submitted job carrying user number and year/month |
| Job Queue | named by option 8228 | Job queue name | Target queue for the batch print job |
| Studio Receipt Listing | report produced by SPM801JQ | n/a (not staged) | The printed output; layout "Unable to determine from source code." |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--|| PRINT_RUN_REQUEST : "submits"
    PRINT_RUN_REQUEST ||--o| BATCH_PRINT_JOB : "requests"
    BATCH_PRINT_JOB }o--|| JOB_QUEUE : "queued on"
    SYSTEM_OPTION ||--o| JOB_QUEUE : "names"
    BATCH_PRINT_JOB ||--o| STUDIO_RECEIPT_LISTING : "produces"
    PRINT_RUN_REQUEST }o--|| YEAR_RANGE_OPTION : "checked against"
    MENU_CONTROL ||--o| PRINT_RUN_REQUEST : "chained at start"

    SCHOOL_USER {
        string UserProfile
        numeric InternalNumber
        numeric AccessLevel
        numeric SchoolNumber
    }
    MENU_CONTROL {
        string ControlKey
    }
    SYSTEM_OPTION {
        numeric OptionNumber
        string JobQueueName
    }
    YEAR_RANGE_OPTION {
        numeric OptionNumber
        numeric FromYear
        numeric ToYear
    }
    PRINT_RUN_REQUEST {
        numeric PrintYearMonth
        date RunAtDate
        time RunAtTime
        string CommandKey
    }
    BATCH_PRINT_JOB {
        string JobName
        numeric UserInternalNumber
        numeric PrintYearMonth
        date ScheduleDate
        time ScheduleTime
    }
    JOB_QUEUE {
        string JobQueueName
    }
    STUDIO_RECEIPT_LISTING {
        string Description
    }
```

## 3. Entity Definitions

### 3.1 School User (via SGM580)

| Field | Type | Business meaning |
|---|---|---|
| &ASUSR / user profile | Char | Signed-in user (RTVUSRPRF); passed to SGM580 with group 'SCH', minimum level 1, program 'SPM800' |
| &INNBR / Internal number | Numeric | School user internal number; returned by SGM580, passed into SPM800 and to the batch job |
| &USRLVL / User level | Numeric | User's access level returned by SGM580 |
| &STRNUM / School number | Numeric | User's school number returned by SGM580 |
| &SPELVL / Special level | Numeric | Special level returned by SGM580 |
| &CANCOD / Cancel code | Char | 'OK' = authorised; any other value ends the controller |

### 3.2 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Record chained at start-up (chain error 99 unhandled); no field value is used in the staged listing |

### 3.3 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 8228 | Numeric | Menu option number looked up by MENU16 |
| CTLQAL / Job queue name | Char (10) | Alpha value used by the controller as the SBMJOB job queue name |

### 3.4 Year Range Option (OPTIONX)

| Field | Type | Business meaning |
|---|---|---|
| Option 9911 | Numeric | From-year control record; value (CTLQNV) = minimum allowed year |
| Option 9912 | Numeric | To-year control record; value (CTLQNV) = maximum allowed year |

Used by DAT506 when validating the print year/month and the run at date.

### 3.5 Print Run Request (in-session screen data)

| Field | Type | Business meaning |
|---|---|---|
| YYMM | Numeric (6) | Print year/month in YYYYMM form (screen field, staged DDS codes it blocked; supplied by the controller at zero) |
| XXRUND | Numeric (8) | Run at date in DDMMYYYY; pre-filled with the system date |
| XRUNTM | Numeric (6) | Run at time in HHMMSS; pre-filled with zero |
| XCMDKY | Char (2) | Command key returned to the controller: 'KA' = Return, 'KG' = Accept Print |

### 3.6 Batch Print Job (SPM801JQ)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Char | SPM801JQ (fixed in the controller) |
| PARM 1 (INNBRC) | Char (5) | School user internal number |
| PARM 2 (YYMMC) | Char (6) | Print year/month |
| SCDDATE | Char (6) | Scheduled date (DDMMYY) -- only when run date and time are both non-zero |
| SCDTIME | Char (6) | Scheduled time (HHMMSS) -- only when run date and time are both non-zero |

### 3.7 Job Queue

| Field | Type | Business meaning |
|---|---|---|
| Job queue name | Char (10) | Taken from system option 8228 via MENU16; blank if the option record is missing |

### 3.8 Studio Receipt Listing (report)

| Field | Type | Business meaning |
|---|---|---|
| Description | Char | Printed studio booking receipt listing for the selected year/month; layout and content produced by SPM801JQ -- "Unable to determine from source code." (not staged) |

## 4. Relationship Descriptions

- **SCHOOL_USER -- PRINT_RUN_REQUEST:** the authorised school user is the origin
  of the run request; the authorisation result (internal number, cancel code)
  gates everything, and the internal number later travels with the batch job.
- **PRINT_RUN_REQUEST -- BATCH_PRINT_JOB:** on Cmd 07 acceptance the in-session
  selection becomes one batch job; only the user number and the year/month are
  passed as job parameters, the run date/time serve only to schedule the job.
- **SYSTEM_OPTION -- JOB_QUEUE:** option 8228 names the batch job queue the job
  is submitted to; the option is data-driven and not visible in the staged
  source.
- **BATCH_PRINT_JOB -- JOB_QUEUE:** the job SPM801JQ is placed on the queue,
  either immediately or at the scheduled date/time.
- **BATCH_PRINT_JOB -- STUDIO_RECEIPT_LISTING:** the batch program produces the
  listing; its layout is outside the staged source.
- **PRINT_RUN_REQUEST -- YEAR_RANGE_OPTION:** the print year/month (and the run
  at date) are validated against the from/to year options 9911/9912 by DAT506.
- **MENU_CONTROL -- PRINT_RUN_REQUEST:** the menu control file is chained at
  start-up before the first screen; no staged field usage is visible.

## 5. Key Design Notes

- This module stores nothing: it reads control options and converts a one-screen
  selection into a queued batch job. All "entities" other than the option and
  control files are either session data or job-queue artifacts.
- Entity names in the diagram are business terms; physical file names appear in
  the overview table and definitions only, per the Business View v2 standard.
- The report itself (studio booking receipt listing) is produced by the batch
  program SPM801JQ, which is not staged; the report entity is therefore
  descriptive only.
- The display file SPM800FM contributes the one-screen input surface (record
  SCRN1); it is a presentation object, not a stored entity.

## 6. Known Gaps and Migration Notes

- SPM801JQ is not staged; the report layout, printer routing, and any files it
  reads or writes are "Unable to determine from source code."
- The file definitions (DDS) for MENUCTL, OPTIONS and OPTIONX are not staged in
  this folder; only the records referenced by the staged code (control key,
  option 8228, options 9911/9912) are documented.
- The 'SYS' date format used with IDATE/DATCHG for the run date is defined in
  DATCHG, which is a staged stub; its exact six-digit layout is "Unable to
  determine from source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM800CL.CLP, SPM800.RPG, SPM800FM.DSPF |

## Appendix A -- Dependencies

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM800 | SPM800CL | Main program (this module) | Available (SCSRC) |
| SPM800CL | Menu S650 | Controller (this module) | Available (SCSRC) |
| SGM580 | SPM800CL | School user authority check ('SCH', level 1, PRGNM 'SPM800') | Available (SCSRC) |
| MENU16 | SPM800CL | Look up menu option 8228 (job queue name) from the OPTIONS file | Available (SCSRC) |
| SPM801JQ | SPM800CL (via SBMJOB) | Batch print program for the studio booking receipt listing | Not found |
| MSGJOBQ | SPM800CL | Job-queue status message display (parameter 'SPM801JQ') | Available (CTLSRC) |
| DATGET | SPM800 | Retrieve current system date | Not found (staged stub only) |
| DATCHG | SPM800 | Date format conversion (SYS to/from YMD) | Not found (staged stub only) |
| DATE10 | SPM800 | System date with century (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SPM800 | Date format conversion (DMY to YMD and back) | Available (CTLSRC) |
| SGM525 | SPM800 | Validate DDMMYYYY calendar date format | Available (SCSRC) |
| DAT506 | SPM800 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (SCSRC) |
| DAT505 | SPM800 | Convert DDMMYYYY to DDMMYY plus century | Available (SCSRC) |
| IDATE | SPM800 | Validate six-digit date (format 'SYS') | Available (SCSRC) |

### Files used

| File | Use in this module |
|---|---|
| MENUCTL | Read (chained at start-up by SPM800; no staged field usage) |
| SPM800FM | Display (record SCRN1, entry screen) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM800CL.CLP, SPM800.RPG, SPM800FM.DSPF (takeover build #2 completed this file) |
