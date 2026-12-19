# Tchr Payroll/Royalty Dates Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern
the **Tchr Payroll/Royalty Dates Enquiry** module (S563). The module lists the
per-month teacher payroll and royalty processing dates (processing month,
payroll processing day, royalty processing day, description, last update date
and updated-by user) and lets the user browse the schedule.

The physical file is named in its staged definition as the "Teacher
Payroll/Royalty Processing Dates File".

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

The system keeps a schedule of teacher payroll/royalty processing dates: one
line per processing month, giving the payroll processing day, the royalty
processing day, a description, and creation/update audit fields. This module is
a subfile enquiry into that schedule. The user can:

- change the "Start at Yr/Mth" search field (YYYYMM) and re-display;
- roll to the next page (15 lines per page);
- mark a line with "X" (the command line invites "Select with an 'X'"), which
  simply ends the program -- no value is returned to any caller.

The entry CLP first verifies the user against the school user authority check
(SGM580, group SCH, minimum level 1, program SGM585) and then passes the
current system month as the search-start month.

## 2. How to Access This Module

- From the menu: select **Tchr Payroll/Royalty Dates Enquiry** (S563). The menu
  runs SGM585CL, which performs the SGM580 authority check and, if authorised,
  calls SGM585 with the current system month (YYYYMM) and two zero date
  parameters.
- If the authority check does not return OK, the CLP ends without running the
  enquiry.

## 3. User Stories

Short list -- full stories in `SGM585-User-Stories.md`:

1. US-001 View payroll/royalty processing dates
2. US-002 Search from a specific processing month
3. US-003 Page through the date schedule
4. US-004 See who last updated each month
5. US-005 End the enquiry via the X key

## 4. Business Rules

### BR-001: School user authority check at entry
The CLP retrieves the signed-on user profile and calls the school user
authority program (SGM580) with user group SCH, minimum level 1, program ID
SGM585. If the check does not return OK, the CLP ends immediately and the
enquiry does not run.
Source: SGM585CL lines 25-28 (RTVUSRPRF, CALL SGM580, GOTO END on not-OK).

### BR-002: Search starts at the current system month
Before calling the program, the CLP computes the current date (year-month-day)
via the date utility chain (GETDAT, DATCHG, DAT505, DAT507) and derives the
current year-month (date / 100). That year-month is passed as the first
parameter and used as the search-start month ("Start at Yr/Mth" field). A
change dated 12/06/2012 ("By CLP, pass in Yr/Mth") moved this defaulting from
the program into the CLP; previously the program started at month 0.
Source: SGM585CL lines 34-41; SGM585.RPG lines 29-30 (12062 changes).

### BR-003: The schedule is listed month by month from the search month
The file is positioned at the search year-month and read forward; each line
shows the processing month, payroll processing day, royalty processing day and
description. The file is keyed by processing month.
Source: SGM585.RPG NEWOPT (SETLL on SGMTRD by month); SGMTRD.pf (key SGMYMN,
file text "Teacher Payroll/Royalty Processing Dates File").

### BR-004: Last-update date is shown day-month-year
Each line's last-update date is stored as a numeric year-month-day value and is
converted to day-month-year display format by the date conversion utility
(DAT507) before display.
Source: SGM585.RPG LDSFLE (DAT507 call, YMD to DMY).

### BR-005: The updated-by user number is resolved to a user name
For each line, the updated-by user number is looked up in the school user
table (SCHUSR); if found, the user's name is shown in the "Updated By" column;
if not found, the column is blank.
Source: SGM585.RPG LDSFLE (CHAIN SCHUSR by user number; MOVEL of user name or blanks).

### BR-006: The X selection ends the program without returning a value
Marking a line with "X" and confirming ends the program (the program has no
output parameter). The enquiry is effectively view-only; the "X" behaves as an
alternative exit key.
Source: SGM585.RPG lines 79-81 (SEL = 'X' test: GOTO END; the entry parameter
list has no returnable output).

### BR-007: Screen page size is 15 lines
The subfile holds 16 records and displays 15 per page; CHG re-runs the search
with the new "Start at Yr/Mth", the roll key reads the next page, and Cmd 01
ends the program.
Source: SGM585FM.DSPF (SFLSIZ(0016) / SFLPAG(0015)); SGM585.RPG main loop.

### BR-008: Read-only access to the date schedule
The module performs only keyed positioning and relative reads on the
payroll/royalty date file and the school user table; no write, update or delete
exists in the staged source.
Source: SGM585.RPG (file specs IF E, SETLL, READ, CHAIN only).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Tchr Payroll/Royalty Dates Enquiry S563] --> B[SGM585CL: school user authority check, group SCH level 1]
    B --> C{Authority OK}
    C -- No --> Z[End, no enquiry]
    C -- Yes --> D[Compute current system month from date chain]
    D --> E[SGM585 entry: search start = current month]
    E --> F[Fetch system name and date from MENUCTL and DATE10]
    F --> G[Search date schedule from current month]
    G --> H[Load one page of 15 lines, resolve updated-by name]
    H --> I{User action}
    I -- CHG: new Yr/Mth --> G
    I -- Roll key --> J[Load next page]
    J --> I
    I -- X on a line then confirm --> K[End program, no return value]
    I -- Cmd 01 --> K
```

## 6. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | Authority: SGM580 must return OK (group SCH, level 1, program SGM585) or the module does not run. | SGM585CL lines 25-28 |
| V-2 | "Start at Yr/Mth" is a 6-digit numeric entry (YYYYMM); no further format validation exists in the staged source. | SGM585FM.DSPF (INCDE 6 numeric) |
| V-3 | Only characters allowed by the select field (X/E) are accepted in the select column; other characters are overwritten when a page loads. | SGM585FM.DSPF (SEL CHECK(ER)); SGM585.RPG LDSFLE |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Teacher payroll/royalty processing date | SGMTRD | Read-only subfile source; keyed by processing month |
| School user | SCHUSR | Read-only lookup; resolves updated-by user number to a name |
| System control | MENUCTL | Read-only; supplies the system name shown in the header and command line |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM585 | Main subfile enquiry program (called by SGM585CL) | Available (staged in this module's folder) |
| SGM580 | School user authority check (called by SGM585CL) | Available (CTLSRC) |
| GETDAT | Returns the current date (CLP date chain) | Available (CTLSRC) |
| DATCHG | Date format change (CLP date chain) | Available (CTLSRC) |
| DAT505 | Date conversion YYMMDD to DDMMYYYY (CLP date chain) | Available (CTLSRC) |
| DAT507 | Date format conversion (CLP chain; YMD to DMY in RPG) | Available (CTLSRC) |
| DATE10 | Returns the current system date with century (header) | Available (CTLSRC) |

### Database Files Used

| File | Access |
|---|---|
| SGMTRD | SETLL by processing month; relative READ for paging |
| SCHUSR | CHAIN by updated-by user number (per line) |
| MENUCTL | CHAIN (key 1) then CLOSE |

## 9. Security and Authorization

- Entry check: SGM580, user group SCH, minimum level 1, program ID SGM585; a
  non-OK result aborts the CLP (BR-001).
- The MENUCTL and SCHUSR tables are opened in update-capable mode (UC) but are
  only read by this module.
- SGMTRD is opened input-only; the module is strictly read-only.

## 10. Error Messages

No error message table is defined in the staged source for this module (the
display file has no ERR message text). A search that matches nothing produces an
empty subfile; a failed authority check simply ends the CLP silently (any user
message from SGM580 itself is outside this module's staged source).

## 11. Known Gaps and Business Risks

- **Stale RPG header comment**: the RPG header note says "Search E-Commerce
  Course Unit Records", which does not match the program's actual function
  (teacher payroll/royalty processing dates). The file text in the SGMTRD
  definition confirms the real purpose.
- **X selection has no effect beyond ending**: the command line prompts "Select
  with an 'X'" but the selection returns nothing; users may expect a selection
  result.
- **SCHUSR name lookup**: if a line's updated-by user number is not present in
  the school user table, the column is silently blank.
- **Authority level**: minimum level 1 is the lowest school user level; whether
  that is the intended depth of access is a policy question outside the staged
  source.

## 12. Considerations for Modernisation

- Remove the misleading "E-Commerce" header comment or replace it with an
  accurate description.
- If the "X" selection is not meant to return anything, remove the prompt or
  repurpose the key to a documented action (e.g. drill-down) to avoid user
  confusion.
- Replace the numeric date fields (YYYYMM, YYYYMMDD) with native date types.
- The month-keyed schedule maps directly to a relational table keyed by
  processing month.
