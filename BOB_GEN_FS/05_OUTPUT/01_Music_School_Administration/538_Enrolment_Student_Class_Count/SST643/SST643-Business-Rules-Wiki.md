# Enrolment Student/Class Count
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern the
**Enrolment Student/Class Count** module (S538). The module lets the user select a
report month (and optionally a future run date/time), then submits a batch job that
prints the active student and class counts for that month, broken down by school,
course base, course and course level, with previous-month and intake comparisons.

The module is a selection screen plus a batch job:

| Component | Program | Role |
|---|---|---|
| Menu entry controller | SST643CL | Runs the selection screen, then submits the batch job |
| Selection screen | SST643 | Month / run date / run time entry with validation |
| Batch job controller | SST641JQ | Sets up the data query and report overrides, calls the report program |
| Report program | SST641 | Reads the queried enrolment data and writes 4 reports |
| Companion report program | SST954 | All-school by course/level report added 16/07/2012 (source not staged) |

The sibling module S539 (Age Group Distribution & Dropout, SST644) uses a
byte-for-byte copy of this module's controller, screen and selection program
(program names and the screen title only differ); the batch side (SST642/SST642JQ)
is different and is documented in the S539 package.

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

The system keeps a monthly enrolment summary (one record per school, base, course,
level, type combination, with a student count and a class count, an enrolment
status and an optional age-group marker). The batch refresh program SEN505
maintains those monthly summary counts.

This module reports on that summary for one chosen month:

- The selection screen defaults the report month to the current system month and
  the run date/time to blank (immediate run).
- On "Accept Print" the controller submits the batch job SST641JQ to the job queue
  resolved for this option (8228), optionally scheduled to the entered date/time.
- The batch job:
  1. refreshes the enrolment summary counts via SEN505CL when the report month is
     the current system month or later;
  2. opens a query on the enrolment summary restricted to (report month) AND
     (status ACTIVE) AND (age group blank), ordered by school, base, course, level
     and type;
  3. overrides the four report files to 180 columns, 12 characters per inch,
     unlimited pages;
  4. calls SST641, which applies the running user's store/base access limits and
     school authorisation, then prints:
     - Report 1 (SST641RP): Active Student Count By Course/Level, by school
     - Report 2 (SST641R2): Active Student Count By Course Base, by school
     - Report 3 (SST641R3): Active Class Count By Course/Level, by school
     - Report 4 (SST641R4): Active Class Count By Course Base, by school
  5. (16/07/2012) opens a second query with the same selection but WITHOUT the
     school key and calls SST954, which prints the same student/class counts for
     all schools combined, by course/level (reports on SST954RP/SST954R2).

Each per-course line shows the count per course level (00 to 12), the share of the
course total per level, and the comparison columns: previous month, current month,
new/cover intake, rejoined, and the combined total.

## 2. How to Access This Module

- From the menu: select **Enrolment Student/Class Count** (S538). The menu runs
  SST643CL, which displays the selection screen (SST643).
- After "Cmd 07 = Accept Print", the report runs as a batch job (SST641JQ) on the
  job queue assigned to option 8228; a job-status message is shown for the job.
- The controller and the screen perform NO program-level user-authority check
  (no SGM580, no GETUSR call anywhere in the staged entry path). Access to the
  module is enforced by the calling menu and by IBM i object authority. The
  running user's store/base access limits and school authorisation ARE applied to
  the data the batch job prints (see BR-010, BR-011).

## 3. User Stories

Short list -- full stories in `SST643-User-Stories.md`:

1. US-001 Run the active student/class count report for the current month
2. US-002 Choose a specific report month
3. US-003 Schedule the report for a later date and time
4. US-004 See the per-school, per-course, per-level breakdown
5. US-005 See only the schools, bases and courses I am authorised for
6. US-006 Compare counts with the previous month and with new/rejoined intake

## 4. Business Rules

### BR-001: No program-level authority check in the entry path
The controller (SST643CL), the screen program (SST643) and the batch controller
(SST641JQ) contain no call to an authority program (no SGM580, no GETUSR). Access
to the menu entry is enforced by the calling menu and by IBM i object authority.
Restriction of the printed data is done separately, per record, inside the batch
report program (BR-010, BR-011).
Source: SST643CL.CLP (no CALL to SGM580/GETUSR); SST643.RPG and SST641JQ.CLP likewise.

### BR-002: The selection screen defaults to the current month and immediate run
Before the screen is first displayed, the report month field is defaulted to the
current system year-month and the run-at date and run-at time fields are zeroed
(blank). A blank run date/time means "run now" (the job is submitted immediately,
unscheduled).
Source: SST643.RPG lines 58-74 (zeroing of run fields; YYMM = system date / 100 before the EXFMT loop).

### BR-003: "Return" (Cmd 01) submits nothing
Pressing Cmd 01 ends the program with the cancel code set, and the controller ends
without submitting any job. Only Cmd 07 (Accept Print) can start the report.
Source: SST643.RPG lines 84-87; SST643CL.CLP lines 30, 64.

### BR-004: The report month must be a valid, not-future month
The report month is validated as: not blank (message 01); a real calendar month,
checked by building a day-01 date from it and testing the format (message 06);
within the allowed year range (DAT506, error text returned by that utility); and
not greater than the current system year-month (message 07).
Source: SST643.RPG lines 90-133; error table lines 259-265.

### BR-005: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (02), must be a real calendar
date (02), within the allowed year range (DAT506), and not before the current date
(03); the run time must not be zero (04) -- "Run at Time can only be 0 if the Run
at Date is blank" -- must be within 000000-235959 with minutes and seconds no
greater than 59 (05), and if the run date is today the time must not be in the
past (05).
Source: SST643.RPG lines 140-244; error table lines 259-265.

### BR-006: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for the
job queue associated with option value 8228 and submits the batch job on that
queue (SBMJOB, job name SST641JQ), adding SCDDATE/SCDTIME only when a run
date/time was entered. A job-status message for the job is then displayed
(MSGJOBQ 'SST641JQ').
Source: SST643CL.CLP lines 34-60.

### BR-007: The batch job defaults a blank month to the current system month
Defensively, if the batch job receives a blank month parameter it replaces it with
the current system year-month (derived from the system date). In normal operation
the screen already defaults and validates the month, so this is a safety net.
Source: SST641JQ.CLP lines 21-32.

### BR-008: The enrolment count refresh runs only for current or future months
Before querying the data, the batch job calls the enrolment count refresh program
(SEN505CL) only when the report month is greater than or equal to the current
system year-month. For historical months the existing summary data is used as-is.
Source: SST641JQ.CLP lines 33-36.

### BR-009: The report data scope is active, non-age-group enrolments for the month
The batch job opens its query on the enrolment summary with the selection:
enrolment month equals the report month, AND enrolment status equals ACTIVE, AND
age group is blank; records are ordered by school, course base, course, level and
type. Age-grouped enrolment records are deliberately excluded from this report
(the S539 module covers them).
Source: SST641JQ.CLP lines 46-55.

### BR-010: The running user's store and base access limits restrict the report
At start the batch report program resolves the running user's user number from the
menu-user preference table; if the user has no store-access record in the
user-store (sales team/staff) file, the job prints only the four report footers
(no data) and ends. If the user's access level is base-level, every record is
additionally tested against the user's list of authorised bases and records for
other bases are skipped.
Source: SST641.RPG INIT subroutine (lines 132-172); PRTDTA base check (lines 212-215).

### BR-011: Every record is tested against the running user's school authorisation
For every data record the batch report program calls the school-authority utility
(SGM527) with the running user and the record's school; records the user is not
authorised for are skipped. The earlier lookup of the user's personal school-access
list (SCHUAL) that gated this check is commented out (change 22/02/2012), so the
utility check now applies to every record for every user; the section comment
still refers to "if user has sch access limit", which is stale.
Source: SST641.RPG lines 199-209 (commented CHAIN on 200-201; live SGM527 block 202-209).

### BR-012: The four per-school reports are built by grouping school, then base, then course
The report program reads the queried data in school/base/course/level/type order
and accumulates per-course totals. When the course changes, it writes the
per-course detail line (level counts 00-12 plus the comparison columns); when the
base changes, it writes the base subtotal line; when the school changes, it writes
the school total line (and resets the accumulators). After the last record, the
grand-total line and each report's footer are written. The same accumulation
drives all four reports: reports 1 and 3 use the student count and class count
respectively; reports 2 and 4 are the "by course base" variants. Course levels
10, 11 and 12 were added on 17/07/2012 (levels 00-09 existed before).
Source: SST641.RPG PRTDTA (lines 190-337, level 10-12 blocks stamped 17072); STRSUM/BSESUM subroutines (lines 351-392); PRTF record names DET01/SCHTOT, BSETT2/SCHTT2, DET31/SCHTT3, BSETT4/SCHTT4.

### BR-013: Each course line carries previous-month and intake comparison columns
For each course, the report program re-searches the data to derive: the
previous-month active count (previous month, status ACTIVE); the current-month
new-intake count (status NWI); the current-month cover count included in "new"
only where the in/out marker is 'I' (status COV); and the current-month rejoined
count (status RJN). These feed the PREV, CURR, NEW/COV, RJN and combined-total
columns of the detail line. Note: the batch query itself is fixed to the single
(report month, ACTIVE, blank age group) selection, so the data actually returned
by these re-searches cannot be confirmed from the staged source -- see Known
Gaps.
Source: SST641.RPG WRTD01 re-search blocks (lines 451-506); SST641RP.PRTF DET01 fields ZPREV/ZCURR/ZNEW/ZRJN/ZNRJ and header labels PREV/CURR/NEW-COV/RJN/TTL (lines 99-107, 185-253).

### BR-014: An all-school variant of the report was added on 16/07/2012
After the four per-school reports, the batch job opens a second query with the
same selection but keyed WITHOUT the school field (so the data is ordered
base/course/level/type only) and calls the companion program SST954, which prints
the student/class counts for all schools combined, by course/level, on two more
report files (SST954RP, SST954R2). The same change raised the report page width
from 80 to 180 columns so that course levels 10-12 fit.
Source: SST641JQ.CLP lines 69-83 and header note 160712; PRTF width override lines 60-63.

### BR-015: Reports are 180-column, unlimited-page, with repeating headers
All report files are overridden at job level to page size "none" (unlimited
pages), 180 columns, 12 characters per inch. The report program re-writes the
report header block whenever a page overflows.
Source: SST641JQ.CLP lines 60-63, 78-79; SST641.RPG OVRFLW/OVRFL2/OVRFL3/OVRFL4 subroutines.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment Student/Class Count S538] --> B[SST643CL controller]
    B --> C[SST643 selection screen: month defaults to system YM, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[End, no job submitted]
    D -- Cmd 07 Accept Print --> F{Validate month and run date/time}
    F -- error message --> C
    F -- valid --> G[Resolve job queue via MENU16 option 8228]
    G --> H[SBMJOB SST641JQ on job queue, with schedule date/time if entered]
    H --> I[Show job status message, screen ends]
    H --> J[Batch SST641JQ: default blank month to system YM]
    J --> K{Report month is system month or later?}
    K -- yes --> L[CALL SEN505CL enrolment count refresh]
    K -- no --> M[OPNQRYF on SENENR: month, status ACT, age group blank, ordered by school/base/course/level/type]
    L --> M
    M --> N[OVRPRTF 4 reports to 180 columns, CALL SST641]
    N --> O[SST641: resolve user store/base access, sequential pass with per-record SGM527 school check]
    O --> P[Print 4 reports: per-course detail, base subtotals, school totals, grand totals, footers]
    P --> Q[Second OPNQRYF without school key, OVRPRTF 2 more reports, CALL SST954 all-school by course/level]
```

## 6. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Report year/month must not be blank | 01 Printing Year / Month must not be blank ! | SST643.RPG line 90-94 |
| V-2 | Report year/month must be a valid calendar month (day-01 date format check) | 06 Report Year/Month must be in YYYYMM format. | SST643.RPG lines 95-117 (SGM525) |
| V-3 | Report year/month must be within the allowed year range | text returned by DAT506 | SST643.RPG lines 118-127 (DAT506) |
| V-4 | Report year/month must not be greater than the system year/month | 07 Report Year/Month must not greater than system YM. | SST643.RPG lines 128-133 |
| V-5 | Run at Date required when a run date/time pair is started | 02 Invalid Run at Date entered. | SST643.RPG lines 147-150 |
| V-6 | Run at Date must be a real calendar date, within the allowed year range | 02 / DAT506 text | SST643.RPG lines 151-181 (DAT505, IDATE, DAT506) |
| V-7 | Run at Date cannot be before the current date | 03 Run at Date cannot be before Current Date. | SST643.RPG lines 192-205 |
| V-8 | Run at Time required when the run date is entered | 04 Run at Time can only be 0 if the Run at Date is blank. | SST643.RPG lines 209-213 |
| V-9 | Run at Time must be within 000000-235959 with minutes and seconds no greater than 59 | 05 Invalid Run at Time entered. | SST643.RPG lines 215-235 |
| V-10 | If the run date is today, the run time must not be in the past | 05 Invalid Run at Time entered. | SST643.RPG lines 237-244 |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Enrolment summary (monthly counts per school/base/course/level/type) | SENENR | Read-only data source for all reports (via OPNQRYF) |
| Menu user preference | MENUPRF | Read-only; maps the running user ID to the numeric user number |
| User store access (sales team/staff file) | SCHUCT | Read-only; must contain the user, otherwise no data is printed |
| User base access list | SCHCPD | Read-only; limits records to authorised bases when the user is base-level |
| User school access list | SCHUAL | NOT consulted -- the lookup is commented out (22/02/2012); see BR-011 |
| School list | TBLSTR | Read-only; school names for the report headers |
| Course base description | SGMBSE | Read-only; base descriptions for the base report |
| System control | MENUCTL | Read-only; system name for the screen header |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST643CL | Menu entry controller | Available (staged in module folder) |
| SST643 | Selection screen program | Available (staged in module folder) |
| SST641JQ | Batch job controller | Available (staged in module folder) |
| SST641 | Batch report program (4 reports) | Available (staged in module folder) |
| SST954 | All-school by course/level report program (16/07/2012) | Not found |
| SEN505CL | Enrolment count refresh (called for current/future months) | Not found |
| MENU16 | Resolve job queue from menu option 8228 | Available (staged, shared utility) |
| MSGJOBQ | Display submitted-job status message | Available (staged, shared utility) |
| DATGET | System date (screen header) | Available (staged, shared utility) |
| DATCHG | Date format conversion (SYS to YMD) | Available (staged, shared utility) |
| DATE10 | System date with century (header) | Available (staged, shared utility) |
| DATE05 | Date arithmetic (used by companion programs of this family) | Available (staged, shared utility) |
| DAT505 | Century padding for dates | Available (staged, shared utility) |
| DAT506 | Date/year-range validation | Available (staged, shared utility) |
| DAT507 | Date format conversion (YMD/DMY) | Available (staged, shared utility) |
| DAT508 | System date with century (batch controllers) | Available (staged, shared utility) |
| DAT509 | Month number to month name (report header) | Not found |
| IDATE | Calendar date validation | Available (staged, shared utility) |
| SGM525 | Calendar format validation (month entry) | Available (staged, shared utility) |
| SGM527 | School authorisation check (per record, batch) | Available (staged, shared utility) |

### Database Files Used

| File | Access |
|---|---|
| SENENR | Sequential read of an OPNQRYF query result (two queries per job) |
| MENUCTL | CHAIN (key 1) then CLOSE (screen and batch) |
| MENUPRF | CHAIN by user ID (batch) |
| SCHUCT | CHAIN by user number (batch) |
| SCHCPD | CHAIN by user number + base (batch) |
| TBLSTR | CHAIN by school number (batch) |
| SGMBSE | CHAIN by base number (batch) |

### Printer Files Used

| File | Report |
|---|---|
| SST641RP | Active Student Count By Course/Level (by school) -- records HDR, HDR2, HDR3, DET01, SCHTOT, FOOTER |
| SST641R2 | Active Student Count By Course Base (by school) -- records HDR21-23, BSETT2, SCHTT2, FOOTR2 |
| SST641R3 | Active Class Count By Course/Level (by school) -- records HDR31-33, DET31, SCHTT3, FOOTR3 |
| SST641R4 | Active Class Count By Course Base (by school) -- records HDR41-43, BSETT4, SCHTT4, FOOTR4 |
| SST954RP / SST954R2 | All-school by course/level (student and class variants) -- definitions Not found |

## 9. Security and Authorization

- No SGM580/GETUSR or other program-level authority call exists in the staged entry
  path (BR-001). Menu and object authority gate the module.
- The batch report program restricts output by the running user:
  - no store-access record (SCHUCT) = no data at all (footers only);
  - base-level access (SUSBSL 'A') = records limited to the user's base list (SCHCPD);
  - every record must pass the SGM527 school-authority check (BR-011).
- All data files are read-only for this module; no record is written, updated or
  deleted, so the module produces no audit trail of its own.

## 10. Error Messages

The selection screen (SST643) defines seven error messages (error table, source
lines 259-265), shown in the screen's error line:

| # | Message (verbatim) |
|---|---|
| 01 | Printing Year / Month must not be blank ! |
| 02 | Invalid Run at Date entered. |
| 03 | Run at Date cannot be before Current Date. |
| 04 | Run at Time can only be 0 if the Run at Date is blank. |
| 05 | Invalid Run at Time entered. |
| 06 | Report Year/Month must be in YYYYMM format. |
| 07 | Report Year/Month must not greater than system YM. |

The batch side defines no error messages of its own; a failed validation on the
screen prevents submission, and the job-status message (MSGJOBQ) reports the
submitted job's status after Accept.

## 11. Known Gaps and Business Risks

- **Staged SST641.RPG is truncated at the O-spec banner**: the staged file ends at
  line 1164 on the O-spec banner line, so the actual WRITE statements (field
  positions, edit codes) are not in the staging capture. The report record layouts
  are recoverable from the staged PRTF definitions instead.
- **SENENR definition not staged**: the physical file definition (full field list,
  key) is not in the staging area; field behaviour is inferred from the OPNQRYF
  selection string, the RPG usage and the PRTF fields.
- **Re-search vs fixed query mismatch (BR-013)**: the per-course previous-month /
  NWI / COV / RJN columns are computed by re-positioning the same queried data with
  (month, status, school, age group, course) keys, while the batch query is fixed
  to the single (report month, ACTIVE, blank age group) selection and ordered by
  school/base/course/level/type. Whether the PREV / NEW/COV / RJN columns are
  populated in production is "Unable to determine from source code."
- **Companion programs not staged**: SEN505CL (count refresh), SST954 and its two
  PRTFs (all-school report), DAT509 (month names) are not in the staging area;
  their behaviour is known only from the call sites.
- **User-store file (SCHUCT) and user-base file (SCHCPD) definitions not staged**:
  the meaning of the access-level marker and the base-list structure are inferred
  from usage only.
- **Unconditional school check (BR-011)**: since 22/02/2012 the SGM527 school
  check applies to every record for every user; users whose intent was "no school
  restriction" may be filtered unexpectedly if SGM527 returns anything other than
  'Y'. The stale comment makes the current behaviour easy to misread.
- **Shared selection program with S539**: SST644 is a copy of SST643; a change to
  one copy does not automatically reach the other (they diverge as independent
  programs).

## 12. Considerations for Modernisation

- Move the OPNQRYF selection/key setup out of CL into a parameterised query or a
  single data-access layer shared by SST641 and SST954 (and the S539 twin).
- Replace the per-record program call for school authorisation with a pre-fetched
  set of authorised schools for the running user (one lookup per job, not per
  record).
- The fixed 180-column, CPI-12 page layout and the manual header re-write on
  overflow map directly to a modern paged report with automatic repeating headers.
- Consolidate the near-identical validation blocks of SST643/SST644/SST720 (same
  month and run date/time rules, slightly different message tables) into one shared
  validation service.
- Store the report month, schedule and run user with the job so the batch side does
  not need defensive re-derivation (BR-007).
