# Studio RA To SI Adjustment Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S660 | Primary Program: SPM118 | Controller: SPM118CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio RA To
SI Adjustment Listing** module (menu S660). The module lets a user request the
print of the studio receipts-in-advance (RA) to studio income (SI) adjustment
listing for one report month, for a single school, several schools, or all
authorised schools (school field left blank). The user selects the report
month, which report layout(s) to include (details by school/student/payee
number, and/or summary by school), and may optionally schedule the batch print
job for a later date and time; otherwise the print job is submitted to the
batch queue immediately. The actual listing is produced by a separate batch
program (SPM119JQ, submitted as job name SDO_RACI), whose source is not staged.

The content is derived strictly from the staged source:

- `SPM118CL.CLP` (controller, 72 lines)
- `SPM118.RPG` (main program, 387 lines; zero column 7 '-' lines, 104 column 7
  '*' comment lines)
- `SPM118FM.DSPF` (display file, 103 lines, one record format SCRN1)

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

**Studio RA To SI Adjustment Listing** is a batch-print request module of the
Music School Administration System. The module itself does not print anything
on the interactive terminal:

1. The controller prepares a unique, per-run member in the shared work file
   (program MBRGET generates the member name, ADDMBR creates it, and the file
   is overridden to that member for the run). The controller then runs the
   selection screen program SPM118.
2. SPM118 displays one screen with a school selection (blank, a single school
   number, or a multi-school selection via Cmd 02), a mandatory report month
   (YYYYMM), two report checkboxes (report 1 "Details by School,Student/
   Payee#", report 2 "Summary By School"), and optional Run at Date and Run at
   Time fields.
3. The user either returns (Cmd 01) or accepts the selections (Cmd 07) after
   all validation passes.
4. On acceptance, SPM118 writes the selected school into the per-run work file
   (or flags "all schools") and returns; the controller then obtains the batch
   job queue name from a system option (option 8228 via program MENU16) and
   submits a batch job that calls the listing program **SPM119JQ** (job name
   SDO_RACI) with the report month, the two report flags, the school-scope
   flag, and the work file member name. If a run date and time were entered,
   the job is scheduled for that date/time; otherwise it is submitted
   immediately.
5. The controller then calls program MSGJOBQ, a job-queue status message
   display.
6. On Cancel, the controller removes the per-run work file member (ZAPMBR).
   In both cases the file overrides are cleared before the controller ends.

The interactive screen shows the title "Studio RA Adj To SI Listings" (row 2)
under the green-screen heading "Event performance reporting selection screen"
(row 1), with the system date and time in the header, and the command hints
"Cmd 01 = Return", "Cmd 02 = Multi School" and "Cmd 07 = Accept Selections".

## 2. How to Access This Module

- Menu option S660 "Studio RA To SI Adjustment Listing" calls controller
  program **SPM118CL**.
- The controller performs **no program-level user authority check** (no SGM580,
  GETUSR, or SGM527 call in the staged controller). Access is enforced by the
  calling menu and by IBM i object authority. This is a deviation from the
  SGM580 pattern used by most sibling modules (see BR-001).
- The controller then creates a unique per-run member of the work file
  WRKDLC, overrides the file to that member, and calls program **SPM118** with
  the (initially blank/zero) report month, report flags, school-scope flag,
  run date/time, and a two-character return command code.
- If SPM118 returns command code 'KA' (Return), the controller removes the
  work file member and ends without submitting any job.
- Otherwise the controller looks up the batch job queue name (program
  **MENU16**, system option 8228), submits the print batch job **SPM119JQ**
  (scheduled or immediate, section BR-013), and calls program **MSGJOBQ** for
  the job-queue status display.

## 3. User Stories

Full stories with acceptance criteria are in `SPM118-User-Stories.md`.

- US-001 | Understand that no program-level authority gate exists in this
  module
- US-002 | Choose the report month and have it validated
- US-003 | Select a single school and have it checked for existence and
  my authority
- US-004 | Select several schools at once with the multi-school selector
- US-005 | Leave the school field blank to run for all authorised schools
- US-006 | Choose which report layout(s) to include
- US-007 | Schedule the print job for a later date and time
- US-008 | Have the print job submitted to the correct batch queue and see
  confirmation
- US-009 | Cancel out without submitting any print job

## 4. Business Rules

### BR-001: No Controller-Level User Authority Check (Deviation)
The staged controller contains no call to a user authority program (no SGM580,
GETUSR, or SGM527). There is therefore no program-level gate before the screen
is shown; entry access is enforced by the calling menu and by IBM i object
authority on the programs and files. This differs from the SGM580 pattern
used by most sibling listing modules.
Source: SPM118CL.CLP (no auth statement present, lines 9-36).

### BR-002: A Unique Per-Run Work File Member Is Created Before The Screen
Before the selection screen is shown, the controller asks program MBRGET for a
unique member name (a letter followed by a running number, from a roll counter
file), asks program ADDMBR to create that member in the work file WRKDLC, and
overrides WRKDLC to that member for the rest of the job. The screen program
uses the overridden work file to hand the school selection to the batch job.
If the user cancels, the controller removes the member (ZAPMBR). In every
case the controller clears all file overrides (DLTOVR) before ending.
Source: SPM118CL.CLP lines 31-33, 70-71; MBRGET.rpg, ADDMBR.clp, ZAPMBR.clp
(staged).

### BR-003: School Selection Is Single, Multi, Or All Authorised Schools
The school field accepts three modes:
- **Blank** -- the listing runs for all schools the user is authorised for;
  the field caption reads "(Blank = all authorised schools)" and the
  controller is told the scope is "all" (school-scope flag 'N').
- **Single school** -- the user types a school number; the number must exist
  in the school table (BR-004) and the user must be authorised for it
  (BR-005). On acceptance the school is written to the per-run work file and
  the scope flag is 'Y'.
- **Multi school** -- Cmd 02 opens the multi-school selection program SST632;
  if at least one school is selected, the screen shows "Multi-selected" on the
  school line, the school field becomes write-protected, and the selected
  schools are held in the per-run work file by SST632 (staged SST632 clears
  and populates the same work file). The scope flag passed to the controller
  is 'Y'.
Source: SPM118.RPG lines 58-71 (Cmd 02 handling), 256-289 (WRTDTA write
subroutine); SST632.rpg (staged, work file clear/write logic).

### BR-004: An Entered School Must Exist In The School Table
When a single school number is typed (and the screen is not in multi-school
mode), the number is looked up in the school table (TBLSTR, the store/school
master table). If no matching school is found, the message "School selected
does not exist." is shown and the screen re-displays. When a school is found,
its name is shown beside the number.
Source: SPM118.RPG lines 293-309 (CHKSTR subroutine, TBLSTR chain, error 01).

### BR-005: The User Must Be Authorised For An Entered School
For a single typed school that exists in the school table, the user's
authority for that school is checked by program SGM527 (user number plus
school number). If SGM527 does not return 'Y' (authorised), the message "You
are not authorised to access this school." is shown and the screen
re-displays. Per the staged SGM527 source, a user with no record in the
school-user authority file (SCHUAL) is authorised by default; a user with an
SCHUAL record must additionally pass the sales-team/staff chain test against
the school table extension (TBLSTX).
Source: SPM118.RPG lines 313-326 (SGM527 call, error 02); SGM527.rpg (staged,
SCHUAL/TBLSTX logic).

### BR-006: The Report Month Is Mandatory, In YYYYMM Form, And In The Allowed
### Year Range
The report month is a six-digit value in YYYYMM form:
- if it is zero/blank, "Report month must not be blank !" is shown;
- the value is converted to the first day of that month and checked as a
  calendar date by program SGM525; an impossible month (for example 13) is
  rejected with "Report month must be in YYYYMM format.";
- the year must fall inside the allowed year range maintained in system
  options (from-year 9911, to-year 9912, read by program DAT506); out of range
  shows the DAT506 message "Year MUST be within <from> and <to>."
Source: SPM118.RPG lines 79-116 (zero check, first-of-month build, DAT507,
SGM525, DAT506).

### BR-007: The Report Month Must Not Be Later Than The Current Month
The report month is compared with the current system year/month (derived at
start-up from the system date). A report month later than the current month is
rejected with "Report month must be <= system month."
Source: SPM118.RPG lines 117-122 (comparison with system YYYYMM); INIT
subroutine lines 333-368 (system month derivation via DATE10, DAT507).

### BR-008: At Least One Report Must Be Selected With 'X'
Two report layouts are offered: report 1 "Details by School,Student/Payee#"
and report 2 "Summary By School". The user marks the layout(s) required with
the letter 'X'. If neither report is marked, "At least one report must be
selected." is shown. (The message table also defines "Please use 'X' only" as
message 04, but the staged program never displays message 04 -- see Known
Gaps.)
Source: SPM118.RPG lines 123-129 (X check, error 03); SPM118.RPG E-table
lines 376-387 (message 04 defined).

### BR-009: Immediate Run Requires Both Run At Date And Run At Time Blank
If both the Run at Date and the Run at Time are zero (blank), all run
date/time validation is skipped and, on acceptance, the controller submits the
print job immediately (no scheduling). This is the only combination that
produces an immediate submission.
Source: SPM118.RPG lines 134-139 (skip branch); SPM118CL.CLP lines 53, 63-66.

### BR-010: The Run At Date Is Mandatory When A Run At Time Is Present
If the Run at Date is zero/blank while a run time has been entered, the screen
shows "Invalid Run at Date entered."
Source: SPM118.RPG lines 143-146 (date blank error, error 05).

### BR-011: The Run At Date Must Be A Valid Calendar Date In The Allowed Year
### Range And Not In The Past
When the Run at Date is present:
- it is converted (DAT505) from DDMMYYYY to a six-digit date plus century;
- it must be a valid calendar date (program IDATE, format 'SYS'); if invalid,
  "Invalid Run at Date entered." is shown;
- it must be inside the allowed year range (program DAT506); if out of range,
  the DAT506 message "Year MUST be within <from> and <to>." is shown;
- it must not be before the current system date: the run date is converted to
  YMD form with century (DATCHG) and compared against the current century and
  current YMD date; a run date in an earlier century, or in the same century
  but on an earlier day, is rejected with "Run at Date cannot be before
  Current Date."
Source: SPM118.RPG lines 149-199 (DAT505, IDATE, DAT506, DATCHG, century/date
comparisons).

### BR-012: The Run At Time Must Be In Range, Not Zero, And In The Future
When the Run at Date is present, the Run at Time (six digits,
HH:MM:SS) is validated as follows:
- it must not be zero, otherwise "Run at Time can only be 0 if the Run at
  Date is blank." is shown;
- it must not be negative and must not exceed 23:59:59, otherwise "Invalid
  Run at Time entered.";
- the staged code then derives minutes as (time DIV 100) and seconds as the
  full time value, rejecting each when greater than 59 ("Invalid Run at Time
  entered."). As written, these two checks reject any time whose hour or
  minute part is non-zero (for example 09:00:00 gives minute test value 900
  and second test value 90000, both greater than 59). The only times that pass
  the staged logic are of the form 00:00:SS with SS 00-59 (and 00:00:00 is
  caught earlier by the zero check). See Known Gaps -- this looks like a
  defect in the staged listing; the exact production behaviour is "Unable to
  determine from source code.";
- if the run date equals the current system date, the run time must be later
  than the current system time; otherwise "Invalid Run at Time entered." is
  shown.
Source: SPM118.RPG lines 203-238 (zero check, range check, DIV 100 / Z-ADD
tests, past-time comparison against system time).

### BR-013: On Acceptance The Selection Is Stored And The Job Is Submitted To
### The Batch Queue, Scheduled Or Immediate
When the user presses Cmd 07 (Accept Selections) and all validation has
passed:
1. the program writes the selection to the per-run work file: for a single
   school, a work record holding the school number is added if not already
   present, and the school-scope flag is 'Y'; for a blank school, the
   scope flag is 'N' (all authorised schools) and nothing is written; in
   multi-school mode the selected schools are already in the work file
   (written by SST632) and the scope flag is 'Y' (BR-003);
2. the program returns command code 'OK' to the controller, which:
   - looks up the batch job queue name: system option 8228 is fetched via
     program MENU16 (which chains the OPTIONS file on the option number) and
     the alpha value is used as the job queue name;
   - submits the batch job: SBMJOB CMD(CALL PGM(SPM119JQ) PARM(<report month
     as characters> <report 1 flag> <report 2 flag> <school-scope flag>
     <work file member name>)) JOB(SDO_RACI) JOBQ(<job queue from option
     8228>);
   - when the run date (and time) are non-zero, the job is additionally
     scheduled with SCDDATE (run date) and SCDTIME (run time); otherwise it
     is submitted immediately;
3. the controller then calls program MSGJOBQ for the job-queue status display.
Note the parameter difference: on the scheduled path the parameter passed to
MSGJOBQ is the program name 'SPM119JQ '; on the immediate path it is the job
name 'SDO_RACI  '. The listing program SPM119JQ itself is not staged; the
layout of the listing it produces is "Unable to determine from source code."
Source: SPM118.RPG lines 244-251 (accept branch); SPM118CL.CLP lines 46-68
(option 8228 lookup, SBMJOB, MSGJOBQ).

### BR-014: Returning From The Screen Submits Nothing And Cleans Up
Cmd 01 (Return) at any point before acceptance sets the returned command code
to 'KA' and ends the program; the controller then removes the per-run work
file member (ZAPMBR) and ends without submitting any job. The screen
re-displays (looping back to the start) on every validation failure, so the
user can correct the input and retry.
Source: SPM118.RPG lines 50-52 (Return branch); SPM118CL.CLP lines 38-40, 70.

### BR-015: The Menu Control File Is Chained At Start-Up And Drives The
### Screen Heading Fields
On start-up the program opens, chains, and closes the menu control file
(MENUCTL); the chain error condition (99) is not tested, so a failed chain
does not stop the program. The display file carries two output fields with
the same names as MENUCTL fields (system name centered, at row 1; screen
name, at row 22), which are populated by the normal display processing from
the chained record. The exact record found by the chain (no explicit key
operand is coded) and the resulting displayed text are "Unable to determine
from source code."
Source: SPM118.RPG lines 35-37; SPM118FM.DSPF lines 22, 34 (CTLCTR, CTLSCR
fields); MENUCTL.pf (staged).

### BR-016: Validation Errors Are Shown On The Fixed Error Line And The Screen
### Redraws
Every validation failure copies the corresponding message from the program's
message table (messages 01-11, section 10) into the screen error line (row
21), sets a field-condition indicator (school, report month, report selection,
run date, or run time), and re-displays the screen. Indicators 25-32 are
cleared at the start of every screen pass, before the error line is blanked;
the school-error indicator (21) is not cleared by the staged code, so its
highlight persists until a later multi-school selection changes the field
state (see Technical Observations in the Functional Specification).
Source: SPM118.RPG lines 46-48 (clear + blank), and each validation branch
(SETON 21/23/27/31/32); SPM118FM.DSPF (CF01-CF28 conditions, ERROR field).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S660 Studio RA To SI Adjustment Listing] --> B[Controller SPM118CL]
    B --> C[Create unique WRKDLC work member, override file]
    C --> D[Run selection screen SPM118]
    D --> E{Cmd 01 Return}
    E -- yes --> F[Return command KA, remove work member, end]
    E -- no --> G{School blank, single, or multi-selected}
    G -- single --> H{School exists in school table}
    H -- no --> D
    H -- yes --> I{User authorised for school}
    I -- no --> D
    I -- yes --> J{Report month present, valid YYYYMM, in year range}
    G -- blank or multi --> J
    J -- no --> D
    J -- yes --> K{Report month not later than current month}
    K -- no --> D
    K -- yes --> L{At least one report marked X}
    L -- no --> D
    L -- yes --> M{Run date and run time both blank}
    M -- yes --> N[Skip run date and time validation]
    M -- no --> O{Run date present, valid, in year range, not before today}
    O -- no --> D
    O -- yes --> P{Run time present, in range, not in the past}
    P -- no --> D
    P -- yes --> Q{Cmd 07 Accept Selections}
    N --> Q
    Q -- no --> D
    Q -- yes --> R[Write school selection to work file, return command OK]
    R --> S[Controller: fetch job queue name from option 8228 via MENU16]
    S --> T{Run date and time non-zero}
    T -- yes --> U[Submit SPM119JQ job SDO_RACI scheduled with SCDDATE and SCDTIME]
    T -- no --> V[Submit SPM119JQ job SDO_RACI immediately]
    U --> W[Call MSGJOBQ job status display, clear overrides, end]
    V --> W
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Single school entered must exist in the school table | 01 "School selected does not exist." |
| V02 | User must be authorised for a single school entered (SGM527) | 02 "You are not authorised to access this school." |
| V03 | At least one report must be selected with 'X' | 03 "At least one report must be selected." |
| V04 | Run at Date: present when a run time is entered; must be a valid calendar date | 05 "Invalid Run at Date entered." |
| V05 | Run at Date must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V06 | Run at Date must not be before the current system date | 06 "Run at Date cannot be before Current Date." |
| V07 | Run at Time: must be present when the run date is entered | 07 "Run at Time can only be 0 if the Run at Date is blank." |
| V08 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged DIV/Z-ADD checks, see BR-012) | 08 "Invalid Run at Time entered." |
| V09 | If the run date is today, the run time must be after the current system time | 08 "Invalid Run at Time entered." |
| V10 | Report month must not be zero/blank | 09 "Report month must not be blank !" |
| V11 | Report month must form a valid calendar first-of-month date | 10 "Report month must be in YYYYMM format." |
| V12 | Report month year must be inside the allowed year range | DAT506 message |
| V13 | Report month must not be later than the current system month | 11 "Report month must be <= system month." |

## 7. Data Entities

Business names; physical file names in parentheses:

- School (TBLSTR) -- the store/school master table; a typed school number is
  checked for existence here and the school name is displayed from it
- School User Authority (SCHUAL, via SGM527) -- user-to-school authority
  pairs; no record means authorised by default
- User Menu Preference (MENUPRF) -- per-user preference record (default menu,
  job description, output queue, user's job queue override, company, user
  number); the user number is used as part of the school table key
- Menu Control (MENUCTL) -- system/screen heading text; chained at start-up
  (BR-015)
- Work Selection (WRKDLC) -- shared multi-member work file; a unique member
  per run carries the selected school number (single school mode) or the
  multi-selected school list (SST632 mode); record text in the staged file
  definition is "Delivery Charge Work File"
- System Options (OPTIONS) -- option 8228: batch job queue name for the print
  job (read by MENU16)
- System Option Year Range (OPTIONX) -- option 9911 (from year) and 9912 (to
  year) for date range validation (read by DAT506)
- Print Run Request (in-session screen data) -- report month, report flags,
  school selection, run at date, run at time
- Batch Print Job (SPM119JQ, job name SDO_RACI, on the job queue) -- the
  submitted job carrying report month, report flags, school-scope flag, and
  work file member name
- Studio RA To SI Adjustment Listing (report produced by SPM119JQ) -- layout
  "Unable to determine from source code."

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SPM118CL | Generate unique work file member name (roll counter) | Available (staged, real content) |
| ADDMBR | SPM118CL | Create the unique member in WRKDLC (retry logic) | Available (staged, real content) |
| SPM118 | SPM118CL | Main selection screen program (this module) | Available (staged) |
| MENU16 | SPM118CL | Look up system option 8228 (job queue name) in the OPTIONS file | Available (staged, real content) |
| SPM119JQ | SPM118CL (via SBMJOB) | Batch listing program for the studio RA to SI adjustment listing | Not found |
| MSGJOBQ | SPM118CL | Job-queue status message display (parameter 'SPM119JQ ' or 'SDO_RACI  ') | Available (CTLSRC family, staged) |
| ZAPMBR | SPM118CL | Remove the per-run WRKDLC member on cancel | Available (staged, real content) |
| SST632 | SPM118 | Multi-school selection screen; maintains the selected school list in the WRKDLC work file | Available (staged, real content) |
| SGM527 | SPM118 | Check the user's authority for a single school entered (SCHUAL/TBLSTX) | Available (staged, real content) |
| SGM525 | SPM118 | Validate DDMMYYYY calendar date format (report month check) | Available (staged, real content) |
| DAT507 | SPM118 | Date format conversion (YMD to DMY and back) | Available (CTLSRC) |
| DAT506 | SPM118 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM118 | Convert DDMMYYYY to DDMMYY plus century (run date) | Available (staged, real content) |
| IDATE | SPM118 | Validate six-digit date (format 'SYS') | Available (staged, real content) |
| DATCHG | SPM118 | Date format conversion (SYS to/from YMD) | Not found (staged stub only) |
| DATGET | SPM118 | Retrieve current system date (CYYMMDD) | Not found (staged stub only) |
| DATE10 | SPM118 | System date with century (DDMMYYYY) for the screen header | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM118FM | Display (record SCRN1, entry screen) |
| MENUCTL | Read (chained at start-up; drives screen heading fields, BR-015) |
| TBLSTR | Read (school existence check and school name display) |
| MENUPRF | Read (user preference record; user number used in the school table key) |
| WRKDLC | Update (unique per-run member: selected school(s) handed to the batch job) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912) |
| SCHUAL | Read (by SGM527 -- school authority check) |
| MBRROLL | Read/Update (by MBRGET -- member name roll counter) |

## 9. Security and Authorization

- Entry authorisation: **none at controller level.** The staged SPM118CL
  contains no SGM580, GETUSR, or SGM527 call. Access is enforced by the
  calling menu and by IBM i object authority on the programs and files. This
  is a deviation from the SGM580 pattern used by sibling modules (BR-001) and
  is flagged as a business risk in section 11.
- School-scope authorisation: when a single school number is typed, SGM527
  checks the user's authority for that school (SCHUAL authority file plus the
  sales-team/staff chain test); a not-authorised school is rejected with
  "You are not authorised to access this school." A user with no SCHUAL
  record is treated as authorised by default (per staged SGM527).
- The user's internal user number (from the user menu preference record
  MENUPRF) is used as the first part of the school table lookup key.
- There is no further audit or password handling visible in the staged source
  of this module.

## 10. Error Messages

Messages as defined in the program's message table (number, text, typical
trigger):

| # | Text |
|---|---|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Report month must not be blank ! |
| 10 | Report month must be in YYYYMM format. |
| 11 | Report month must be <= system month. |

Plus, from the date range utility DAT506 (staged): "Year MUST be within
<from> and <to>." (from/to filled from system options 9911/9912).

Message 04 is defined in the message table but is never displayed by the
staged program logic (see Known Gaps).

## 11. Known Gaps and Business Risks

- **No controller-level authority check.** Unlike sibling modules that gate on
  SGM580, this module relies entirely on the calling menu and IBM i object
  authority (BR-001). If the menu entry is ever exposed more broadly, no
  program-level check will stop unauthorised use.
- **SPM119JQ (batch listing program) is not staged.** The layout, content, and
  printer routing of the studio RA to SI adjustment listing (both report
  1 details and report 2 summary) are "Unable to determine from source code."
- **DATGET and DATCHG are staged only as 3-line stubs.** DATGET presumably
  returns the system date in CYYMMDD form and DATCHG converts between date
  formats; their exact internal behaviour is "Unable to determine from source
  code."
- **Run time validation logic appears defective in the staged listing**
  (BR-012): the minutes test computes (time DIV 100), i.e. the HHMM part, and
  rejects it when greater than 59; the seconds test assigns the full HHMMSS
  value and rejects it when greater than 59. As written, any time with a
  non-zero hour or minute (for example 09:00:00) fails with "Invalid Run at
  Time entered." The expected logic (MOD 100 extractions) is not present in
  the staged code; the exact production behaviour is "Unable to determine
  from source code."
- **Message 04 ("Please use 'X' only") is defined but never displayed** by the
  staged program; only message 03 is used for the no-report-selected case.
- **System option 8228 (job queue name) is data-driven.** If the option record
  is missing, MENU16 leaves the alpha value blank and SBMJOB receives a blank
  job queue name (the default job queue would then be used). The option
  content is not visible in the staged source.
- **Job queue failure is silent.** Neither the MENU16 lookup nor the SBMJOB
  submission has an error check in the controller; if the job cannot be
  queued, the user only sees what MSGJOBQ subsequently reports. The staged
  MSGJOBQ controller passes a job name parameter to a display file (MSGJOBFM)
  that is not staged; the exact status display content is "Unable to
  determine from source code." Also, the staged MSGJOBQ does not declare the
  length of its name parameter, and the controller passes the program name on
  the scheduled path but the job name on the immediate path.
- **Work file WRKDLC is shared.** The record definition text is "Delivery
  Charge Work File" and the file carries additional charge fields not used by
  this module; it is protected against collisions by the unique per-run member
  plus file override, and the member is removed only on the cancel path (the
  member of a completed or scheduled run remains in the file for later
  removal by the batch job or by maintenance -- not verifiable from staged
  source).
- **MENUCTL chain has no explicit key and its error is unhandled** (BR-015);
  the heading text actually displayed is "Unable to determine from source
  code."
- **School table key mismatch.** The staged TBLSTR file definition has a
  single key (school number), while the program looks schools up with a two
  part key (user number plus school number, the same key pattern SGM527
  uses). The production file key or a keyed view is not visible in the staged
  source; the exact match behaviour is "Unable to determine from source code."
- **Stale heading text.** The green-screen heading on the entry screen reads
  "Event performance reporting selection screen" while the program title is
  "Studio RA Adj To SI Listings"; the batch job is named SDO_RACI. This
  suggests the module was copied from another listing module and re-titled;
  the heading text and job name are as staged and are not corrected by the
  program.

## 12. Modification History (Commented-Out Code)

This RPG contains **zero** column 7 '-' lines, so there is no commented-out
(retired) code marked with a column 7 dash; nothing is documented as removed
on that basis. The 104 column 7 '*' lines are descriptive comments (program
header, section banners, inline notes such as "Validate entered data",
"Validate report month", "Validate report month <= system month", "Validate
report(s) selected", "to skip validation if run at date & time are zero",
"to validate run at date", "to validate run at date year", "to validate run
at date <= current date", "To validate run at time").

Change markers appear in columns 1-5 of ACTIVE code lines (column 7 is a
space on those lines, so the code is in force, not commented out):
- markers "tlh--" on the "all schools" branch of the work-file write and its
  closing line (WRTDTA);
- markers "12012" on the school zero-check, the school table chain block, and
  the SGM527 block in CHKSTR;
- "|" markers on the SGM527 call block and surrounding lines in CHKSTR, and
  on the blank-school name lines.

One block in the work-file write subroutine IS commented out (column 7 '*'
on its lines, markers "12012"/"tlh--" in columns 1-5): a former loop that
read the school table and wrote every school to the work file. In the staged
source it is inactive; the current behaviour for a blank school is simply to
pass the "all authorised schools" scope flag to the controller.

A second commented-out span sits in CHKSTR (column 7 '*' lines, markers
"12012" and "|"): a former school-authority lookup variant (an alternative
ELSE branch and a chain against a school-authority keyed view) that was
replaced by the direct SGM527 call, which is the active logic documented in
BR-005.

CLP comments are the /* */ banner blocks (header) and the notes "RETRIEVE
OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ" and "GOTO INTERACT"; no
retired CL statements are present.

Header note (RPG lines 1-7): program name SPM118, written 11 Mar 2013,
programmer Janice Tay. Display file history (SPM118FM header comments):
earlier build 07/10/1991 (TRACY), 14:23:14 build (QPGMR), rebuild
20/03/2013 (TAYLH).

## 13. Considerations for Modernisation

- Add the standard school-user authority check (SGM580 or equivalent) to the
  controller, aligning this module with its siblings, so access does not
  depend on the calling menu alone.
- Fix or confirm the run time validation (BR-012): extract minutes and
  seconds with MOD 100 so that normal clock times (for example 09:00:00) are
  accepted.
- Correct the green-screen heading ("Event performance reporting selection
  screen") and the batch job name (SDO_RACI) to match the studio RA to SI
  module, or document them intentionally.
- Add error handling around the MENU16 lookup and the SBMJOB submission, and
  show the user a clear failure message when the job cannot be queued.
- Remove the dead message 04 or use it when a report field contains a value
  other than 'X' or blank.
- Remove or document the purpose of the start-up MENUCTL chain (explicit key,
  handled error) or drop it.
- Centralise the date format conversions (DATGET/DATCHG/DAT505/DAT507/IDATE)
  into one dated utility so that the 'SYS' format is defined in a single
  place.
- Stage SPM119JQ (and its printer file) so the report layout can be
  documented; bringing the batch listing under the same documentation standard
  would complete the module specification.
- Consider replacing the shared multi-member work file hand-off with a
  job-specific parameter list or temporary file to reduce coupling between
  the screen program and the batch job.
