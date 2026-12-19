# Course Income Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Course Income Listing** module
(SPM806CL / SPM806 / SPM806FM, with batch companion SPM807JQ / SPM807), module S517. It is
written for business users, auditors and analysts. All statements are traceable to the staged
source files listed in section 8. The module lets a school finance user select a report
format, schools and course bases, and a report date range, then submits (or schedules) a
batch job that builds a school course-income workfile and prints one of five report formats.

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

Course Income Listing produces course-income reports from the school audit (transaction)
log. The interactive program (SPM806) is a selection screen only: the user chooses one or
more of five report formats, optionally restricts the schools (single or multi-select) and
course bases (single or multi-select), and enters a report date From/To range plus an
optional "run at" date/time. On accept the controller (SPM806CL) submits a batch job
(SPM807JQ) to a job queue. That job opens the school audit file with an OPNQRYF selection
(date window, centre indicator = 1), calls SPM807 to build the school course-income workfile
(WRKSCH), then prints the requested report formats. The individual report writers
(SPM808/809/810/811 for formats 1-4 and SPM086/SPM087 for format 5) are not staged.

Source: SPM806CL.CLP full text; SPM806.RPG header; SPM807JQ.CLP lines 82-169; SPM807.RPG
header.

## 2. How to Access This Module

- From the finance/payroll menu via SPM806CL, which creates per-user workfile members
  (WRKDP, WRKDLC), calls SPM806, and -- on accept -- resolves the output job queue from
  option 8228 (MENU16) and submits job CI_RPT running SPM807JQ.
- Screen 1 (SPM806FM) "Course Income Reports" offers: School (single, or Cmd 02 multi),
  Course Base / Sub-Base / Category / Sub-Category (single, or Cmd 04 multi), five report
  checkboxes (1 Details By Sch/Base/Course/Course Unit, 2 Summary By Sch/Base/Sub-Base/Course,
  3 Summary By Base/Sub-Base/Course, 4 Summary By Base/Sub-Base, 5 Summary By Base/Course/
  School), Date From/To (DD/MM/YYYY), Run at Date, Run at Time, and
  "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 04 = Multi Base", "Cmd 07 = Accept
  Selections".

Source: SPM806CL.CLP lines 46-101; SPM806FM.DSPF SCRN1; SPM806.RPG TTL/DSC/ERR text.

## 3. User Stories

- US-001: Select which course income report formats to run
- US-002: Restrict the reports to particular schools
- US-003: Restrict the reports to particular course bases
- US-004: Set the report date range and the run-at date/time
- US-005: Be limited to schools and course bases I am authorised for
- US-006: Have the job run in batch (or scheduled) and be notified when it is queued

See `SPM806-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: The controller performs no explicit authority check
SPM806CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM806CL.CLP full text (no CALL SGM580 / GETUSR; PGM body lines 15-107).

### BR-002: Per-user workfiles isolate concurrent runs
The controller generates a unique member name (MBRGET), adds members WRKDP (course-base
selection) and WRKDLC (school selection) to the workfiles and overrides them for the
interactive program. On cancel the two members are deleted (ZAPMBR) before file overrides
are released.
Source: SPM806CL.CLP lines 46-50, 60-62, 105-107.

### BR-003: At least one report format must be selected
If none of the five report checkboxes (Report 1 to 5) is marked 'X', error 10 "At least one
report must be selected." is raised and the selection fields are re-highlighted.
Source: SPM806.RPG lines 266-280; ERR line 10.

### BR-004: Report Date From/To replaced the old Report Year/Month
From 18 Oct 2018 the selection is a report date From and To (DD/MM/YYYY, 8 numeric). The
entire legacy "Report YM" (YYYYMM) parameter path is commented out in the CLP and RPG; the
batch job now receives the From/To dates and derives the day window from them.
Source: SPM806CL.CLP lines 52-57 (commented PARM list), 87-101; SPM806.RPG lines 122-160
(comments); header 181011 note.

### BR-005: Report-date validation is currently disabled
The validations for report date From/To -- not blank (errors 16/18), DD/MM/YYYY format
(17/19), From <= To (20), To <= system date (22) and the 12-month window (21) -- are all
commented out (181011 change, with the To<=System-Date check removed on 251011). No active
format or range validation is applied to the report dates before the job is submitted.
Source: SPM806.RPG lines 168-261 (all bodies commented with the `|` marker); header
181011 / 251011 notes.

### BR-006: School selection is single or multi
Cmd 02 opens the multi-school selector (SST632). If it returns 'Y' (one or many schools
selected) the School field is write-protected and shows "Multi-selected". Otherwise the
single school number is editable and "Blank = all authorised schools" is shown. On accept,
if a school number was entered it is written to WRKDLC and the multi-school flag MTRNUM is
set to 'Y'; if no school number was entered MTRNUM is 'N'. (The original code that expanded
"all schools" by reading the TBLSTR table here is commented out; the expansion now happens
in the batch builder, see BR-011.)
Source: SPM806.RPG lines 83-97 (Cmd 02), 408-441 (WRTDTA), 421-439 (commented TBLSTR
expansion).

### BR-007: A single school must exist and be authorised for the user
The entered school number must exist in the school list (TBLSTR) -- otherwise error 01
"School selected does not exist.". The user's access to that school is checked by SGM527
(user + school, returns Y/N); a 'N' result raises error 11 "You are not authorised to access
this school.". (An earlier check chaining the user-school authority file SCHUAL was replaced
by SGM527 on 19 Oct 2011 and is commented out.)
Source: SPM806.RPG CHKSTR lines 496-530; ERR lines 01, 11.

### BR-008: Course-base selection is single or multi, and the entered base must exist
Cmd 04 opens the multi-base selector (SGM639). If it returns 'Y' the base fields are
write-protected and show "Multi-selected"; otherwise "Blank = all" and the individual
Base/Sub-Base/Category/Sub-Category fields are editable. The multi-base result is copied
into the MCRSCD flag. The entered base hierarchy is validated against the course-base file
(SGMBSE) at the deepest level entered (sub-category, else category, else sub-base, else
base); a miss raises error 12 "Base/Sub-base/Categ/Sub-Categ selected don't exist.".
Source: SPM806.RPG lines 99-118 (Cmd 04), CHKCRS lines 534-582; ERR line 12.

### BR-009: Users are limited to course bases assigned to them
When a base number is entered, the program checks: (a) the user exists in the user
preference file -- else error 13 "Please contact Data Admin to update your User Profile.";
(b) the user has a course-assignment record (SCHUCT) -- else error 14 "You are not
authorised to access any course base."; (c) if that assignment's scope is 'A' (all) the
check passes, otherwise a base-specific permission record (SCHCPD) must exist for the user
and the entered base -- else error 15 "You are not allowed to access to this course base.".
Source: SPM806.RPG CHKCRS lines 585-619; ERR lines 13-15.

### BR-010: Accepted selections are written to the per-user workfiles
On accept, unless the multi-select write-protect is on, the single school (if any) is
written to WRKDLC and the single base/sub-base/category/sub-category key (if any) is
written to WRKDP, and the corresponding MTRNUM / MCRSCD flags are set to 'Y'. Multi-select
results are already held in the workfiles by the selector.
Source: SPM806.RPG WRTDTA lines 408-492.

### BR-011: The batch builder expands "all" selections to the user's authorised scope
In SPM807, if no school was selected (MTRNUM = 'N') it reads every school from the school
list (TBLSTR) and writes to WRKDLC only those for which SGM527 returns 'Y' (user authorised).
If no base was selected (MCRSCD = 'N') it reads the user's course assignment (SCHUCT); if
the scope is 'A' or 'S' it walks the course-base file (SGMBSE) for major bases and, when the
scope is 'S', keeps only bases with a SCHCPD permission record, writing each to WRKDP.
Source: SPM807.RPG lines 132-153 (schools), 159-185 (bases).

### BR-012: GL mapping for course income is loaded from the GL tables
SPM807 reads the school GL relationship file (SCHGLR); for records where the course or the
detail code is 601 it resolves the base via SGMBSEL1 and, if that base is within the
selected scope (present in WRKDP), loads an array of (charge, base, GL number, GL store)
quadruples from the GL number master (SGMMSH). A GL store number, when non-zero, is carried
along so it can replace the physical location for printing (added 11 Sep 2009).
Source: SPM807.RPG lines 187-223; header 110909 note; E-spec arrays lines 62-69.

### BR-013: The transaction-type filter in the main workfile loop is commented out
The original filter that limited the school-audit read to specific course-income
transaction types (01/09/10/21/31/35/40 and later 53, with a SCHGLI lookup) is fully
commented out (14 May 2009). As staged, the main loop writes a workfile record for every
school-audit record that also passes the school, course-item, course-category and
base-scope lookups -- no transaction-type restriction remains on the main path.
Source: SPM807.RPG lines 225-271 (comment block lines 227-242; active lookups 243-271).

### BR-014: Misc-income course income is reported under a fixed misc sub-base
Where GL mapping records were loaded (array non-empty) and the audit transaction type is a
misc-income type (04, 24, 44 or 64), an additional workfile record is written for each
matched mapping entry with sub-base forced to 2 and category forced to 999, and the
reference set to the mapped GL number (or GL store). The header comment notes that public
school fees (misc income) use sub-base 2.
Source: SPM807.RPG lines 275-305; header note lines 39-41; header 110909 (txn 64).

### BR-015: A workfile record is written only if school, item, category and base all resolve
For each audit record: the location must be in WRKDLC (else skip), the item must exist in
the course-unit file (SGMCCU, else skip), its category must exist in the course-category
file (SGMCCT, else skip), and the base/sub-base/category/sub-category key must be found in
WRKDP at base level then successively deeper (else skip). On a full match the reference is
set to the user's base name and WRKSCH is written.
Source: SPM807.RPG lines 243-271.

### BR-016: The report date range is applied to the school audit read
SPM807JQ converts the From/To dates (YYYYMMDD) to a day window (MMDD from minus year) and
opens SCHAUD via OPNQRYF with the selection "centre indicator = 1 AND transaction date
>= From AND transaction date <= To", then clears and rebuilds WRKSCH.
Source: SPM807JQ.CLP lines 55-89.

### BR-017: Five report formats are produced by dedicated writers
If Report 1 is selected, WRKSCH is re-keyed on (location, base, reference, item) and SPM808
is called; Report 2 keys on (location, base, sub-base, category, sub-category, reference,
item) and calls SPM809; Report 3 keys on (base, sub-base, category, sub-category, reference,
item) and calls SPM810; Report 4 keys on (base, sub-base) and calls SPM811. Report 5
(Base/Course/School, added 16 Aug 2011 at AFD request) is produced in two passes: a
location-keyed extraction feeding SPM087, then a full-key extraction with the printer file
SPM086R2/SPM086RP overridden to 240 lines, 15 CPI, feeding SPM086. The writers themselves
are not staged, so their printed layouts are "Unable to determine from source code.".
Source: SPM807JQ.CLP lines 91-169.

### BR-018: The job is submitted to a configurable job queue, optionally scheduled
After accept the controller reads option 8228 from MENU16 to get the output job queue. If a
run-at date was entered the job CI_RPT is submitted with SCDDATE/SCDTIME (scheduled);
otherwise it is submitted immediately. MSGJOBQ is called with the job name 'CI_RPT' to
notify. The run-at date/time is validated in SPM806 (see section 6).
Source: SPM806CL.CLP lines 66-103; SPM806.RPG schedule-validation block lines 281-392.

### BR-019: The batch job cleans up its workfile members
At the end of SPM807JQ the generated members of WRKDP, WRKDLC, WRKBSE and WRKSCH are
deleted (ZAPMBR) and all file overrides are released.
Source: SPM807JQ.CLP lines 171-175.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM806CL] --> B[Create per-user WRKDP and WRKDLC members]
    B --> C[Show selection screen SPM806]
    C --> D{Command key}
    D -- Cmd01 Return --> E[Set cancel code]
    E --> F[Delete WRKDP and WRKDLC members]
    F --> Z[End]
    D -- Cmd02 Multi School --> G[SST632 multi-school select]
    D -- Cmd04 Multi Base --> H[SGM639 multi-base select]
    G --> C
    H --> C
    D -- Enter --> I[Validate school, base, reports, dates]
    I -- error --> J[Show error, re-highlight]
    J --> C
    I -- ok --> K{Cmd07 Accept}
    K -- no --> C
    K -- yes --> L[Write selections to WRKDP and WRKDLC]
    L --> M[Resolve job queue option 8228]
    M --> N{Run-at date set}
    N -- yes --> O[Submit CI_RPT scheduled]
    N -- no --> P[Submit CI_RPT immediately]
    O --> Q[MSGJOBQ notify CI_RPT]
    P --> Q
    Q --> R[Batch: OPNQRYF SCHAUD date window]
    R --> S[SPM807 build WRKSCH workfile]
    S --> T{Which reports selected}
    T -- R1 --> U[SPM808]
    T -- R2 --> V[SPM809]
    T -- R3 --> W[SPM810]
    T -- R4 --> X[SPM811]
    T -- R5 --> Y[SPM087 then SPM086]
    U --> Gg[Clean up workfile members]
    V --> Gg
    W --> Gg
    X --> Gg
    Y --> Gg
    Gg --> Z
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Reports 1-5 | At least one must be 'X' | 10 |
| School (single) | Must exist in TBLSTR | 01 |
| School (single) | SGM527 must return 'Y' for user+school | 11 |
| Course base hierarchy | Deepest entered level must exist in SGMBSE | 12 |
| User profile | Must exist in MENUPRF when a base is entered | 13 |
| Course assignment | User must have a SCHUCT record | 14 |
| Base permission | Scope 'A' passes; else SCHCPD record for user+base | 15 |
| Report date From/To | Not blank / format / From<=To / To<=system / 12-month window | **all commented out -- no active validation (see BR-005)** |
| Run at Date | Valid date, year in range, <= current date | 03 / 04 |
| Run at Time | Only 0 when date blank; 0..235959; min/sec <= 59; future if today | 05 / 06 |

## 7. Data Entities

- **School Audit Log** (SCHAUD) -- the source of course-income transactions; read (via
  OPNQRYF) in the batch job.
- **School List** (TBLSTR) -- all schools; used for the single-school existence check and
  the batch "all schools" expansion.
- **Course Base** (SGMBSE) -- base / sub-base / category / sub-category hierarchy;
  existence and scope checks.
- **School GL Relationship** (SCHGLR) -- GL mapping source (course/detail code 601).
- **GL Number Master** (SGMMSH) -- GL number to charge/base mapping.
- **Course Unit** (SGMCCU) -- course items; lookup for workfile writes.
- **Course Category** (SGMCCT) -- course category lookup.
- **User Preference** (MENUPRF), **User Course Assignment** (SCHUCT), **User Base
  Permission** (SCHCPD), **User School Authority** (SCHUAL, now unused -- commented).
- **Workfiles** (WRKDP, WRKDLC, WRKSCH, WRKBSE) -- per-user / per-run working files.
- **Menu Control** (MENUCTL) -- read at start.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET / ADDMBR / ZAPMBR | Unique member name / add / delete workfile members | Not found (staging note: batch-print CLP utilities) |
| MENU16 | Option 8228 -> output job queue | Available (CTLSRC) |
| MSGJOBQ | Notify job queued | Available (CTLSRC) |
| SST632 | Cmd 02 multi-school selector | Not found |
| SGM639 | Cmd 04 multi-base selector | Not found |
| SGM527 | User+school authority (Y/N) | Not found |
| SGM525 / DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date conversion / validation | Available (CTLSRC) |
| IDATE | Validate run-at date | Not found |
| SPM807 | Build WRKSCH workfile | Available (companion, staged) |
| SPM808 / SPM809 / SPM810 / SPM811 | Report writers 1-4 | Not found |
| SPM087 / SPM086 | Report writer 5 (two passes) | Not found |

### Database Files Used

| File | Access |
|---|---|
| SCHAUD | Read (OPNQRYF, batch) |
| TBLSTR, SGMBSE, SGMMSH, SCHGLR, SGMCCU, SGMCCT | Read (key) |
| MENUPRF, SCHUCT, SCHCPD, MENUCTL | Read |
| WRKDP, WRKDLC, WRKSCH, WRKBSE | Update (workfiles) |
| SCHGLI, SGMBSEL1 | Read (SGMBSEL1 key; SCHGLI read in SPM807 file table) |

## 9. Security and Authorization

- No CLP-level auth call (no SGM580 / GETUSR) in SPM806CL; access is enforced by the
  calling menu and IBM i object authority.
- Runtime restrictions: single-school check via SGM527 (BR-007); course-base scope via
  MENUPRF + SCHUCT + SCHCPD (BR-009); batch "all" expansion limited to user-authorised
  schools and bases (BR-011).

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | School selected does not exist. |
| 02 | Course Code selected does not exist. |
| 03 | Invalid Run at Date entered. |
| 04 | Run at Date cannot be before Current Date. |
| 05 | Run at Time can only be 0 if the Run at Date is blank. |
| 06 | Invalid Run at Time entered. |
| 07 | Report month must not be blank ! |
| 08 | Report month must be in YYYYMM format. |
| 09 | Report month must be <= system month. |
| 10 | At least one report must be selected. |
| 11 | You are not authorised to access this school. |
| 12 | Base/Sub-base/Categ/Sub-Categ selected don't exist. |
| 13 | Please contact Data Admin to update your User Profile. |
| 14 | You are not authorised to access any course base. |
| 15 | You are not allowed to access to this course base. |
| 16 | Date from must not be blank. |
| 17 | Date from must be in DD/MM/YYYY format. |
| 18 | Date to must not be blank. |
| 19 | Date to must be in DD/MM/YYYY format. |
| 20 | Date from must be <= date to. |
| 21 | Months different can not be greater than 12 months. |
| 22 | Date to must be <= system date. |

## 11. Known Gaps and Business Risks

- **Report writers not staged**: SPM808/809/810/811/086/087 are absent from staging; their
  printed layouts, totals logic and heading details are "Unable to determine from source
  code.".
- **Report-date validation disabled**: with the From/To validations commented out (BR-005),
  a mistyped or future report date is not caught before the job is submitted. This is a
  data-quality / performance risk.
- **Transaction-type filter commented out** (BR-013): the main workfile path no longer
  restricts to the original course-income transaction types; the behavioural boundary of
  what counts as "course income" on reports 1-4 is "Unable to determine from source
  code." beyond the school/item/category/base lookups that remain.
- The multi-selectors SST632 and SGM639, and the authority program SGM527, are not staged;
  their exact selection behaviour is undocumented beyond their call parameters.

## 12. Considerations for Modernisation

- Re-enable or reimplement report-date From/To validation (format, range, 12-month window).
- Clarify and document the intended transaction-type boundary for course income now that
  the hard-coded filter is commented out.
- Stage and document the six report writers (SPM808-811, SPM086, SPM087) to complete the
  module's end-to-end behaviour.
- Replace the per-user workfile-member pattern with a transaction-scoped or token-based
  mechanism to reduce reliance on ADDMBR/ZAPMBR cleanup.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View wiki from staged sources (S517) |
