# Active Student By Sch/Base/Course
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Active Student By Sch/Base/
Course** module (module S544, primary program SST912). It is written in plain
business language for functional readers; program identifiers appear only where
they are the evidence source. Every rule is traceable to the staged source
files listed in Appendix B of the Functional Specification.

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Active Student By Sch/Base/Course module produces a single spooled report
of active student counts for a given Year/Month, organised by school, base and
course. The user enters the report Year/Month (YYYYMM, defaults to the current
system year-month and must not be later than it) and optionally a run-at date
and time, then accepts. One batch job (SST913JQ) is submitted (immediately or
scheduled). The job builds a query view of the enrolment inventory file
(SENENR) restricted to the requested year-month with active status and
non-negative counts, opens it sorted by base, course, level, type and school,
asks the (not staged) school-list program SST914 to populate a working school
list, and then runs the report program SST913. SST913 walks the view once per
school, keeping only the schools on the working list (and, for users without
full subscription, only the bases the user holds), and accumulates the
per-record count measure per course; it prints, per school pass, course detail
rows with one count column per school, base subtotals and a grand total. When
more than 16 schools are involved a second set of school columns (17-32) is
printed from a second printer file. The report program's O-spec (output record
formats) is missing from the staged source copy, so the exact line layout of
each printed record is only partially verifiable (the two printer file
definitions are staged).

## 2. How to Access This Module

- Menu name: **Active Student By Sch/Base/Course** (module S544; screen title
  "Active Student Count By Sch/Base/Course").
- The module is entered through CL wrapper SST912CL, which calls the panel
  program SST912 and, on accept, submits the batch job. The wrapper allocates
  no working-file members itself; the batch job allocates the single working
  member it needs.
- Screen SST912FM shows: "To Print Report For: Year / Month" (YYYYMM,
  defaults to the current system year-month), Run at Date (DD/MM/YYYY), Run at
  Time (HH:MM:SS).
- Operator keys: Cmd01 = Return, Cmd07 = Accept Print.

## 3. User Stories

Short list (full text in `SST912-User-Stories.md`):

1. US-001 -- Request the active student count report for a year-month
2. US-002 -- Schedule the report for a later run date and time
3. US-003 -- Receive the report as a batch spool without tying up the workstation

## 4. Business Rules

### BR-001: Report Year/Month is mandatory and must be a valid year-month
The field is pre-filled with the current system year-month. A zero/blank value
stops processing with "Printing Year / Month must not be blank !" (ERR01). A
value that is not a valid year-month is rejected with "Report Year/Month must
be in YYYYMM format." (ERR06); the shared year-range validator (DAT506) can
reject it with its own text.
Source: SST912.RPG (YYMM validation, ERR,1/ERR,6 moves, CALL SGM525/DAT506);
error table lines 259-264.

### BR-002: Report Year/Month must not be later than the current system year-month
A Year/Month greater than the current system year-month is rejected with
"Report Year/Month must not greater than system YM." (ERR07). Historical
periods are allowed.
Source: SST912.RPG (YYMM IFGT SYSYM check); error table line 265.

### BR-003: Blank Year/Month at the batch stage falls back to the current system year-month
If the batch job receives a blank year-month character value, it substitutes
the current system year-month derived from the inventory date utility (DAT508
converted via DAT507).
Source: SST913JQ.CLP (DAT508/DAT507, &YYMMC blank check).

### BR-004: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date
(DAT505 + IDATE; failure gives "Invalid Run at Date entered." ERR02), checked
by the year-range validator (DAT506), converted (DATCHG) and compared with the
current date -- a run-at date earlier than the current date is rejected with
"Run at Date cannot be before Current Date." (ERR03). A blank run-at date with
a non-zero run-at time also fails with ERR02. Scheduling a later (future) date
is allowed.
Source: SST912.RPG (run-at date validation, ERR,2/ERR,3); error table lines
260-261.

### BR-005: Run at Time rules
When a run-at date is entered, the time must be non-zero (zero time gives
"Run at Time can only be 0 if the Run at Date is blank." ERR04); the time is
range-checked as HHMMSS (ERR05 "Invalid Run at Time entered.", including
minutes/seconds above 59) and a time earlier than the current time on the same
day is rejected with ERR05. When the run-at date is blank, the time must be
zero (a non-zero time fails with ERR02).
Source: SST912.RPG (run-at time validation, ERR,4/ERR,5); error table lines
262-263.

### BR-006: One batch job per accepted request
On Accept the CL wrapper submits a single job named SST913JQ carrying the
year-month; if both a run-at date and time are non-zero the job is scheduled
with SCDDATE/SCDTIME, otherwise it runs immediately. The run queue comes from
the menu control utility (MENU16, option value 8228) and the submission is
announced with a job queue message (MSGJOBQ, job 'SST913JQ').
Source: SST912CL.CLP (MENU16 8228, SBMJOB SST913JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-007: The report population is the active enrolment inventory for the requested month
The batch job opens the enrolment inventory file (SENENR) through a query view
that keeps only records where: the enrolment year-month equals the requested
year-month, the enrolment status is ACT (active), the age/agency code field is
blank, and both count fields (class count and course count, inferred) are
greater than or equal to zero. The view is sorted by base, course, level, type
and school.
Source: SST913JQ.CLP (OPNQRYF QRYSLT on SENENR, SFEYMN/SFESTS/SFEAGC/SFESCN/
SFECCN; KEYFLD list).

### BR-008: Only schools on the working school list appear in the report
The report program processes each record only if the record's school is found
on the working school list (WRKDLC). The working list member is allocated by
the batch job and populated by the school-list program SST914, which is not
staged; the exact population logic (all schools in the selection, or an
authorisation-filtered subset) is Unable to determine from source code.
Source: SST913JQ.CLP (MBRGET/ADDMBR/OVRDBF WRKDLC, CALL SST914); SST913.RPG
(PRTDTA: SFELID CHAINWRKDLC, skip when absent).

### BR-009: Base access restriction for users without full subscription
At report initialisation the user's menu user number is looked up in the
school user control file (SCHUCT). For users NOT on the list, if the
subscription level is not A an internal restriction is set: each record must
then also have a base access record (SCHCPD) for the user and the record's
base, otherwise the record is excluded from the counts. Users on the list (or
with subscription level A) are not base-restricted by this check.
Source: SST913.RPG (INIT: CHAINMENUPRF, CHAINSCHUCT, indicator 61 from SUSBSL;
PRTDTA: KEYS2 CHAINSCHCPD skip).

### BR-010: Counts are accumulated per course and printed as per-school columns
For each school (outer pass over the working list), the report program reads
the entire (sorted) view and, for records of that school only, adds the
per-record count measure (SFESCN; inferred to be the active student count of
the enrolment) to that school's column for the current course. When the course
changes, the accumulated course total row is printed (course code, description
from the course master SGMCCTL1, one count column per school, row total). The
count measure's precise business meaning rests on the SFESCN field name and
usage; the file definition is not staged.
Source: SST913.RPG (PRTDTA school loop ADD SFESCN CNT,Z; GETCSE; WRCTOT).

### BR-011: Base breaks, base subtotals and grand total
When the base changes (within a school pass), the open course is closed first,
then a base break is printed with the base number and base description from
the base master (SGMBSE), and a base subtotal row is printed (per-school
base counts and running totals per school). After all schools are processed,
a grand total row is printed. When more than 16 schools are involved, the
17th-32nd columns are printed on a second printer file (SST913R2) with
matching detail, subtotal and total rows.
Source: SST913.RPG (GETBSE, WRBTOT, WRGTOT, Y IFGT 16 branches, WRITEBRK01/
WRITESUM01/WRITESUM02 and the _2x variants).

### BR-012: Report header carries the period and page information
The printer headers carry the system control centre text, the user id, the
screen system date (with century), the time, the title "Active Student By
School/Base/Course", the period (month name and year, e.g. built from the
month-name utility DAT509 plus the year), and the page number. The month name
utility (DAT509) is not staged.
Source: SST913.RPG (INIT DATE10; WDATED build with CALL DAT509); SST913RP.PRTF
(HDR/HDR2 formats).

### BR-013: Printer format overrides for wide pages
Before printing, the batch job overrides both printer files to 240 lines with
a CPI of 15 (changed 03/02/2012 from 210 lines / CPI 13.3).
Source: SST913JQ.CLP (OVRPRTF FILE(SST913RP/SST913R2) PAGESIZE(*N 240) CPI(15)).

### BR-014: Working members are created and released by the batch job only
The batch job allocates one working member (MBRGET) and adds it to the working
school list (ADDMBR), overrides the file to the member, and on completion
removes the override and deletes the member (ZAPMBR). The CL wrapper performs
no member allocation.
Source: SST913JQ.CLP (MBRGET/ADDMBR/OVRDBF/DLTOVR/ZAPMBR).

## 5. Process Flow

```
flowchart TD
  A[User selects menu Active Student By Sch/Base/Course] --> B[CL wrapper calls panel SST912]
  B --> C[Panel shows Year/Month defaulting to current, run at date/time]
  C --> D{User accepts Cmd07}
  D -->|Cmd01 Return| E[Panel returns, no job]
  D -->|No| C
  D -->|Yes| F[Validate Year/Month ERR01/ERR06/ERR07 and run at date/time ERR02 to ERR05]
  F -->|invalid| G[Show error, re-display]
  G --> C
  F -->|valid| H[Submit batch job SST913JQ immediate or scheduled]
  H --> I[Job builds active enrolment query view for the month, sorted by base/course/level/type/school]
  I --> J[Job allocates working school list, SST914 populates it]
  J --> K[Report program opens view, header written]
  K --> L[For each school on the list, read view, keep authorised records, accumulate course counts]
  L --> M[Print course detail rows with per-school columns]
  M --> N[Print base breaks, base subtotals, grand total; second column set when more than 16 schools]
  N --> O[Release working member, spool report]
```

## 6. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Report Year/Month must not be blank/zero | ERR01, screen re-displayed |
| V-02 | Report Year/Month must be a valid YYYYMM year-month (format and year range) | ERR06 (or DAT506 text), screen re-displayed |
| V-03 | Report Year/Month must not be greater than the current system year-month | ERR07, screen re-displayed |
| V-04 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR02, screen re-displayed |
| V-05 | Run at Date must not be earlier than the current date | ERR03, screen re-displayed |
| V-06 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR04, screen re-displayed |
| V-07 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR05, screen re-displayed |
| V-08 | Record's school must be on the working school list (batch stage) | Record excluded from the report (silent) |
| V-09 | For restricted users, record's base must have a base access record (batch stage) | Record excluded from the report (silent) |

## 7. Data Entities

| Entity (business term) | Staged physical file | Role in this module |
|---|---|---|
| ENROLMENT_INVENTORY (enrolment active inventory) | SENENR | Source of active enrolment records for the requested month (year-month, status, base, course, level, type, school, count fields) |
| SCHOOL (school master) | TBLSTR | School short name (header builder -- currently commented out) |
| BASE (base master) | SGMBSE | Base description on base breaks |
| COURSE (course master by course number) | SGMCCTL1 | Course code description on detail rows |
| SCHOOL_USER_CONTROL | SCHUCT | Base-restriction gate (subscription level A/S) |
| BASE_ACCESS (school base permission) | SCHCPD | Per-base record filter for restricted users |
| WORKING_SCHOOL_LIST | WRKDLC | Per-request list of schools included in the report (populated by SST914) |
| MENU_CONTROL | MENUCTL | Centre text; run-queue resolution (queue ref 8228) |
| MENU_PREFERENCE | MENUPRF | User's menu user number |
| REPORT_OUTPUT | SST913RP / SST913R2 | Printer files: main columns 1-16 / extended columns 17-32 |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST912 | Panel program (validation, selection) | Available (staged) |
| SST912CL | CL entry wrapper (panel, submit) | Available (staged) |
| SST913 | Report program (accumulation, totals, printing) | Available (staged; O-spec missing from staged copy) |
| SST913JQ | Batch job wrapper (query view, members, printer overrides, dispatch) | Available (staged) |
| SST914 | School list population (working school list) | Not found |
| DAT508 | Inventory date retrieval (current date fallback) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DAT509 | Month name retrieval (report period) | Not found |
| SGM525 | Date format validator | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format change | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| MENU16 | Run-queue resolution (queue ref 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |

### Database Files Used

| File | Mode | Used By |
|---|---|---|
| SST912FM | Workstation | SST912 |
| SENENR | Read through query view (SENENR1/SENENR2) | SST913JQ (opens views), SST913 (reads) |
| MENUCTL | Read | SST912, SST913 |
| MENUPRF | Read | SST913 |
| WRKDLC | Read (working member) | SST913JQ (allocates), SST913 (school filter) |
| TBLSTR | Keyed read | SST913 (PRTSCH -- currently not called in active path) |
| SGMBSE | Keyed read | SST913 (base break) |
| SGMCCTL1 | Keyed read | SST913 (course description) |
| SCHUCT | Keyed read | SST913 (restriction gate) |
| SCHCPD | Keyed read | SST913 (base record filter) |
| SST913RP | Printer | SST913 (main columns 1-16) |
| SST913R2 | Printer | SST913 (extended columns 17-32) |

## 9. Security and Authorization

- **No panel/CL entry gate:** neither SST912 nor SST912CL performs an SGM580
  or GETUSR call; access is controlled at menu level and by IBM i object
  authority.
- **Base restriction in the report:** the report program chains MENUPRF for
  the menu user number and then SCHUCT; for users not on the list with a
  subscription level other than A, each record is filtered by a base access
  record (SCHCPD) for the user and the record's base (BR-009).
- **School inclusion via working list:** the report only includes schools
  present on the working list produced by SST914 (not staged); whether SST914
  applies its own authorisation filtering is Unable to determine from source
  code.

## 10. Error Messages

| No. | Message (exact, from SST912.RPG error table) |
|---|---|
| 01 | Printing Year / Month must not be blank ! |
| 02 | Invalid Run at Date entered. |
| 03 | Run at Date cannot be before Current Date. |
| 04 | Run at Time can only be 0 if the Run at Date is blank. |
| 05 | Invalid Run at Time entered. |
| 06 | Report Year/Month must be in YYYYMM format. |
| 07 | Report Year/Month must not greater than system YM. |

The batch chain has no user-visible error handling; abnormal termination
produces only the spool/job log.

## 11. Known Gaps and Business Risks

- **SST914 not staged:** the program that populates the working school list is
  absent; which schools appear in the report (all in the selection vs an
  authorisation-filtered set) is Unable to determine from source code.
- **SENENR file definition not staged:** the business meaning of the filter
  fields (SFEAGC blank, SFESCN/SFECCN >= 0) and of the counted measure SFESCN
  rests on field names and usage only.
- **Staged SST913.RPG copy is truncated:** the file ends at the O-spec header;
  the output record definitions (WRITEHDR/WRITEHDR2/WRITEBRK01/WRITEDET01/
  WRITESUM01/WRITESUM02 and the _2x variants for SST913R2) are absent. The
  exact printed layout per record is only partially verifiable from the two
  staged printer files (HDR/HDR2/BRK01 formats of SST913RP; HDR21/HDR22/BRK21
  formats of SST913R2).
- **PRTSCH not called:** the school short-name header builder subroutine
  (TBLSTR -> SCH01-32) is commented out of the active path in the staged copy;
  how the school header names are populated at present cannot be determined
  from the staged files.
- **DAT509 not staged:** the month-name utility used for the report period
  line is absent.
- No on-screen confirmation that the job completed; the user sees only the
  job-queue message at submission.

## 12. Considerations for Modernisation

- Replace the per-request working-file member and the OPNQRYF query-view
  pattern with a parameter object and a parameterised query.
- Recover or rebuild SST914 (and its authorisation logic) so the school
  inclusion rule is documented and testable.
- Replace the fixed 32-school, 16-column-per-page layout (two printer files,
  per-column counter fields) with a dynamic, data-driven layout.
- Surface batch completion status (spool available / failed) back to the
  requesting user.
- Re-verify the school header population (PRTSCH) after recovering the full
  O-spec of SST913.

---

*End of SST912 Business Rules Wiki -- Business View v2.0, module S544.*
