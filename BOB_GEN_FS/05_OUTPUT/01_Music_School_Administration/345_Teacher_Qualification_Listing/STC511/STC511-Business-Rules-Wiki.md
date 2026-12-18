# Teacher Qualification Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business rules governing the **Teacher
Qualification Listing** module (module S345, program STC511 / controller STC511CL, written
28 Oct 2002 by Janice Tay; amendments 281103 "Initial WRUNDT before submit job", 260705
"chg course base to course code, add exam board in sel condition", 240407 "Add one option
- or input teacher#"). The module lets a school user select the schools, courses, teacher
type, teacher status, exam board, and/or a specific teacher number, and print the teacher
qualification listing -- either immediately or scheduled. The school and course selections
are written to private members of two work files (WRKDLC and WRKDPT) that the background
batch job (program STC510JQ, job QUAL_LST) later reads.

All statements are traceable to the staged source files:

- `STC511CL.CLP` -- CL controller (78 lines)
- `STC511.RPG` -- selection screen program (499 lines)
- `STC511FM.DSPF` -- display file, record format SCRN1 (129 lines)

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

The Teacher Qualification Listing prints the qualification records of teachers according
to the user's filters:

- School: single school code, multi-selection of schools (via SST632), or blank for all
  schools.
- Course: single course code, multi-selection of courses (via SST640), or blank for all
  courses.
- Teacher type: a type code validated against the STCTTY table; '?' shows the default
  type; type '0' has a special meaning (all non-YMS teachers are printed, per the screen
  note) and must not be combined with school/course filters.
- Teacher status: a status code validated against the SZSTSF table; '?' shows the default
  status.
- Teacher number: an alternative, mutually exclusive scope -- entering a teacher number
  invalidates every other filter.
- Exam board: an 8-character code validated against the exam-board master (SGMEXB); blank
  = all boards.

The interactive program (STC511) validates the input and on accept writes the school
selection to WRKDLC and the course selection to WRKDPT (private members of both files,
one shared member name). The controller (STC511CL) submits background job **QUAL_LST**
calling **STC510JQ** with teacher type, status, the school flag, the teacher number, the
exam board, and the member name; the job can run immediately or at a scheduled date and
time. The job queue is taken from system option **8228** (not 9322 as in the sibling
modules -- see BR-013).

## 2. How to Access This Module

- Menu name: **Teacher Qualification Listing** (S No 345; menu item 12 of the teacher
  reporting group).
- The menu calls the controller program **STC511CL**.
- The controller performs **no school-user authority check** (no SGM580/GETUSR call) and
  the screen program performs **no per-school authority check** either (no SGM527/SCHUAL
  usage; the user-ID field is declared but never used). See Known Gaps.

## 3. User Stories

Full acceptance criteria are in `STC511-User-Stories.md`.

- US-001: Access the Teacher Qualification Listing
- US-002: Select schools for the listing
- US-003: Select courses for the listing
- US-004: Filter by teacher type and status
- US-005: Optionally filter by exam board
- US-006: Alternatively select a single teacher number (exclusive scope)
- US-007: Schedule or immediately run the listing
- US-008: Cancel the request and clean up
- US-009: Receive confirmation that the print job was submitted

## 4. Business Rules

### BR-001: No authority check of any kind

Neither the controller nor the screen program checks user authority: there is no SGM580
call, no SGM527 school-authority call, no SCHUAL file, and no MENUPRF lookup. The user-ID
field (SDS bytes 254-263) is declared in the RPG but never referenced. Access is controlled
only by the menu hierarchy.

Source: STC511CL.CLP (no authority call); STC511.RPG lines 26-27 (USERID declared, unused),
F-specs (no MENUPRF/SCHUAL).

### BR-002: Private members are allocated for both work files

The controller obtains a free member name (MBRGET), adds it as a member of BOTH WRKDPT and
WRKDLC (ADDMBR x2), and overrides both files to that member (OVRDBF x2). On cancel, both
members are removed (ZAPMBR x2). On accept, the member name is passed to the batch job.

Source: STC511CL.CLP lines 36-40, 45-48.

### BR-003: School selection -- single, multi, or all

- Single school: the code must exist in the school table (TBLSTR); otherwise "School
  selected does not exist." is shown. When valid, the school name is displayed.
- Multi-select: Cmd02 opens SST632; on selection the school field shows "Multi-selected"
  and is write-protected.
- Blank school: on accept, every school in TBLSTR is written to the work file (full scan,
  deduplicated by key). No eligibility or close-date filtering is applied here (contrast
  module S344).

Source: STC511.RPG CHKSTR (lines 406-420), WRTDTA (lines 338-363).

### BR-004: Course selection -- single or all

- Single course: the code must exist in the course master (SGMCCTL1); otherwise "Course
  code selected does not exist." is shown. When valid, the course description is
  displayed.
- Multi-select: Cmd04 opens SST640; on selection the course field shows "Multi-selected"
  and is write-protected; the WRKDPT lock is released after the call.
- Blank course: on accept, every course in the course master is written to the work file
  (full scan).

Source: STC511.RPG CHKBSE (lines 424-437), WRTDTA (lines 367-401).

### BR-005: Teacher type must be a valid STCTTY table value; '?' shows the default

The teacher type is a 1-character code validated against table STCTTY via TBLF04 (which
returns the description and a validity flag). An invalid code shows "Teacher type is not
valid." Pressing '?' retrieves the default value for the table via TBLF03 (or, if none,
re-displays the previously entered type). When valid, the type description is displayed.
Blank means no type filter.

Source: STC511.RPG lines 93-127; ERR message 07; TBLF03/TBLF04 (Available, MMSRC).

### BR-006: Teacher type '0' must not be combined with school/course filters

When the teacher type is '0' and any of (school code entered, course code entered,
multi-school mode, multi-course mode) is active, the entry is rejected with "If type is
'0', school base & course code must be blank." Per the screen note, if the teacher type is
a non-YMS teacher, all non-YMS teachers will be printed out (the business meaning of '0'
and the non-YMS rule is enforced inside the batch job, whose source is not staged).

Source: STC511.RPG lines 128-137; ERR message 08; STC511FM.DSPF lines 110-114 (note text).

### BR-007: Teacher status must be a valid SZSTSF table value

The teacher status is a 1-character code validated against table SZSTSF via TBLF04; an
invalid code shows "Teacher status is not valid."; '?' retrieves the default via TBLF03.
When valid, the status description is displayed. Blank means no status filter.

Source: STC511.RPG lines 139-173; ERR message 09.

### BR-008: The teacher number is an exclusive, alternative scope

If a teacher number (5 digits) is entered, every other filter must be empty/zero: any of
(multi-course flag, multi-school flag, teacher type, teacher status, school code, course
code) being set shows "Teacher # must be zeros if other is not blank." and the school /
course / type / status checks are skipped. This option was added by the 240407 amendment.

Source: STC511.RPG lines 175-193; ERR message 11.

### BR-009: The exam board must exist in the exam-board master

The exam board (8 characters) is chained against the exam-board master (SGMEXB); if found,
the board description (SXMDSC) is displayed; if not found, "Exam Board is not valid." is
shown. Blank means all boards ("(Blank = all)" is displayed). The exam-board filter was
added by the 260705 amendment.

Source: STC511.RPG lines 195-207; ERR message 10.

### BR-010: Run date and time are optional; both zero means run immediately

If both the run-at date and run-at time are zero, the job is submitted immediately. The
system date is displayed in the screen header.

Source: STC511.RPG lines 209-219; STC511CL.CLP lines 62-75.

### BR-011: The run-at date must be valid and not before the current date

When a run-at date is present: zero date with a non-zero time -> "Invalid Run at Date
entered."; DAT505 converts the date and IDATE checks calendar validity (same message);
DAT506 checks the year range (supplies its own message); and the "cannot be before the
current date" checks (earlier century, or same century with an earlier date) are LIVE --
the INIT subroutine is called at start-up, populating the system century/date comparison
variables. Message: "Run at Date cannot be before Current Date."

Source: STC511.RPG lines 221-279; INIT lines 441-481 called at line 48; ERR messages 03,
04.

### BR-012: The run-at time must be a valid 24-hour time

Zero time with a date -> "Run at Time can only be 0 if the Run at Date is blank."; time
outside 00:00:00-23:59:59, minutes or seconds over 59, or (same day as today) a time
earlier than the current system time -> "Invalid Run at Time entered." (the same-day
future check is live, as in BR-011).

Source: STC511.RPG lines 281-318; ERR messages 05, 06.

### BR-013: The batch job carries the filters and the member name; job queue from option 8228

After accept (Cmd07), the controller converts the teacher number to 5 characters and
submits job **QUAL_LST** calling **STC510JQ** (batch program number differs from the module
number -- family quirk) with (teacher type, teacher status, school-selection flag, teacher
number, exam board, member name). If a schedule was entered it is passed as
SCDDATE/SCDTIME. The job queue is from system option **8228** via MENU16 (the sibling
reporting modules use 9322). MSGJOBQ posts a submission message with the padded job name
'QUAL_LST  '.

Source: STC511CL.CLP lines 55-75.

### BR-014: The selection flags distinguish "all" from "selected"

The school flag leaves the program as 'Y' when a single school was selected, or **'A'**
when the school field was blank (all schools -- a full TBLSTR scan was written); the
course flag is 'Y' for single or all courses. These flags travel to the batch job so it
knows how to interpret the work-file contents.

Source: STC511.RPG WRTDTA lines 341, 350, 371, 387.

### BR-015: Cancel removes both work-file members and submits nothing

Cmd01 (Return) sets the cancel code 'CANCEL  '; the controller removes both members
(ZAPMBR x2) and ends without submitting any job.

Source: STC511.RPG lines 56-59; STC511CL.CLP lines 45-49.

### BR-016: Both work files are locked while the screen is open

WRKDPT and WRKDLC are both opened with automatic record locking.

Source: STC511.RPG F-specs lines 18-19 (both ... A).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Qualification Listing from menu] --> B[STC511CL allocates private members of WRKDPT and WRKDLC]
    B --> C[STC511 selection screen opens]
    C --> D{User action}
    D -->|Cmd02 Multi School| E[SST632 writes chosen schools to WRKDLC member]
    E --> C
    D -->|Cmd04 Multi Course| F[SST640 writes chosen courses to WRKDPT member]
    F --> C
    D -->|Cmd01 Return| G[Delete both work file members - no job submitted]
    D -->|Cmd07 Accept Selections| H[Validate type, status, teacher number, exam board, school, course and schedule]
    H -->|Invalid| I[Show error - stay on screen]
    I --> C
    H -->|Valid| J[Write school and course selections into work file members]
    J --> K[Submit job QUAL_LST calling STC510JQ with filters and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Teacher type | Valid STCTTY table value (TBLF04), if entered | Teacher type is not valid. |
| V2 | Teacher type | '0' not combinable with school/course filters or multi-select modes | If type is '0', school base & course code must be blank. |
| V3 | Teacher status | Valid SZSTSF table value (TBLF04), if entered | Teacher status is not valid. |
| V4 | Teacher number | Exclusive: all other filters must be empty/zero when a teacher number is entered | Teacher # must be zeros if other is not blank. |
| V5 | Exam board | Must exist in the exam-board master (SGMEXB), if entered | Exam Board is not valid. |
| V6 | School (single) | Must exist in the school table | School selected does not exist. |
| V7 | Course (single) | Must exist in the course master | Course code selected does not exist. |
| V8 | Run-at date | Nonzero when time present; valid calendar date; year in range | Invalid Run at Date entered. / DAT506 text |
| V9 | Run-at date | Not before current date (live check) | Run at Date cannot be before Current Date. |
| V10 | Run-at time | Nonzero with a date; 00:00:00-23:59:59; min/sec <= 59 | Run at Time can only be 0... / Invalid Run at Time entered. |
| V11 | Run-at time | Not earlier than current time on the same day (live check) | Invalid Run at Time entered. |

Errors are shown on row 21 of the screen (blinking, highlighted); the offending field is
highlighted; the user corrects and re-submits.

## 7. Data Entities

### School Table (TBLSTR)

The list of schools. Provides the school name for display and enumerates all schools for
the all-schools case (no eligibility filtering in this module). Read-only.

### Course Master (SGMCCT, via SGMCCTL1)

The master list of courses; keyed view SGMCCTL1 by course short name. Course existence
check, description display, and the all-courses scan. Read-only.

### Exam Board Master (SGMEXB)

The exam boards available for qualifications. Keyed by the 8-character board code; supplies
the board description (SXMDSC) for display. Read-only. (Physical definition not staged --
field semantics from usage.)

### Table STCTTY and Table SZSTSF

Code tables for teacher type and teacher status; accessed through the shared table
utilities TBLF03 (default value for '?') and TBLF04 (value description + validity).

### Work Delivery Selection (WRKDLC, multi-member work file)

Session-private holding of the selected school codes (key WSTORE). The school flag is 'Y'
for a selected school or 'A' for the all-schools scan.

### Work Course Selection (WRKDPT, multi-member work file)

Session-private holding of the selected course numbers (6-part key ASNUM/IDEPT/ISDEPT/
ICLAS/ISCLAS/INUMBR; this module writes ASNUM only, others zero; INUMBR is zeroed at
start-up).

### System Control (MENUCTL)

Read-only screen header (centered header text, screen name).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain a free work-file member name | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ADDMBR | Add the member to WRKDPT and WRKDLC | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ZAPMBR | Remove the work-file members on cancel | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| STC510JQ | Batch print program for the qualification listing (job QUAL_LST) | Not found |
| SST632 | School multi-selection; writes WRKDLC | Available |
| SST640 | Course multi-selection; writes WRKDPT | Available |
| TBLF03 | Table default-value lookup (the '?' help on type/status) | Available (MMSRC) |
| TBLF04 | Table value description + validity lookup | Available (MMSRC) |
| MENU16 | Look up system option 8228 to obtain the job queue name | Available (CTLSRC) |
| MSGJOBQ | Post the job-submission message | Available (CTLSRC) |
| DAT505 | 8-digit to 6-digit date conversion | Available (CTLSRC) |
| IDATE | 6-digit date validity | Available |
| DAT506 | Year-range validation; supplies error text | Available |
| DATCHG | Century/date split conversion | Available (CTLSRC) |
| DATGET | Current system date (6-digit) | Available (CTLSRC) |
| DAT508 | Current system date DDMMYYYY | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| TBLSTR | School table -- read only | Available |
| SGMCCTL1 (view over SGMCCT) | Course master -- read only | Available |
| SGMEXB | Exam-board master -- read only | Referenced; physical definition not staged |
| MENUCTL | Screen header -- read only | Available (CTLSRC) |
| WRKDPT | Course selection -- update, auto-locked | Available (MMSRC) |
| WRKDLC | School selection -- update, auto-locked | Available (MMSRC) |
| STCTTY / SZSTSF | Code tables via TBLF03/TBLF04 | Available (table utilities, MMSRC) |

## 9. Security and Authorization

- **No authority checks anywhere**: no SGM580 gate in the controller, no SGM527/SCHUAL
  school-authority check in the screen, no MENUPRF user-profile lookup. The user-ID field
  is declared in the RPG but never referenced.
- Session isolation is preserved: one shared private member name for both work files,
  passed to the batch job by name.
- Any user who can reach the menu item can list qualifications for any school, course, or
  teacher.

## 10. Error Messages

All messages are shown on row 21 of the screen (ERROR 60A, blinking, highlighted).

| # | Message | Triggered when |
|---|---|---|
| 01 | School selected does not exist. | Single school not found in TBLSTR |
| 02 | Course code selected does not exist. | Single course not found in course master |
| 03 | Invalid Run at Date entered. | Schedule date zero (with time) or invalid calendar date |
| 04 | Run at Date cannot be before Current Date. | Schedule date earlier than today (live check) |
| 05 | Run at Time can only be 0 if the Run at Date is blank. | Schedule time zero with a date |
| 06 | Invalid Run at Time entered. | Time out of range / min or sec over 59 / same-day past time |
| 07 | Teacher type is not valid. | Type not a valid STCTTY value |
| 08 | If type is '0', school base & course code must be blank. | Type '0' combined with school/course filters |
| 09 | Teacher status is not valid. | Status not a valid SZSTSF value |
| 10 | Exam Board is not valid. | Exam board not found in SGMEXB |
| 11 | Teacher # must be zeros if other is not blank. | Teacher number entered with other filters set |

The error array is declared for 14 messages; 11 are defined; all 11 defined messages are
used (no dead messages in this module).

## 11. Known Gaps and Business Risks

1. **No security at all.** No controller gate, no school-authority check, no user-profile
   lookup; the declared user-ID field is unused. This is the weakest access control of the
   five modules documented in this batch.
2. **Teacher name display never populated.** The screen declares a 40-character teacher
   name output field (row 11, blue), but the program never assigns it -- no teacher master
   file is even opened. The field always displays blank.
3. **Batch program name mismatch.** The module is STC511 but the job calls STC510JQ
   (family quirk, same pattern as S342/S343/S344). STC510JQ source is not staged -- report
   layout, the handling of type '0'/non-YMS teachers, and scope application are "Unable to
   determine from source code."
4. **Job queue option differs from the family.** This module uses system option 8228; the
   sibling reporting modules use 9322. If 8228 is misconfigured the job queue lookup fails
   silently (no error path on the lookup itself).
5. **All-schools scan has no eligibility filter.** Unlike S344, the blank-school scan
   writes EVERY school in TBLSTR -- closed or ineligible schools are included.
6. **Stale screen text.** The display file's TEXT keyword still reads "Event performance
   reporting selection screen" -- inherited from an earlier screen, misleading in
   directory listings (same family quirk as S341).
7. **Schedule-date hand-off format.** The 6-digit run date produced by DAT505 (DDMMYY) is
   copied to a 6-character variable and passed as SCDDATE without an explicit format
   (default CYYMMDD); digit layouts only coincide for some dates. Unable to determine from
   source code how the system in fact behaved for real dates.
8. **Member-management utilities not staged.** MBRGET/ADDMBR/ZAPMBR are marked "Not
   found" per the batch instructions (the local staging mirror lists them as saved --
   discrepancy noted; behaviour is described from the CLP call sites only).
9. **Commented-out `/* GOTO INTERACT */`** in the controller (line 51) -- family leftover.

## 12. Considerations for Modernisation

- Add the standard school-user authority check (SGM580) at the controller, and consider
  the per-school SGM527 pattern used by S344.
- Populate or remove the teacher-name display field (open the teacher master, or drop the
  field).
- Unify the job-queue option (8228 vs 9322) or document why this module differs.
- Decide whether the all-schools scan should apply eligibility/close-date filters as S344
  does.
- Fix the 6-digit schedule-date hand-off (native date types end to end); refresh the stale
  DSPF TEXT keyword.
- Recover or re-document STC510JQ so the end-to-end qualification listing is auditable.
