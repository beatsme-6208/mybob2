# Gen YMS Examiner Royalty Details
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Gen YMS Examiner Royalty Details**
module (SXM650CL / SXM650 / SXM650FM), module S480. It is written for business users,
auditors and analysts. All statements are traceable to the staged source files listed in
section 8.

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

Gen YMS Examiner Royalty Details (created 08 Oct 2015 by TAYLH, "Yamaha Req: Examiner
Payment/Royalty Generation") lets an examination administration user generate examiner
payment/royalty records for completed exam schedule batches. The user enters an Exam Code
and an Exam Period (YYYYMM); the program builds a subfile of schedule batches for that exam
code and period, restricted to: completed schedule headers (status 'C'), header date month
matching the period, schools present in the YMS school table, and -- where the school's
active-school flag is 'Y' -- schools the signed-on user is authorised to access. Each batch
row shows the batch number, school centre short name, exam date and the number of completed
candidates. The user marks rows with 'X' to select (Cmd 06 selects all), or 'I' to view a
batch's detail, then Cmd 07 (Accept) calls the royalty generation program SXM649 once per
selected batch. This program itself writes no database records.

Source: SXM650.RPG header (lines 1-6); program logic lines 38-353; SXM650FM.DSPF.

## 2. How to Access This Module

- From the examination menu via SXM650CL, which authenticates through SGM580 (school-user
  check, minimum level 1, program name 'SXM650') and then starts SXM650 (no parameters --
  the program reads the signed-on user id from the job's system data structure).
- Screen SXM650FM ("Examiner Payment/Royalty Generation") offers: Exam Code input, Exam
  Period (YYYYMM) input, exam name display, a selection subfile (Sel / Batch / School /
  Examination date / Number Of Candidates), and the command keys "Cmd 01 = Return",
  "Cmd 03 = Srch Exam", "Cmd 06 = Select All", "Cmd 07 = Accept", plus the hints "Select
  with an 'X'" and "View Detail = 'I'".

Source: SXM650CL.CLP lines 16-21; SXM650FM.DSPF SCRN1/SCRN3.

## 3. User Stories

- US-001: Build the royalty selection list for an exam code and period
- US-002: Select batches and generate examiner royalty
- US-003: View a batch's detail from the selection list
- US-004: Be limited by school-user and school access authority

See `SXM650-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM650CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM650', and ends unless the cancel code is 'OK'.
Source: SXM650CL.CLP lines 16-19.

### BR-002: The signed-on user is resolved to a user number
At start-up the program reads the signed-on user id from the job (SDS), chains the Menu User
Profile file (MENUPRF) and loads the user number (MENUSR); if no profile record exists the
user number is set to zero. This number is used for the per-school access checks below.
Source: SXM650.RPG lines 24-25, 44-46 (26098 amendment).

### BR-003: Exam Code and Exam Period are mandatory and validated
On Enter the Exam Code must not be blank (error 01 "Exam Code must not be blanks.") and must
exist in the exam master (error 02 "Exam Code does not exist."); the Exam Period must not be
blank (error 03 "Exam Period must not be blank."), must build a valid date (checked by SGM525,
error 04 "Exam Period not valid. !") and must be inside the allowed year range (checked by
DAT506, which supplies its own error text).
Source: SXM650.RPG lines 115-174; ERR lines 359-364.

### BR-004: The selection list is built from completed schedule headers
For the entered exam code, the program reads the exam schedule header file (keyed by exam
number) and keeps only headers whose status (SXSSTS) is 'C' (completed/confirmed) and whose
schedule date month (first 6 characters of SXSDTE, YYYYMM) equals the entered Exam Period.
Source: SXM650.RPG subroutine LDSFLE lines 266-277.

### BR-005: Only YMS schools the user may access are listed
A header's school (SXSSTR) must exist in the YMS school table (TBLSTX); schools absent from
that table are skipped ("only select YMS schools"). Where the school's active-school flag
(STBSCI) is 'Y', the program calls SGM527 (school access authority check) with the user
number and the school number; a result other than 'Y' skips the batch. The school centre
short name (STSHRT from the school table TBLSTR) is shown; a school absent from TBLSTR
leaves the centre column blank.
Source: SXM650.RPG lines 279-300 (26098 amendment); README entry for SST632 (TBLSTX active-
school flag + SGM527 auth pattern).

### BR-006: A batch needs exam-result records and completed candidates to be listed
For each qualifying header the program reads the exam result file (SXMEPR, keyed by facility
id + school + batch): if any result record has a status other than 'V', the header is
skipped. It then counts the batch's schedule details (SXMSDD) whose status (SXDSTS) is 'C'
and whose application (SXMEAP, keyed by the detail's application number) has status
(SXESTS) 'C'; only batches with a count greater than zero appear in the subfile.
Source: SXM650.RPG lines 302-347.

### BR-007: Row selection codes
Each subfile row's Sel field accepts 'X' (select for royalty generation) or 'I' (view detail
only); any other non-blank value raises error 05 "Please key in X=SELECT and I=VIEW Detail
only." (indicator 23 highlights the Sel column). Cmd 06 (Select All) marks every loaded row
with 'X'. A row marked 'I' on Enter calls SXM671 with the row's batch number (detail view)
and redisplays.
Source: SXM650.RPG lines 103-111, 195-215; ERR line 363.

### BR-008: Cmd 07 generates royalty per selected batch
When Cmd 07 (Accept) is pressed the program loops over the loaded subfile rows and, for each
row marked 'X', calls SXM649 with the facility id, school number, examiner number (SXEXMN),
exam period and batch number -- SXM649 performs the actual examiner payment/royalty
generation. The list is then rebuilt and redisplayed.
Source: SXM650.RPG lines 220-236.

### BR-009: Empty selection list
If the subfile holds no rows when Enter is pressed, error 06 "No Records available for
select, please check." is raised and the screen redisplays.
Source: SXM650.RPG lines 187-190; ERR line 364.

### BR-010: This program writes no records
SXM650 only reads MENUCTL, MENUPRF, SXMSDHL2, SXMSDD, GMEXML1, TBLSTR, TBLSTX, SXMEAP and
SXMEPR; all royalty/payment generation is delegated to SXM649 (not staged).
Source: SXM650.RPG file table lines 7-17; no UPDATE/WRITE database operations in the
C-specs.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM650CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Resolve user number from MENUPRF]
    C --> D[Show selection screen]
    D --> E{Command key}
    E -- Cmd01 --> Z
    E -- Cmd03 --> F[Search exam code via SXM505]
    F --> G{Exam code found}
    G -- yes --> H[Load exam number and name, rebuild list]
    G -- blank or no --> D
    H --> D
    E -- Cmd06 --> I[Mark all loaded rows with X]
    I --> D
    E -- Enter --> J{Exam code and period valid}
    J -- invalid --> K[Error 01 to 04]
    K --> D
    J -- empty list --> L[Error 06 no records]
    L --> D
    J -- ok --> M{Row selection codes}
    M -- invalid code --> N[Error 05 select or I only]
    N --> D
    M -- row marked I --> O[Call SXM671 view batch detail]
    O --> D
    M -- ok --> P{Cmd07 pressed}
    P -- no --> D
    P -- yes --> Q[For each row marked X call SXM649 royalty generation]
    Q --> R[Rebuild list and clear selections]
    R --> D
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Exam Code | Mandatory; must exist in the exam master (GMEXML1) | 01 / 02 |
| Exam Period | Mandatory; must build a valid date (SGM525); must be within the allowed year range (DAT506) | 03 / 04 / DAT506 text |
| Sel column per row | Blank, 'X' or 'I' only | 05 |
| Selection list | Must hold at least one row | 06 |

## 7. Data Entities

- **Exam Master** (GMEXML1) -- exam code/number and name; read for validation and display.
- **Exam Schedule Header** (SXMSDHL2) -- the batch headers selected for the royalty list
  (status, date, school, batch number, examiner number).
- **Exam Result** (SXMEPR) -- per-batch result records; status 'V' required.
- **Exam Schedule Detail** (SXMSDD) -- per-batch candidate details; status 'C'.
- **Exam Application** (SXMEAP) -- application status 'C' required for a candidate to count.
- **School** (TBLSTR / TBLSTX) -- centre short name; YMS school registration and active-
  school flag.
- **Menu User Profile** (MENUPRF) -- signed-on user id to user number.
- **Examiner Royalty Record** -- written by SXM649 (not staged); no direct access here.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DATE10 / DAT507 / DAT506 | Dates, conversions, year-range check | Available (CTLSRC / _SUBPROGRAMS) |
| SXM505 | Cmd 03 exam code search | Not found |
| SGM525 | Exam period date validity check | Available (_SUBPROGRAMS) |
| SGM527 | School access authority check | Available (_SUBPROGRAMS) |
| SXM671 | Row detail view ('I' rows) | Not found |
| SXM649 | Examiner payment/royalty generation per selected batch | Not found |

### Database Files Used

| File | Access |
|---|---|
| MENUCTL, MENUPRF, GMEXML1, SXMSDHL2, SXMEPR, SXMSDD, SXMEAP, TBLSTR, TBLSTX | Read |

No file is written by this program.

## 9. Security and Authorization

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'SXM650'; exit unless CANCOD = 'OK'.
- Per-batch: schools flagged STBSCI = 'Y' in TBLSTX require an SGM527 school access check
  for the signed-on user (user number resolved from MENUPRF by user id).
- The actual royalty writes happen in SXM649, whose authority behaviour cannot be examined
  (not staged).

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Exam Code must not be blanks. |
| 02 | Exam Code does not exist. |
| 03 | Exam Period must not be blank. |
| 04 | Exam Period not valid.              ! |
| 05 | Please key in X=SELECT and I=VIEW Detail only. |
| 06 | No Records available for select, please check. |

## 11. Known Gaps and Business Risks

- **SXM649, SXM671 and SXM505 are not staged** (no folder, no _SUBPROGRAMS entries, no
  README entries). The royalty generation, the row detail view and the exam code search are
  "Unable to determine from source code." beyond their call parameters.
- **Cmd 03 miss keeps stale values**: when the searched exam code does not exist in the exam
  master, the program neither errors nor clears -- it reloads the subfile with the previous
  exam number/name (lines 92-99). Documented verbatim; flagged for review.
- **SXMEPR status loop**: a header is skipped only if a result record with a status other
  than 'V' is encountered; an empty result group lets the header proceed (lines 302-309).
  Documented verbatim; flagged for review.
- Function keys CF04 / CF05 are defined on the screen but have no handling in the program.
- The "26098" amendment markers (MENUPRF user resolution and the SGM527 access-check block)
  have no explanatory header comment.
- Physical definitions of the SX*/GM*/TBL* files are not staged; field meanings are inferred
  from usage.

## 12. Considerations for Modernisation

- Document SXM649 / SXM671 / SXM505 before any migration; SXM649 owns the royalty writes.
- Clarify the intended SXMEPR 'V' status rule and the Cmd 03 miss behaviour.
- Remove or implement the unused CF04 / CF05 keys.