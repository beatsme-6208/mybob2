# Gen Satellite Examiner/Royalty Dtl

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Gen Satellite Examiner/Royalty Dtl
module (menu S696: controller program SXM670CL, interactive program SXM670,
display file SXM670FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the selection screen that drives generation of the satellite
examiner and royalty detail. For a chosen exam code and exam period
(year-month), it lists the qualifying satellite exam batches. The user marks
each row for generation (X) or for inspection (I); the marked rows are then
handed, one by one, to the generation program SXM649 (source not staged).
The module itself only reads, validates and displays; it writes no business
file.

Source basis: staged members SXM670CL.CLP (22 lines), SXM670.RPG (352
lines), SXM670FM.DSPF (108 lines) in
01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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

The Gen Satellite Examiner/Royalty Dtl menu (S696) supports generation of the
examiner and royalty detail for satellite (franchise) school examinations.
From one screen the user can:

- search the exam to work on (Cmd 03, via a shared exam code search),
- key the exam period as a year-month (for example 201512),
- load the list of qualifying satellite exam batches for that exam and
  period (the list shows, per batch: selection mark, batch, school,
  examination, number of candidates, exam date),
- mark each listed batch for generation (X) or for inspection (I),
- inspect a batch's detail (I mark, via the detail program SXM591),
- generate the examiner/royalty detail for all X-marked batches (Cmd 07
  Accept, via the generation program SXM649),
- mark every loaded batch at once (Cmd 06 Select All), and
- return to the menu (Cmd 01).

| Program | Type | Purpose |
|---|---|---|
| SXM670CL | CL controller | Access check (SGM580, user group 'SCH', minimum level 1, program 'SXM670'); then runs SXM670 in the same job |
| SXM670 | Interactive RPG | The single screen: search, load, select, view, generate; delegates all writing to SXM649 |
| SXM670FM | Display file | The one screen (24 rows by 80 columns): header, exam code / period fields, a 12-row batch subfile, and the command legend |
| SXM505 | Exam code search | Invoked by Cmd 03 (source not staged: Unable to determine from source code) |
| SXM591 | Batch detail viewer | Invoked for each I-marked row (source not staged: Unable to determine from source code) |
| SXM649 | Generation program | Invoked for each X-marked row; the actual examiner/royalty writer (source not staged: Unable to determine from source code) |
| SGM525 / DAT506 | Date validators | Exam period format check and year-range check (Available) |
| DATE10 / DAT507 | Date utilities | System date with century; date format conversion (Available) |

The module performs no direct write to any database file: every business
file it opens is input-only. All examiner/royalty writing is delegated to
SXM649. There is no delete path on this screen and no batch job is
submitted; all work runs in the user's own job.

## 2. How to Access This Module

This module is offered as menu option "Gen Satellite Examiner/Royalty Dtl"
(S No 696; menu option number not confirmed from source). The controller
SXM670CL first runs the standard school-user authorization check (user group
'SCH', minimum access level 1, program name 'SXM670') and only then starts
the interactive program SXM670. An unauthorized user is never shown the
screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM670CL |

No parameters are passed from the controller to the interactive program;
the module is not scoped to any particular school or user beyond the entry
authorization.

## 3. User Stories

The seven user stories in the companion User Stories document are grouped
into five epics:

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the generation screen (standard entry access check) |
| Epic 2: Selection and Load | US-002, US-003, US-004 | Search an exam and load the batch list; reload with Cmd 02; mark all with Cmd 06 |
| Epic 3: View | US-005 | Inspect a batch's detail with the I mark |
| Epic 4: Generate | US-006 | Generate the examiner/royalty detail for the marked batches |
| Epic 5: Exit | US-007 | Returning to the menu |

## 4. Business Rules

### BR-001: Only authorized school users may enter the module

The controller runs the standard school-user authorization before the screen
is shown: user group 'SCH', minimum access level 1, program name
'SXM670' (SGM580). If the user is not authorized, the program ends before
anything is displayed. No further (record-level) access checks exist inside
the module: any authorized school user can work any satellite exam batch in
the files.

### BR-002: All work runs in the user's own interactive job

No batch job is submitted anywhere in the staged members (no job
submission, no job-queue notification). The screen, the validation, and the
generation calls all run synchronously in the user's own job.

### BR-003: The screen carries the current system date and time

At entry the system date (century inclusive) is retrieved through the
standard date utility and shown in the header; the current time is shown in
the header. A second, converted copy of the system date is computed at
start-up but never displayed or used (technical observation).

### BR-004: The batch list starts empty and is loaded on demand

The list (subfile) is empty when the screen first appears. It is (re)loaded
when the user searches an exam code (Cmd 03), presses Cmd 02 (F2) to
re-run the load, or completes a Cmd 07/Enter cycle in which rows were
generated (reload after generation). The load always re-filters by the
current exam number and the current exam period.

### BR-005: Cmd 01 (Return, F1) ends the module at any time

Cmd 01 ends the program immediately, at any point, without confirmation and
without writing any data.

### BR-006: Cmd 03 (Srch Exam, F3) chooses the exam through a search popup

Cmd 03 calls the shared exam code search program (SXM505, source not
staged). If the user cancels (a blank is returned), the exam name display
is cleared and the module returns to the start of the screen loop without
reloading the list (rows previously loaded remain visible, while the exam
code field is blank). If a code is returned, it is checked against the exam
code master; when it resolves, the exam number and exam name are loaded and
the list is reloaded, then the module returns to the start of the screen
loop. The search may be repeated; each returned code triggers a new load.
(See Known Gaps, row 2, on the master-lookup indicator polarity.)

### BR-007: Cmd 06 (Select All, F6) marks every loaded row X and immediately continues into the Accept path

Cmd 06 marks every row currently loaded in the list with X. The code then
falls directly into the same validation and generation sequence that Cmd 07
runs: the user has no chance to review or adjust the marks between the
marking and the generation, and if the validation fails the rows are
already marked X.

### BR-008: The exam code is mandatory and must exist in the exam code master

A blank exam code is rejected with error 1 "Exam Code must not be blanks."
A code that does not resolve in the exam code master (as gated by the
code's indicator blocks; see Known Gaps, row 2) is rejected with error 2
"Exam Code does not exist." A code that does resolve loads the exam number
and exam name into the search. While the error is shown, the exam code
field is highlighted (reverse input) and the cursor is placed on it.

### BR-009: The exam period is mandatory, must be a valid year-month, and must fall within the allowed year range

The exam period is keyed as a six-digit year-month (for example 201512; the
screen hint reads '( YYYYMM )'). A zero period is rejected with error 3
"Exam Period must not be blank." The period is converted to the first day
of that year-month; if the result is not a valid date (for example month 00
or 13), error 4 "Exam Period not valid." is raised (format check by SGM525,
which is staged). The year must also fall inside the system year range
maintained in the options table (read by the staged year-range check
DAT506); when that fails, the message shown is the one supplied by DAT506
itself ("Year MUST be within ... and ."), not error 4. While the error is
shown, the exam period field is highlighted and the cursor is placed on it.

### BR-010: Only satellite-school batches are listed

A list row can only come from an exam schedule header of the chosen exam
whose status is 'C' and whose exam-date year-month matches the keyed exam
period. A row is dropped when the school has a staging-table entry carrying
the school flag 'Y' (staging table TBLSTX, not staged; behaviour traced
from usage). All remaining schools are treated as satellite candidates:
the school is looked up in the satellite school master (SFCSTR, not
staged); the school identifier from that master is shown on the row, or the
row's school field stays blank when the school does not resolve.

### BR-011: A row is listed only if at least one valid examiner exists for it

The satellite examiner file is positioned by (school identifier, school,
batch) and scanned: if no examiner record with status 'V' is found, the row
is dropped. A row therefore represents a batch that already has at least
one valid examiner in place.

### BR-012: The candidate count on a row counts only complete candidates with complete applications; zero-count rows are not listed

For every exam schedule detail of the batch, the candidate is counted only
when the detail status is 'C' and the candidate's exam application (looked
up by application number in the exam application file) has status 'C'. Only
rows with a count greater than zero are placed in the list. If nothing
survives all the filters, Cmd 07 (or plain Enter) reports error 6 "No
Records available for select, please check."

### BR-013: Only X, I or blank are accepted in the selection column

Any other character keyed in a row's selection column raises error 5
"Please key in X=SELECT and I=VIEW Detail only." and highlights the
selection column (reverse input); the Accept cycle is aborted at that row.

### BR-014: Cmd 07 (Accept) and plain Enter run the same generation sequence; I rows are handled one at a time and abort the cycle

Rows are scanned in order. A row marked I first displays the batch detail
(program SXM591, source not staged), clears the I on that row, and returns
to the start of the screen loop; the remaining marked rows wait for the
next Accept. A row marked X is handed, in batch order, to the generation
program SXM649 (source not staged) with the school identifier, school,
examination, period and batch. After every X-marked row has been processed,
the list is reloaded with the same exam and period. Because the code does
not distinguish Cmd 07 from plain Enter, Cmd 02 or the unused Cmd 04 /
Cmd 05, pressing Enter with X-marked rows present also runs the generation
(see Known Gaps, row 5).

### BR-015: Accept is rejected when there is nothing to select

After a load, when the list contains no rows, Cmd 07 (or plain Enter)
raises error 6 (see BR-012).

### BR-016: The module writes no business file itself

Every business file is opened for input only. The only updates the module
performs are on its display file (the selection marks and the loaded
rows). All examiner/royalty writing happens inside SXM649: exactly what it
writes is "Unable to determine from source code." There is no delete path
on this screen.

### BR-017: Errors appear on one red line and clear at the next key press

The error text is shown on a single red line on the command panel. The
affected input field (exam code or exam period) is highlighted in reverse
and the cursor is placed on it. The highlight and the message clear as soon
as the user presses any further key.

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu S696] --> B[Controller SXM670CL]
    B --> C{SGM580 authorization OK}
    C -->|no| Z[End of program]
    C -->|yes| D[Screen shown: exam code, period, empty batch list]
    D --> E{User key}
    E -->|Cmd 01 F1| Z
    E -->|Cmd 03 F3| F[Exam code search popup SXM505]
    F -->|cancelled, blank| D
    F -->|code returned| G[Check exam code master, reload batch list]
    G --> D
    E -->|Cmd 02 F2| I[Reload batch list]
    I --> K[Validation chain]
    E -->|Cmd 06 F6| J[Mark all loaded rows X]
    J --> K
    E -->|Cmd 07 F7 or Enter| K
    K -->|exam code blank| E1[Error 1: exam code required]
    K -->|code not in master| E2[Error 2: exam code does not exist]
    K -->|period zero| E3[Error 3: exam period required]
    K -->|period invalid or year out of range| E4[Error 4 or year-range text]
    E1 --> D
    E2 --> D
    E3 --> D
    E4 --> D
    K -->|valid| L{List has rows}
    L -->|no| E6[Error 6: no records available]
    E6 --> D
    L -->|yes| M[Scan rows in order]
    M -->|invalid selection value| E5[Error 5: key X or I only]
    E5 --> D
    M -->|row marked I| N[Show batch detail SXM591, clear I]
    N --> D
    M -->|row marked X| O[Generate batch SXM649]
    O --> M
    M -->|all rows done| Q[Reload batch list]
    Q --> D
```

## 6. Validation Rules

| # | Rule | Checked when | Outcome on failure |
|---|---|---|---|
| 1 | Exam code must not be blank | Cmd 07 / Enter / Cmd 06 / Cmd 02 path | Error 1 "Exam Code must not be blanks."; exam code field highlighted; back to screen |
| 2 | Exam code must exist in the exam code master | same as 1 | Error 2 "Exam Code does not exist."; exam code field highlighted; back to screen |
| 3 | Exam period must not be zero | same as 1, after rule 2 passes | Error 3 "Exam Period must not be blank."; period field highlighted; back to screen |
| 4 | Exam period must be a valid year-month (first day of the month must be a real date) | same as 1, after rule 3 passes | Error 4 "Exam Period not valid."; period field highlighted; back to screen |
| 5 | Exam period year must be within the system year range (options table entries 9911 / 9912, via DAT506) | same as 1, after rule 4 passes | Error text supplied by DAT506 ("Year MUST be within ... and ."); period field highlighted; back to screen |
| 6 | Selection column must be X, I or blank | while scanning rows, after rules 1-5 pass | Error 5 "Please key in X=SELECT and I=VIEW Detail only."; selection column highlighted; cycle aborted |
| 7 | The loaded list must contain at least one row | before the row scan, after rules 1-5 pass | Error 6 "No Records available for select, please check."; back to screen |

Rules 1-5 are shared by every key press that reaches the Accept path
(Cmd 07, plain Enter, Cmd 02, and Cmd 06 after it has marked the rows);
Cmd 03 and Cmd 01 never run them.

## 7. Data Entities

Business data used by the module (all physical file definitions not staged;
fields as used by the program):

| Business Entity | Physical File | How the module uses it |
|---|---|---|
| Exam code master | SGMEXML1 (logical on the exam master) | Exam code, exam number and exam name lookups (Cmd 03 and validation) |
| Satellite exam schedule header | SXMSDHL2 (logical) | The rows being listed: exam, status, exam date, school, batch, examination |
| Satellite exam schedule detail | SXMSDD | Per-candidate rows of a batch; detail status and application number feed the candidate count |
| Satellite school master | SFCSTR | School identifier / school display for the row; satellite-school resolution |
| Staging flag table | TBLSTX | School flag that excludes flagged schools from the list |
| Exam application | SXMEAP | Application status of each counted candidate |
| Satellite examiner | SXMEPR | Examiner status 'V' gate per (school identifier, school, batch) |
| Screen control | MENUCTL | Header caption (control record 1) |
| Year range options | OPTIONX | From/to year for the period year-range check (used inside the staged DAT506) |

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SXM580 -> SXM670CL | called by controller | entry authorization (group SCH, level 1, program 'SXM670') |
| SXM505 | called by SXM670 (Cmd 03) | exam code search popup; returns the chosen exam code (source not staged) |
| SXM591 | called by SXM670 (I rows) | batch detail view; receives batch, period, exam code, school, candidate count (source not staged) |
| SXM649 | called by SXM670 (X rows) | the examiner/royalty generation; receives school identifier, school, examination, period, batch (source not staged) |
| DATE10 / DAT507 / SGM525 / DAT506 | called by SXM670 | date retrieval, conversion, and the two period validations (staged / available) |
| Downstream reports (S697 / S698) | consume generated data | The satellite exam fee collection report (SXM678) and the satellite examiner payment reports (SXM669), both staged in the same batch, read the examiner royalty detail file SXMEPRL1. SXM649 is the generator invoked by this module; exactly which file(s) SXM649 writes is "Unable to determine from source code", but the sibling reports confirm the examiner/royalty detail data this module triggers is the data they list. |

## 9. Security and Authorization

- Entry gate: SGM580 called by SXM670CL with user group 'SCH', minimum
  access level 1, and program name exactly 'SXM670' (the controller's own
  program name; no cross-named program, unlike the SGM664CL precedent).
- The signed-on user profile is read by the controller (RTVUSRPRF) and only
  the internal user number and access level come back from SGM580; the
  interactive program receives no parameters at all.
- No record-level authorization: any authorized school user can select and
  generate any satellite batch in the files.
- No batch or job-queue security surface: everything runs in the user's
  interactive job.

## 10. Error Messages

| # | Message (verbatim, 15-char fixed format) | Raised by |
|---|---|---|
| 1 | Exam Code must not be blanks. | blank exam code on the Accept path |
| 2 | Exam Code does not exist. | exam code master lookup miss (see Known Gaps, row 2) |
| 3 | Exam Period must not be blank. | zero exam period |
| 4 | Exam Period not valid. | invalid year-month (SGM525 format failure) |
| 5 | Please key in X=SELECT and I=VIEW Detail only. | invalid selection-column value |
| 6 | No Records available for select, please check. | empty list on the Accept path |

In addition, the year-range failure does not use one of these six texts:
the staged DAT506 writes its own message ("Year MUST be within ... and .",
with the from/to years from the options table) into the same error line.

All messages appear on the single red error line (command panel row 21);
the related input field is highlighted until the next key press.

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Impact |
|---|---|---|
| 1 | Generation engine not staged | SXM649 (what actually writes the examiner/royalty detail), SXM591 (batch detail view) and SXM505 (exam search) have no staged source: the writes performed, their own validations, and their screens are "Unable to determine from source code." |
| 2 | Master-lookup indicator polarity is the reverse of standard IBM i semantics | In this program, and in the whole staged exam family (SXM590, SXM595, SXM599, SXM632, SXM650, SXM678, SXM669, SFC734, SFC802, SFC805, SST591, SST593, SST957, SST959, SXM504, SXM514, SXM538, SXM544, SXM559, SXM561, SXM574, SXM623), the master record is copied inside the block gated on the NEGATED chain indicator, and the "does not exist" error inside the block gated on the positive indicator. Standard IBM i chain semantics set the indicator ON when the record IS found, so the coded polarity is inverted family-wide (a systemic convention or a systemic defect). Which outcome the production system actually produces: Unable to determine from source code. |
| 3 | No subfile capacity guard and no browse | The list loader writes rows without limiting them to the 12-row page, and the scroll keys are not wired to move the page (F11 / F12 do not browse the list). Rows beyond the first 12 are not reachable from the screen, and a large exam/period could overflow the display structure at run time. |
| 4 | No Accept gating | The generation of X-marked rows is reached by plain Enter, Cmd 02 and the unused Cmd 04 / Cmd 05 as well as Cmd 07; the "Cmd 07 = Accept" legend is cosmetic. A casual Enter with X marks present generates data. |
| 5 | Cmd 06 marks and generates in one step | Select All leaves no review pause; a failed validation still leaves all rows marked X. |
| 6 | Stale list after a cancelled search | Cancelling the Cmd 03 search blanks the exam code but keeps the previously loaded rows on screen; the user must re-key and re-validate before anything else works. |
| 7 | Status code meanings inferred | The 'C' / 'V' status values are taken from usage; the code tables (staging table flag, statuses) are not staged, so their full value sets are "Unable to determine from source code." |
| 8 | Business file layouts not staged | SXMSDHL2 / SXMSDD / SGMEXML1 / SFCSTR / TBLSTX / SXMEAP / SXMEPR definitions are not staged; field lengths and key structures are inferred from usage (see ERD and FS section 12.4). |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM649, SXM591 and SXM505** so the end-to-end
   generation, inspection and search behaviour, including all validation
   and the exact written files, is known and documented.
2. **Standardize the chain found/not-found polarity** across the exam
   family (or document it as an intentional convention with a runtime
   proof) so the exam-code validation cannot be misread.
3. **Add real subfile paging (F11/F12) and a capacity guard**, or move the
   row load and the generation loop to a batch engine with progress
   reporting.
4. **Gate generation on the Cmd 07 command key** and add a confirmation
   step before generating many batches; make Cmd 06 mark-only.
5. **Document the reference data**: staging-table flag values, the
   schedule / application / examiner status codes, and the options-table
   year-range entries (9911 / 9912).
6. **Remove the dead surfaces**: unused command codes 04/05, the unused
   second system-date copy, and the unused table key set (technical
   observations in the Functional Specification).

---

*Document standard: Business View v2 | Source session: December 2026*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl\SXM670FM.DSPF*
