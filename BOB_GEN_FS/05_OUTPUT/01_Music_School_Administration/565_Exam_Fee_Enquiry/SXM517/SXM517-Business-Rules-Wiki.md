# Examination Fee Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** Examination Fee Enquiry (SXM517CL / SXM517, menu S565)
> **Type:** Read-only enquiry (subfile)
> **Source libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC

---

## Table of Contents

1. System Overview
2. How to Access
3. User Stories (titles)
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security
10. Error Messages
11. Known Gaps
12. Modernisation Notes

---

## 1. System Overview

The Examination Fee Enquiry module lets an Education user look up the
examination fee records (per exam grade) and see, for each record, the exam
description, the exam start and end dates, and the fee amount including or
excluding GST depending on how that exam record is flagged. The fee shown is
the sum of exam fee, facilitator fee, missing fee and examination fee
re-collection, with GST added on top when the record is not GST-inclusive.

The program is a pure enquiry: it never writes to any file. It is entered
from a menu, after an authority check performed by the CLP.

The fee records live in a two-level structure: an exam grade file lists the
exam grades for the user, and each exam grade points to its fee records. The
search positions at the first fee record of the entered (or first) exam
grade and pages through the fee records of that grade.

## 2. How to Access

- Menu: **Examination Fee Enquiry** (S565).
- The CLP first runs the standard Education-user authority check (SGM580) for
  program SXM517 at minimum level 1; if the check fails, the program ends
  without displaying anything.
- On screen the user may: enter an Exam Grade Code and press CHG to re-search;
  enter an Exam Grade Status (A / I / blank) and press CHG to filter; press
  the rollup key to load more lines; press Cmd 01 to return to the menu.

## 3. User Stories (titles)

Full text in `SXM517-User-Stories.md`:

- US-001 | View examination fees for an exam grade
- US-002 | Filter the list by exam grade status
- US-003 | See the fee amount the way it is actually collected
- US-004 | Page through a long exam fee list
- US-005 | Return to the menu cleanly
- US-006 | Be stopped from using an invalid status entry

## 4. Business Rules

### BR-001: Authority check is performed by the CLP
The CLP (SXM517CL) retrieves the signed-on user profile and calls the
authority program SGM580 with access group 'SCH', the user's education user
number, minimum level 1, and the program name 'SXM517'. If the returned
cancellation code is not 'OK', the CLP ends immediately without calling the
enquiry program.
Source: SXM517CL (lines 20-23, 29-31).

### BR-002: GST rate is taken from the system control options for the user
At start, the program chains the system options file (OPTIONS) on key 7503
to get the GST control code (CTLQAL): if a code is present it is used to
retrieve the GST rate; otherwise the VAT code is blank. The GST rate is then
looked up for the current date (and century) via the date-change table
(INVDAT) and the GST utility (GETGST); the resulting rate is divided by 100
to become the program's GST factor (zero if no rate is found).
Source: SXM517.RPG lines 70-80 and subroutine RTRGST (lines 273-292).

### BR-003: The exam grade status defaults to Active
The "Exam Grade Status" field is initialised to 'A' (Active) at start (change
09/12/15, "Set status as 'A' - load active rec first"), so the first screen
shows only active exam fee records. The user may change it to 'I' (Inactive)
or blank (All) and press CHG.
Source: SXM517.RPG line 82; SXM517FM.DSPF row 4.

### BR-004: Status values other than A, I or blank are rejected
If the Exam Grade Status field contains any character other than 'A', 'I' or
blank, the message "Please key in A=Active, I-Inactive or Blank only !" is
shown and the screen is re-displayed without a new search.
Source: SXM517.RPG lines 98-104; ERR table line 299.

### BR-005: Active filter skips inactive or ended records
When the status filter is 'A', each fee record is skipped if its record
status is 'I' (inactive) or if it has a non-zero end date that is earlier
than the system date (the record has ended).
Source: SXM517.RPG LDSFLE lines 180-193.

### BR-006: Inactive filter shows inactive or ended records
When the status filter is 'I', a fee record is shown if its record status is
'I'; records still active (not ended, i.e. zero end date or end date on/after
the system date) are skipped. When the filter is blank, no record is
skipped by the status filter.
Source: SXM517.RPG LDSFLE lines 197-209.

### BR-007: Ended records are flagged on the line
For every displayed record the program clears the "ended" indicator and then
sets it when the record has a non-zero end date earlier than the system date;
the display file uses this indicator to change the line attributes (the record
status column is displayed differently for ended records).
Source: SXM517.RPG lines 247-252; SXM517FM.DSPF (SXESTS output).

### BR-008: The displayed fee is the sum of four fee components
For each record the displayed fee starts as the sum of the exam fee, the
facilitator fee, the missing-fee component and the examination fee re-
collection component.
Source: SXM517.RPG lines 227-229.

### BR-009: GST is added only when the record is not GST-inclusive
If the record's GST-inclusive flag is 'N' or blank, the displayed fee is the
sum from BR-008 plus that sum multiplied by the GST factor (rounded to the
nearest cent). If the flag is 'Y' or 'A' (GST inclusive), the displayed fee is
the sum from BR-008 with no GST added. The 'Y'/'A' treatment covers the
change of 19/03/2008 which added the SXEGST and SXESTS fields to distinguish
GST-inclusive records, and the change of 14/11/2012 which added exam
collections with no GST (e.g. ABRSM examinations collected on behalf of SSO).
Source: SXM517.RPG lines 231-246; header comment block lines 12-27.

### BR-010: Search positions at the entered exam grade (or the first grade)
On a new search the entered Exam Grade Code is chained to the exam grade
file (SGMGRDL1): if the grade exists, the list starts at the fee records of
that grade (and the grade's internal code is shown); if not, the list starts
at the very first fee record overall. The CHG key triggers a new search; the
rollup key reloads the list.
Source: SXM517.RPG NEWOPT lines 144-157.

### BR-011: Page size is 14 lines
The subfile holds 15 records and displays 14 per page (SFLSIZ 15 / SFLPAG
14). The rollup key loads the next page.
Source: SXM517FM.DSPF lines 30-31; SXM517.RPG line 52.

### BR-012: Read-only access to all files
The module performs only chains, keyed positioning and relative reads; no
write, update or delete exists in the staged source, and the program returns
no output values.
Source: SXM517.RPG file specs and operations.

### BR-013: Dates are stored year-month-day and shown day-month-year
The exam start date and exam end date are stored as numeric year-month-day
values and converted to day-month-year display format by DAT507. The header
date is the system date with century (DAT508).
Source: SXM517.RPG lines 60-68 and lines 211-225.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Examination Fee Enquiry S565] --> B[SXM517CL: SGM580 authority check for SXM517, level 1]
    B -- cancelled --> Z[End, no screen]
    B -- OK --> C[SXM517: system name, system date, GST rate lookup]
    C --> D[Defaults: status filter A, page size 14]
    D --> E{User action}
    E -- CHG, invalid status --> F[Error message, re-display]
    F --> E
    E -- CHG --> G[Position exam grade file at entered grade or first grade]
    G --> H[Load 14 fee records with status filter]
    H --> I[For each record: sum fee components, add GST when not GST-inclusive, flag ended records]
    I --> E
    E -- rollup key --> G
    E -- Cmd 01 --> Y[Reset search fields, end]
```

## 6. Validation Rules

| # | Rule | Message |
|---|---|---|
| V-1 | Exam Grade Status: only 'A', 'I' or blank are accepted | "Please key in A=Active, I-Inactive or Blank only !" |

There is no separate validation of the Exam Grade Code: a code that does not
exist simply starts the list at the first grade (BR-010).

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Exam Grade | SGMGRDL1 | List of exam grades for the user; positions the search |
| Exam Fee Record | SGMEXF | The fee records shown on the subfile (per exam grade) |
| System Options | OPTIONS | Key 7503 holds the GST control code |
| Date Change Table | INVDAT | Current date and century for the GST lookup |
| System Control | MENUCTL | System name for the header and command line |

Full definitions in `SXM517-ERD.md`. SGMEXF and SGMGRDL1 definitions are not
staged (see Known Gaps).

## 8. External Interfaces

| Called program | Purpose | Availability |
|---|---|---|
| SGM580 | Education-user authority check (in the CLP) | Available (CTLSRC) |
| DAT508 | System date with century | Available (CTLSRC) |
| DAT507 | Date conversion (YMD to DMY) | Available (CTLSRC) |
| GETGST | GST rate for the given code/century/date | Available (MMSRC) |

Display file: SXM517FM (SCRN1 subfile control, SCRN2 subfile, SCRN3 command
line).

## 9. Security

- Authority: SGM580 in the CLP with group 'SCH', minimum level 1, program
  name 'SXM517' (BR-001). A failing check ends the CLP silently.
- The enquiry user number passed to SXM517 (INNBR) is the education user
  number returned by SGM580.
- All file access is read-only (BR-012).

## 10. Error Messages

| # | Message | Trigger |
|---|---|---|
| 01 | "Please key in A=Active, I-Inactive or Blank only !" | Exam Grade Status contains any other character |

Shown in the red 60-character message line at the bottom of the screen.

## 11. Known Gaps

- SGMEXF and SGMGRDL1 physical file definitions are not staged; the field
  names, types and keys used here come from the RPG and display file usage.
- The content of OPTIONS key 7503 and of the GST control tables used by
  GETGST is not staged; only the lookup pattern is provable.
- The rollup key handler re-runs the NEWOPT positioning routine (which
  re-positions the exam grade file at the start), so pressing rollup reloads
  the list from the first fee record of the positioned grade rather than
  continuing from the last displayed line. This is the behaviour provable
  from the staged source; whether it is intended cannot be determined.
- The purpose of the 14/11/2012 "no GST" change is documented in the header
  comment (ABRSM examinations collected on behalf of SSO); the corresponding
  data flag values ('N'/'blank' in the GST-inclusive field) are inferred from
  that comment and the RPG test.

## 12. Modernisation Notes

- The two-level exam-grade/fee structure maps naturally to two related tables
  with the exam grade as foreign key; the current "position at first record
  of grade" logic becomes a keyed SELECT.
- The GST calculation is hard-wired per record flag; a modern design would
  keep a stored flag (GST inclusive or not) and a single tax engine applying
  the current rate.
- The CLP authority check is the standard pattern and would be replaced by
  role-based menu security; the per-user exam grade list (SGMGRDL1) already
  acts as row-level scoping.
