# Teaching Fee Code Table Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business rules governing the **Teaching Fee Code Table
Listing** module (module S342, program STC671 / controller STC671CL). The module lets a
school user select the teaching-fee-code records to be printed (by course code, course type,
record creation date, and record status) and either run the listing immediately or schedule it
for a later date and time. The selection is written to a private work-file member that the
background batch job (TCH_FEE, program STC538JQ) later reads.

All statements are traceable to the staged source files:

- `STC671CL.CLP` -- CL controller (91 lines)
- `STC671.RPG` -- selection screen program (372 lines)
- `STC671FM.DSPF` -- display file, record format SCRN1 (99 lines)

Where the source cannot prove a behaviour, this document states "Unable to determine from
source code."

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

The Teaching Fee Code Table Listing prints the teaching fee code table (the fee codes
associated with courses) according to the user's filters:

- Course code: a single course code, a multi-selection of courses (via a separate
  selection screen), or blank for all courses.
- Course type: Group, Individual, or blank for all.
- Records created date: filter on the date the records were created; blank for all records.
- Record status: Active, Inactive, or blank for all.

The interactive program (STC671) validates the filters and stores the course selection in a
temporary work file (a private member of the WRKDPT work file). The controller (STC671CL)
submits a background job named **TCH_FEE** that calls **STC538JQ** with the filters plus the
work-file member name; the job can run immediately or at a scheduled date and time. The job
queue is taken from system option 9322 (looked up via MENU16).

## 2. How to Access This Module

- Menu name: **Teaching Fee Code Table Listing** (S No 342; menu item 9 of the teacher
  reporting group).
- The menu calls the controller program **STC671CL**.
- The controller authenticates the user through the school-user authority program (SGM580)
  with user group SCH, minimum level 1, but checks the program name **'SPM610'** rather than
  its own name (see BR-001 and Known Gaps). If the check does not return OK, the module ends.

## 3. User Stories

Full acceptance criteria are in `STC671-User-Stories.md`.

- US-001: Access the Teaching Fee Code Table Listing with authority control
- US-002: Select courses for the listing
- US-003: Set the listing filters (course type, created date, record status)
- US-004: Schedule or immediately run the listing
- US-005: Cancel the request and clean up
- US-006: Receive confirmation that the print job was submitted

## 4. Business Rules

### BR-001: School user authentication is required (program name 'SPM610' is checked)

Before anything else, the controller retrieves the current user profile and calls the
school-user authority program (SGM580) with user group SCH, minimum level 1, and the program
name **'SPM610'**. If the returned code is not OK, the module ends immediately. Note: the
program name passed is 'SPM610', not 'STC671' -- this is a known family quirk (the authority
check is evaluated as if the user were running program SPM610).

Source: STC671CL.CLP lines 10, 16, 44-47.

### BR-002: A private work-file member is allocated for the session

After authentication, the controller obtains a free work-file member name (MBRGET), adds the
member to the WRKDPT work file (ADDMBR), and overrides WRKDPT to that member (OVRDBF). The
selection screen therefore writes to a private copy of the work file. On cancel, the member
is removed (ZAPMBR). On accept, the member name is passed to the batch job so the job reads
exactly the selections made in this session.

Source: STC671CL.CLP lines 49-51 (allocate), 89 (ZAPMBR on cancel), 76-84 (member name passed
to the batch call).

### BR-003: The course code entry is optional; blank means all courses

The course code field may be left blank. The original source contains a commented-out check
that would have forced the course code and validated its existence inline; as the code stands,
a blank course code means "all courses" and the course master is scanned in full on accept
(see BR-012).

Source: STC671.RPG lines 79-90 (commented-out checks), 338-354 (blank course -> full scan of
course master in WRTDTA).

### BR-004: A single course code must exist in the course master

When a single (non-blank) course code is entered and the screen is re-validated, the code is
chained against the course master (SGMCCTL1 view of SGMCCT, keyed by course short name).
If the course does not exist, "Course code selected does not exist." is shown and the entry
is not accepted. If it exists, the course description is displayed beside the field.

Source: STC671.RPG lines 297-313 (CHKCSE subroutine); ERR message 09 line 369.

### BR-005: Multi-course selection is made on a separate screen and write-protects the field

Cmd02 opens the course multi-selection program (SST640), which stores the chosen courses
directly into the session's work-file member. When one or more courses are selected, the
course code field becomes write-protected (underlined/protected display) and shows the text
"Multi-selected". When no courses are selected, the field is released and shows "(Blank =
all)". After the call, the work-file lock is explicitly released.

Source: STC671.RPG lines 63-77 (Cmd02 handling); DSC messages lines 370-372; STC671FM.DSPF
lines 68-73 (indicator-driven underline/protect on the course code field).

### BR-006: Course type must be Group, Individual, or blank

The course type filter accepts only G (Group), I (Individual), or blank (all types). Any
other value is rejected with "Please key G=Group ,I=Individual or Blank for all !".

Source: STC671.RPG lines 92-98; ERR message 03 line 363.

### BR-007: The records-created date is optional and must be a valid date within the year range

The "Records Created Date" filter (DD/MM/YYYY) may be blank, meaning all records. If entered,
it must be a valid calendar date (checked by SGM525) and its year must be within the allowed
system year range (checked by SST510, which supplies its own error message).

Source: STC671.RPG lines 100-120; ERR message 06 (reused text) line 366.

### BR-008: Record status must be Active, Inactive, or blank

The record status filter accepts only A (Active), I (Inactive), or blank (all statuses). Any
other value is rejected. (The message actually displayed is the course-code message
"Course Code not exits, please check !" -- the dedicated status message 04 is defined but
never used; see Known Gaps.)

Source: STC671.RPG lines 130-136; ERR messages 02 and 04 lines 362, 364.

### BR-009: Run date and time are optional; both zero means run immediately

If both the schedule date and schedule time are zero, the job is submitted to run
immediately. The default schedule date shown on the screen is today's date; the default time
is blank.

Source: STC671.RPG lines 47-48 (defaults), 137-142 (skip); STC671CL.CLP line 72.

### BR-010: The schedule date must be a valid calendar date within the year range

When a schedule date is present, it is converted to a 6-digit date, checked for calendar
validity (IDATE), and checked for year range (DAT506, which supplies the error text). The
"cannot be before the current date" check exists in the code but is effectively disabled
because the system date variables it compares against are never initialised (the INIT
subroutine is defined but never called) -- see Known Gaps.

Source: STC671.RPG lines 146-181 (validity), 183-205 (before-today check, comparing against
uninitialised variables).

### BR-011: Schedule time must be a valid 24-hour time

When a schedule date is present, the time must be nonzero and must lie between 00:00:00 and
23:59:59 with minutes and seconds each <= 59. A same-day "must be in the future" check exists
in the code but, for the same reason as BR-010, is effectively disabled.

Source: STC671.RPG lines 209-244.

### BR-012: Accept writes the course selection into the work file

On Cmd05 (Accept Print):
- If a single course code was entered: the course is looked up in the course master and one
  work-file row is written, keyed by the course number, with all other key parts zero.
- If the course code is blank: every course in the course master is read in sequence and one
  work-file row is written per course (again keyed by course number, other keys zero).
- If the multi-selection screen was used (field write-protected): nothing further is written,
  because SST640 already stored the selected courses in the work-file member.
Deduplication is by chaining the work file before each write.

Source: STC671.RPG lines 318-357 (WRTDTA subroutine).

### BR-013: The batch job TCH_FEE carries all filters plus the work-file member name

After accept, the controller converts the user number, created date to character form and
submits job **TCH_FEE** on the job queue from system option 9322, calling **STC538JQ** with:
user number (5-character), course code, course type, records-created date (8-character),
record status, and the work-file member name. If a schedule date/time was entered they are
passed as SCDDATE/SCDTIME; otherwise the job runs immediately. A submission message is posted
via MSGJOBQ with job name 'TCH_FEE'.

Source: STC671CL.CLP lines 63-87.

### BR-014: Cancel removes the work-file member and submits nothing

Cmd01 (Return) sets the command key to KA; the controller then removes the work-file member
(ZAPMBR) and ends without submitting any job.

Source: STC671.RPG lines 60-61; STC671CL.CLP lines 56-58, 89-91.

### BR-015: The work file is locked while the screen is open

The WRKDPT work file is opened with automatic record locking, so the session's member is
protected from concurrent update while the selection screen is active.

Source: STC671.RPG line 10 (F-spec WRKDPT ... A).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teaching Fee Code Table Listing from menu] --> B[STC671CL checks school user authority via SGM580]
    B -->|Not OK| Z[Module ends - no work]
    B -->|OK| C[Allocate private WRKDPT member and override work file]
    C --> D[STC671 selection screen opens with today's date as default schedule]
    D --> E{User action}
    E -->|Cmd02 MultiCourseSelect| F[SST640 course multi-selection writes chosen courses to work file]
    F --> D
    E -->|Cmd01 Return| G[Delete work file member - no job submitted]
    E -->|Cmd05 Accept Print| H[Validate filters and course code]
    H -->|Invalid| I[Show error - stay on screen]
    I --> D
    H -->|Valid| J[Write course selection into work file member]
    J --> K[Submit job TCH_FEE calling STC538JQ with filters and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Course code (single) | Must exist in the course master | Course code selected does not exist. |
| V2 | Course type | G, I, or blank only | Please key G=Group ,I=Individual or Blank for all ! |
| V3 | Records created date | Valid DD/MM/YYYY calendar date (SGM525), if entered | Run at Date cannot be before Current Date. (reused text -- see Known Gaps) |
| V4 | Records created date | Year within allowed range (SST510), if entered | Message supplied by SST510 |
| V5 | Record status | A, I, or blank only | Course Code not exits, please check ! (reused text -- see Known Gaps) |
| V6 | Schedule date | Valid calendar date (IDATE), if entered | Invalid Run at Date entered. |
| V7 | Schedule date | Year within allowed range (DAT506), if entered | Text supplied by DAT506 |
| V8 | Schedule date | Before-current-date check present in code but effectively disabled | Run at Date cannot be before Current Date. (never triggered -- see Known Gaps) |
| V9 | Schedule time | Nonzero when a date is present | Run at Time can only be 0 if the Run at Date is blank. |
| V10 | Schedule time | 00:00:00-23:59:59, min and sec <= 59 | Invalid Run at Time entered. |
| V11 | Schedule time | Same-day future check present in code but effectively disabled | Invalid Run at Time entered. (never triggered -- see Known Gaps) |

Errors are shown on row 19 of the screen; the offending field is highlighted; the user
corrects and re-submits.

## 7. Data Entities

### Course Master (SGMCCT, accessed via the SGMCCTL1 keyed view)

The master list of courses. The module reads course number, course description, and course
short name (the course code entered on the screen). Read-only.

### Work Course Selection (WRKDPT, multi-member work file)

Temporary holding of the selected courses for the batch job. Key: course number plus four
zero-filled key parts (department, sub-department, class, sub-class) and a sequence number.
A private member per session is created by the controller.

### System Control (MENUCTL)

Read-only screen header (centered header text, screen name).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (user group SCH, minimum level 1, program name 'SPM610') | Available |
| MBRGET | Obtain a free work-file member name | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ADDMBR | Add the member to the WRKDPT work file | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ZAPMBR | Remove the work-file member on cancel | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| SST640 | Course code multi-selection by base; writes selections to WRKDPT | Available |
| STC538JQ | Batch print program for the Teaching Fee Code Table Listing (job TCH_FEE) | Not found |
| MENU16 | Look up system option 9322 to obtain the job queue name | Available (CTLSRC) |
| MSGJOBQ | Post the job-submission message | Available (CTLSRC) |
| SGM525 | Validate a DD/MM/YYYY date for calendar validity | Available |
| SST510 | Validate that a year is within the allowed range; supply the error text | Available |
| DAT508 | Return the current system date as DDMMYYYY | Available |
| DAT507 | Convert a date between display formats (DDMMYYYY / YYYYMMDD) | Available (CTLSRC) |
| DAT505 | Convert an 8-digit date to a 6-digit date plus century | Available (CTLSRC) |
| IDATE | Validate a 6-digit system-format date | Available |
| DAT506 | Validate a date's year range; supply error text | Available |
| DATCHG | Convert between date formats, returning date plus century | Available (CTLSRC) |
| DATGET | Return the current system date (6-digit) -- referenced only in the never-called INIT | Available (CTLSRC) |
| DATE10 | Return the current system date with century -- referenced only in the never-called INIT | Available (CTLSRC) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| MENUCTL | Screen header -- read only | Available (CTLSRC) |
| SGMCCTL1 (view over SGMCCT) | Course master lookups by course short name -- read only | Available |
| WRKDPT (multi-member work file) | Session course selection -- update, auto-locked | Available (MMSRC) |

## 9. Security and Authorization

- The controller performs the standard school-user authority check via SGM580
  (user group SCH, minimum level 1) -- but with program name **'SPM610'** rather than
  'STC671'. The authority therefore reflects the profile configured for SPM610, not for
  STC671. This is a documented family quirk; it means the access level actually enforced is
  whatever is configured under SPM610.
- The user number returned by SGM580 is passed into the screen program and on to the batch
  job, so the listing can be attributed to the requesting user.
- The work file is private per session (separate member), so one user's selection cannot
  leak into another's job.
- No data-level school restriction is applied in this module's staged sources (the course
  selection is not filtered by the user's school authority).

## 10. Error Messages

All messages are shown on row 19 of the selection screen.

| # | Message | Triggered when |
|---|---|---|
| 01 | Course Code cannot be blanks, please check ! | Defined only -- its check is commented out (see Known Gaps) |
| 02 | Course Code not exits, please check ! | Reused for an invalid record status (see Known Gaps) |
| 03 | Please key G=Group ,I=Individual or Blank for all ! | Course type other than G / I / blank |
| 04 | Record Status must be 'A','I' or Blank ! | Defined only -- never referenced (the status check shows message 02 instead) |
| 05 | Invalid Run at Date entered. | Schedule date not a valid calendar date |
| 06 | Run at Date cannot be before Current Date. | Reused for an invalid records-created date; also the (disabled) before-today schedule-date check |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Schedule time zero while a schedule date is present |
| 08 | Invalid Run at Time entered. | Schedule time out of range / min or sec over 59 / (disabled) same-day past time |
| 09 | Course code selected does not exist. | Single course code not found in the course master |

The error array is declared for 15 messages; 9 are defined. Additionally, the
records-created-date year-range failure shows a message supplied by SST510, and the schedule
date year-range failure shows a message supplied by DAT506.

## 11. Known Gaps and Business Risks

1. **Authority checked against the wrong program name.** The controller calls SGM580 with
   program name 'SPM610' (STC671CL.CLP line 16). Users are authorised as if they were running
   SPM610. If SPM610 has no (or a different) authority configuration, the effective access
   control for this module is not the one the developer intended.
2. **Course code is not mandatory.** The original code that forced a course code and
   validated it inline (STC671.RPG lines 79-90) is commented out. Blank means "all courses",
   which on accept causes the entire course master to be scanned and one work-file row per
   course to be written -- potentially a very large work-file population.
3. **Before-current-date schedule checks are dead code.** The INIT subroutine (which sets the
   current-century/current-date comparison variables) is defined (lines 266-293) but never
   called. The variables therefore remain zero and the "Run at Date cannot be before Current
   Date" check (ERR,6) and the same-day future-time check (ERR,8) can never trigger.
   Scheduling a past date is not actually prevented.
4. **Run-date value passed to the job scheduler may be misread.** The schedule date leaves
   the screen program as a 6-digit DDMMYY value (produced by DAT505). The controller converts
   it to text and passes it to the job submission as the schedule date without specifying a
   format (default CYYMMDD). The digit layouts of DDMMYY and CYYMMDD only coincide for some
   dates, so scheduled dates may be interpreted differently from what the user entered.
   Unable to determine from source code how the system in fact behaved for real dates.
5. **Misleading error text reuse.** An invalid records-created date shows "Run at Date cannot
   be before Current Date."; an invalid record status shows "Course Code not exits, please
   check !". The dedicated messages 01 and 04 are defined but unused.
6. **Display field never populated.** The course number field (row 5) is declared for output
   but is never assigned a value by the program; it always displays zero.
7. **Uninitialised implicit field.** The mainline copies an implicitly-defined field (QDATE)
   into the run-date parameter at start-up; the field is never assigned a value (its only
   assignment is inside the never-called INIT subroutine), so the initial run-date parameter
   is effectively zero.
8. **Batch program source not staged.** STC538JQ is not present in staging, so the report
   layout, data scope, and how it consumes the filters and work file are "Unable to determine
   from source code."
9. **Member-management utilities not staged.** MBRGET/ADDMBR/ZAPMBR are marked "Not found"
   per the batch instructions (the local staging mirror lists them as saved -- discrepancy
   noted here; behaviour is described from the CLP call sites only).

## 12. Considerations for Modernisation

- Pass the module's own program name to the authority check (or move to centralised
  role-based authorisation) so the intended access level is actually enforced.
- Decide the business intent for the course code filter (mandatory vs all-courses) and
  restore or remove the commented-out checks accordingly; if all-courses is intended, avoid
  materialising one work-file row per course -- pass a flag instead.
- Call (or inline) the initialisation that sets the current date/century so the
  past-date schedule validation works again, or remove the dead checks.
- Replace 6-digit date parameters and the format-unspecified schedule-date hand-off with
  native date/time types end to end.
- Fix the reused error messages (messages 02/04/06) so validation feedback matches the
  failing field.
- Populate or remove the unused course-number display field.
- Recover or re-document STC538JQ so the end-to-end listing behaviour is auditable.
