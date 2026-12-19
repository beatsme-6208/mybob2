# Age Group Distribution & Dropout
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern the
**Age Group Distribution & Dropout** module (S539). The module lets the user select a
report month (and optionally a future run date/time), then submits a batch job that
prints, for the age-group enrolments of that month, the distribution of students per
age group (children / teenager / adult) by school, course base and course, together
with the previous-month comparison, dropout counts and dropout percentage, and the
termination/completion status mix.

The module is a selection screen plus a batch job:

| Component | Program | Role |
|---|---|---|
| Menu entry controller | SST644CL | Runs the selection screen, then submits the batch job |
| Selection screen | SST644 | Month / run date / run time entry with validation |
| Batch job controller | SST642JQ | Sets up the data query, calls the report program |
| Report program | SST642 | Reads the queried enrolment data and writes 2 reports |

The selection screen and its controller are independent copies of the S538 module's
SST643/SST643CL programs (a file comparison shows only the program name, the screen
title and the timestamp stamps differ); the batch side (SST642JQ/SST642) is different
and is the focus of this document. S538 is documented in its own package.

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

The system keeps a monthly enrolment summary (one record per month, status, school,
base, course, level, type and age-group combination, with a student count). The batch
refresh program SEN505 maintains those monthly summary counts in a separate process.

This module reports on the age-group part of that summary for one chosen month:

- The selection screen defaults the report month to the current system month and the
  run date/time to blank (immediate run).
- On "Accept Print" the controller submits the batch job SST642JQ to the job queue
  resolved for this option (8228), optionally scheduled to the entered date/time.
- The batch job:
  1. opens a query on the enrolment summary restricted to (report month) AND
     (status in TRM, TFS, CMP, GRD, COV, TFT or ACT) AND (age group not blank),
     ordered by school, base, course, level, type and status. Unlike S538, no
     count-refresh program is called and the query result is a temporary file
     (no persistent query name) that is closed when the job ends;
  2. calls SST642, which applies the running user's store/base access limits and
     school authorisation, then prints:
     - Report 1 (SST642RP): Age Group Distribution & Dropout by course and level,
       by school
     - Report 2 (SST642R2): Age Group Distribution & Dropout by course base, by
       school

Each per-course line shows, for each age group (C = children, T = teenager,
A = adult): the previous-month active count, the current-month active count, the
dropout count and the dropout percentage; then the overall course dropout count and
percentage; and finally the six status counts (TRM, CMP, TFS, GRD, COV, TFT).

## 2. How to Access This Module

- From the menu: select **Age Group Distribution & Dropout** (S539). The menu runs
  SST644CL, which displays the selection screen (SST644).
- After "Cmd 07 = Accept Print", the report runs as a batch job (SST642JQ) on the
  job queue assigned to option 8228; a job-status message is shown for the job.
- The controller and the screen perform NO program-level user-authority check
  (no SGM580, no GETUSR call anywhere in the staged entry path). Access to the
  module is enforced by the calling menu and by IBM i object authority. The
  running user's store/base access limits and school authorisation ARE applied to
  the data the batch job prints (see BR-010, BR-011).

## 3. User Stories

Short list -- full stories in `SST644-User-Stories.md`:

1. US-001 Run the age group distribution & dropout report for the current month
2. US-002 Choose a specific report month
3. US-003 Schedule the report for a later date and time
4. US-004 See the per-school, per-course age group distribution
5. US-005 See only the schools, bases and courses I am authorised for
6. US-006 See the dropout rate per age group and the status mix

## 4. Business Rules

### BR-001: No program-level authority check in the entry path
The controller (SST644CL), the screen program (SST644) and the batch controller
(SST642JQ) contain no call to an authority program (no SGM580, no GETUSR). Access
to the menu entry is enforced by the calling menu and by IBM i object authority.
Restriction of the printed data is done separately, per record, inside the batch
report program (BR-010, BR-011).
Source: SST644CL.CLP (no CALL to SGM580/GETUSR); SST644.RPG and SST642JQ.CLP likewise.

### BR-002: The selection screen defaults to the current month and immediate run
Before the screen is first displayed, the report month field is defaulted to the
current system year-month and the run-at date and run-at time fields are zeroed
(blank). A blank run date/time means "run now" (the job is submitted immediately,
unscheduled). The screen program is an exact copy of the S538 screen program with
only the title and program name changed.
Source: SST644.RPG lines 58-74 (zeroing of run fields; YYMM = system date / 100 before the EXFMT loop).

### BR-003: "Return" (Cmd 01) submits nothing
Pressing Cmd 01 ends the program with the cancel code set, and the controller ends
without submitting any job. Only Cmd 07 (Accept Print) can start the report.
Source: SST644.RPG lines 84-87; SST644CL.CLP lines 30, 64.

### BR-004: The report month must be a valid, not-future month
The report month is validated as: not blank (message 01); a real calendar month,
checked by building a day-01 date from it and testing the format (message 06);
within the allowed year range (DAT506, error text returned by that utility); and
not greater than the current system year-month (message 07).
Source: SST644.RPG lines 90-133; error table lines 259-265.

### BR-005: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (02), must be a real calendar
date (02), within the allowed year range (DAT506), and not before the current date
(03); the run time must not be zero (04) -- "Run at Time can only be 0 if the Run
at Date is blank" -- must be within 000000-235959 with minutes and seconds no
greater than 59 (05), and if the run date is today the time must not be in the past
(05).
Source: SST644.RPG lines 140-244; error table lines 259-265.

### BR-006: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for the
job queue associated with option value 8228 and submits the batch job on that
queue (SBMJOB, job name SST642JQ), adding SCDDATE/SCDTIME only when a run
date/time was entered. A job-status message for the job is then displayed
(MSGJOBQ 'SST642JQ').
Source: SST644CL.CLP lines 34-60.

### BR-007: The batch job defaults a blank month to the current system month
Defensively, if the batch job receives a blank or spaces month parameter it replaces
it with the current system year-month (derived from the system date). In normal
operation the screen already defaults and validates the month, so this is a safety
net.
Source: SST642JQ.CLP lines 15-23.

### BR-008: No enrolment count refresh is run by this job
Unlike the S538 batch job, this job does NOT call the enrolment count refresh
(SEN505CL) for any month; it reports on the summary data as it stands. For the
current month the data therefore reflects the last refresh that ran through another
process.
Source: SST642JQ.CLP (no CALL to SEN505CL anywhere; only SST642 is called, line 48).

### BR-009: The report data scope is age-group enrolments in the seven end-states for the month
The batch job opens its query on the enrolment summary with the selection:
enrolment month equals the report month, AND enrolment status is one of TRM, TFS,
CMP, GRD, COV, TFT or ACT, AND age group is NOT blank; records are ordered by
school, course base, course, level, type and status. The query result is an unnamed
temporary file (no OPNID), so it disappears when the job closes it. Standard
(non age-group) enrolment records are deliberately excluded (the S538 module covers
them).
Source: SST642JQ.CLP lines 29-42; SST642.RPG CLOF equivalent via the job's CLOF OPNID(SENENR) (line 50).

### BR-010: The running user's store and base access limits restrict the report
At start the batch report program resolves the running user's user number from the
menu-user preference table; if the user has no store-access record in the
user-store (sales team/staff) file, the job prints only the two report footers
(no data) and ends. If the user's access level is base-level, every record is
additionally tested against the user's list of authorised bases and records for
other bases are skipped.
Source: SST642.RPG INIT subroutine (lines 121-159); PRTDTA base check (lines 196-199).

### BR-011: Every record is tested against the running user's school authorisation
For every data record the batch report program calls the school-authority utility
(SGM527) with the running user and the record's school; records the user is not
authorised for are skipped. The earlier lookup of the user's personal school-access
list (SCHUAL) that gated this check is commented out (change 22/02/2012), so the
utility check now applies to every record for every user; the section comment
"if user has sch access limit" still present in the source is stale.
Source: SST642.RPG lines 183-193 (commented CHAIN on 184-185; live SGM527 block 186-193).

### BR-012: The two reports are built by grouping school, then base, then course
The report program reads the queried data in school/base/course/level/type/status
order and accumulates per course. When the course changes it writes the per-course
detail line; when the base changes it writes the base subtotal line; when the school
changes it writes the school total line (and resets the accumulators). After the
last record the grand-total line and each report's footer are written. Report 1 is
organised by course and level; report 2 is the "by course base" variant. Both
reports share the same accumulation, the difference being the detail-line layout.
Source: SST642.RPG PRTDTA (lines 174-307); STRSUM (321-338), BSESUM (348-356), WRTD01 (358-439), WRTB21 (443-494), WRSSTT (496-528); PRTF record names DET01/SCHTOT and FOOTER.

### BR-013: Dropout is an out-going enrolment in status TRM or TFS, counted per age group
A student count is added to the course's dropout total when the record's in/out
marker is 'O' (out) AND the enrolment status is TRM (terminated) or TFS. The count
is accumulated separately per age group (C, T, A) into the per-age dropout columns
and into the overall course dropout count. The in/out condition was added by the
change stamped 06/05/08 (before that change the status alone drove the count).
Source: SST642.RPG lines 230-258 (per-age blocks, stamps 06058).

### BR-014: Current count and status mix are age-group aware
The current count for each age group is the student count where the age group
matches AND the enrolment status is ACT. In addition, six status-mix counts are
kept per course: TRM, CMP, TFS, GRD, COV and TFT; each of these counts only
records whose in/out marker is 'O' (change stamped 06/05/08). The status mix
columns are the same for all age groups (they are not split per age group).
Source: SST642.RPG lines 260-303.

### BR-015: Previous-month figures and dropout percentages come from re-searches of the query data
When a course line is written the report program re-positions the same queried data
by (previous month, status ACT, school, age group, course) to obtain the
previous-month active count per age group (CPREV, TPREV, APREV) and the combined
previous-month total (TTPRE). The previous month is derived from the report month
(minus one, with year rollover when the month is January). The dropout percentage
per age group is (dropout count / previous-month count) x 100, computed with
integer division then multiplication and truncated; the overall dropout percentage
is (course dropout count / previous-month total) x 100. Note: the query itself is
fixed to the single report month, so the data actually returned by these
previous-month re-searches cannot be confirmed from the staged source -- see Known
Gaps.
Source: SST642.RPG previous-month computation (lines 75-90, DAT509 month name); WRTD01 re-search blocks (lines 358-415); percentage arithmetic (lines 393-415).

### BR-016: Reports keep the 132-column PRTF default width
The batch job does NOT override the report files (no OVRPRTF); each report file
carries its own 132-column, unlimited-page setting in the PRTF definition. The
report program re-writes the report header block whenever a page overflows.
Source: SST642JQ.CLP (no OVRPRTF statements); SST642RP.PRTF and SST642R2.PRTF %%CP text 'Dropout Student Count By Age Group' PAGESIZE(*N 132); SST642.RPG OVRFLW/OVRFL2 subroutines (lines 161-172, 530-540).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Age Group Distribution and Dropout S539] --> B[SST644CL controller]
    B --> C[SST644 selection screen: month defaults to system YM, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[End, no job submitted]
    D -- Cmd 07 Accept Print --> F{Validate month and run date/time}
    F -- error message --> C
    F -- valid --> G[Resolve job queue via MENU16 option 8228]
    G --> H[SBMJOB SST642JQ on job queue, with schedule date/time if entered]
    H --> I[Show job status message, screen ends]
    H --> J[Batch SST642JQ: default blank month to system YM, no count refresh]
    J --> K[OPNQRYF on SENENR to a temporary file: month, status TRM/TFS/CMP/GRD/COV/TFT/ACT, age group not blank, ordered by school/base/course/level/type/status]
    K --> L[CALL SST642]
    L --> M[SST642: resolve user store/base access, sequential pass with per-record SGM527 school check]
    M --> N[Per record: accumulate per-age C/T/A prev/curr/dropout, dropout and status mix]
    N --> O[Print 2 reports: per-course detail, base subtotals, school totals, grand totals, footers]
    O --> P[Close query file, job ends]
```

## 6. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Report year/month must not be blank | 01 Printing Year / Month must not be blank ! | SST644.RPG lines 90-94 |
| V-2 | Report year/month must be a valid calendar month (day-01 date format check) | 06 Report Year/Month must be in YYYYMM format. | SST644.RPG lines 95-117 (SGM525) |
| V-3 | Report year/month must be within the allowed year range | text returned by DAT506 | SST644.RPG lines 118-127 (DAT506) |
| V-4 | Report year/month must not be greater than the system year/month | 07 Report Year/Month must not greater than system YM. | SST644.RPG lines 128-133 |
| V-5 | Run at Date required when a run date/time pair is started | 02 Invalid Run at Date entered. | SST644.RPG lines 147-150 |
| V-6 | Run at Date must be a real calendar date, within the allowed year range | 02 / DAT506 text | SST644.RPG lines 151-181 (DAT505, IDATE, DAT506) |
| V-7 | Run at Date cannot be before the current date | 03 Run at Date cannot be before Current Date. | SST644.RPG lines 192-205 |
| V-8 | Run at Time required when the run date is entered | 04 Run at Time can only be 0 if the Run at Date is blank. | SST644.RPG lines 209-213 |
| V-9 | Run at Time must be within 000000-235959 with minutes and seconds no greater than 59 | 05 Invalid Run at Time entered. | SST644.RPG lines 215-235 |
| V-10 | If the run date is today, the run time must not be in the past | 05 Invalid Run at Time entered. | SST644.RPG lines 237-244 |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Enrolment summary (monthly counts per month/status/school/base/course/level/type/age group) | SENENR | Read-only data source for all reports (via OPNQRYF temporary file) |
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
| SST644CL | Menu entry controller | Available (staged in module folder) |
| SST644 | Selection screen program | Available (staged in module folder) |
| SST642JQ | Batch job controller | Available (staged in module folder) |
| SST642 | Batch report program (2 reports) | Available (staged in module folder) |
| MENU16 | Resolve job queue from menu option 8228 | Available (staged, shared utility) |
| MSGJOBQ | Display submitted-job status message | Available (staged, shared utility) |
| DATGET | System date (screen header) | Available (staged, shared utility) |
| DATCHG | Date format conversion (SYS to YMD) | Available (staged, shared utility) |
| DATE10 | System date with century (header) | Available (staged, shared utility) |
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
| SENENR | Sequential read of an OPNQRYF temporary query result (one query per job) |
| MENUCTL | CHAIN (key 1) then CLOSE (screen and batch) |
| MENUPRF | CHAIN by user ID (batch) |
| SCHUCT | CHAIN by user number (batch) |
| SCHCPD | CHAIN by user number + base (batch) |
| TBLSTR | CHAIN by school number (batch) |
| SGMBSE | CHAIN by base number (batch) |

### Printer Files Used

| File | Report |
|---|---|
| SST642RP | Age Group Distribution & Dropout by Course/Level (by school) -- records HDR, HDR2, HDR3, DET01, SCHTOT, FOOTER; 132 columns |
| SST642R2 | Age Group Distribution & Dropout by Course Base (by school) -- twin of report 1; 132 columns |

## 9. Security and Authorization

- No SGM580/GETUSR or other program-level authority call exists in the staged entry
  path (BR-001). Menu and object authority gate the module.
- The batch report program restricts output by the running user:
  - no store-access record (SCHUCT) = no data at all (footers only);
  - base-level access (SUSBSL 'A') = records limited to the user's base list (SCHCPD);
  - every record must pass the SGM527 school-authority check (BR-011).
- All data files are read-only for this module; the query result is a temporary
  file that is deleted when the job ends. No record is written, updated or deleted
  in any database file, so the module produces no audit trail of its own.

## 10. Error Messages

The selection screen (SST644) defines seven error messages (error table, source
lines 259-265; identical text to the S538 screen), shown in the screen's error line:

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

- **Staged SST642.RPG is truncated at the O-spec banner**: the staged file ends at
  line 633 on the O-spec banner line, so the actual WRITE statements (field
  positions, edit codes) are not in the staging capture. The report record layouts
  are recoverable from the staged PRTF definitions instead.
- **F-spec anomaly in SST642.RPG**: the MENUPRF file spec (line 13) and the SCHCPD
  file spec (line 16) appear masked/corrupted in the staged capture (the spec
  character is not in its normal column-6 position), yet the C-specs still chain
  both files (lines 136 and 197). Whether those files are opened by the compiled
  program is "Unable to determine from source code."
- **SENENR definition not staged**: the physical file definition (full field list,
  key) is not in the staging area; field behaviour is inferred from the OPNQRYF
  selection string, the RPG usage and the PRTF fields.
- **Re-search vs fixed query mismatch (BR-015)**: the per-course previous-month
  columns are computed by re-positioning the same queried data with a
  (month, status, school, age group, course) key list, while the batch query is
  fixed to the single report-month selection and keyed by
  school/base/course/level/type/status. Whether the PREV columns and the dropout
  percentages are populated in production is "Unable to determine from source
  code."
- **No count refresh in this job (BR-008)**: if the SEN505 refresh has not run for
  the month, the report reflects stale summary data; the job gives no warning.
- **User-store file (SCHUCT) and user-base file (SCHCPD) definitions not staged**:
  the meaning of the access-level marker and the base-list structure are inferred
  from usage only.
- **Unconditional school check (BR-011)**: since 22/02/2012 the SGM527 school
  check applies to every record for every user; the stale comment makes the
  current behaviour easy to misread.
- **Independent copy of the S538 selection screen**: SST644/SST644CL are copies of
  SST643/SST643CL (only name, title and timestamp stamps differ); a change to one
  pair does not automatically reach the other.

## 12. Considerations for Modernisation

- Move the OPNQRYF selection/key setup out of CL into a parameterised query or a
  single data-access layer shared with the S538 module (same month selection
  pattern, different status/age-group filter).
- Replace the per-record program call for school authorisation with a pre-fetched
  set of authorised schools for the running user (one lookup per job, not per
  record).
- Consolidate the near-identical screen programs of S538 and S539 (SST643/SST644)
  into one parameterised screen with the report type as a parameter.
- The 132-column, unlimited-page layout with manual header re-write on overflow
  maps directly to a modern paged report with automatic repeating headers.
- Deriving the previous month and the dropout percentages inside the report
  program (instead of in the query) could be moved into the query itself, making
  the comparison columns provably correct.
