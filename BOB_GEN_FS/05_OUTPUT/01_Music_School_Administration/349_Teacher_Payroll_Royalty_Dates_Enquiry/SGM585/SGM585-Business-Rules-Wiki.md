# Payroll/Royalty Dates Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules enforced by the Payroll/Royalty Dates Enquiry
module (program SGM585, launched by controller SGM585CL). It is written in plain
business language for business analysts, testers and future developers. RPG technical
names appear only in the source-evidence lines.

The module lists the payroll and royalty processing dates for each processing month.
The list always starts at the current month (computed by the controller from the system
date) and runs forward through every month that has a processing record. Each row shows
the month, the payroll processing day, the royalty processing day, the month's
description, and the date and user that last updated the record. The user can change the
starting month and page forward with the roll keys. The module is read-only.

Primary program: SGM585 (SGM585CL controller, SGM585FM screen).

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

Payroll/Royalty Dates Enquiry (screen title "Search Payroll/Royalty Processing -
Dates") displays the monthly payroll and royalty processing schedule. One record exists
per processing month (year-month key). The record carries the payroll processing day,
the royalty processing day, a description, and audit fields (updated date, updated-by
user).

The controller computes the current year-month from the system date and passes it to the
enquiry program, which positions the list at that month and reads forward. The user may
change the "Start at Yr/Mth" field to reposition the list, and uses the roll keys to
page forward (15 rows per page).

A 2012 change made the controller pass the current year-month; before that change the
enquiry always started at the beginning of the file (the old zero-start line remains
commented out in the source).

## 2. How to Access This Module

- Menu: Music School Administration (menu definition not staged; the menu path is taken
  from the controller's authentication setup).
- The user must be a school user with minimum access level 1 for program SGM585. The
  controller authenticates through the school authority check (SGM580) before the
  enquiry screen is displayed.
- The module has no internal caller mode; it is launched only from the menu.

## 3. User Stories

Full user stories with acceptance criteria are in `SGM585-User-Stories.md`.

1. US-001 -- Access the enquiry as an authorised school user
2. US-002 -- View payroll and royalty processing dates from the current month
3. US-003 -- Change the starting month
4. US-004 -- Page forward through the processing months
5. US-005 -- End the enquiry

## 4. Business Rules

### BR-001: Access requires school-user authorisation at minimum level 1
Before the enquiry screen is shown, the controller retrieves the signed-on user ID and
passes it, with minimum level 1 and program name SGM585, to the school authority check.
If the check does not return an OK cancel code, the module ends without displaying any
screen.
Source: SGM585CL.CLP (RTVUSRPRF + CALL SGM580 'SCH', &MINLVL=1, &PRGNM='SGM585').

### BR-002: The list starts at the current month
The controller obtains the current date (via the date utilities), converts it to
year-month-day form, and derives the current year-month (year times 100 plus month) by
integer division. That year-month is passed to the enquiry program, which positions the
list at it and reads forward. A 2012 change introduced this behaviour; the former
start-at-beginning-of-file behaviour remains in the source as a commented-out line.
Source: SGM585CL.CLP date chain (GETDAT, DATCHG, DAT505, DAT507, CHGVAR divide by 100)
and SGM585.RPG 12062-dated start-value change.

### BR-003: The starting month is user-adjustable
The "Start at Yr/Mth" field on the search screen is enterable. Changing it and pressing
Enter repositions the list at the entered month and loads the first page again.
Source: SGM585.RPG change-on-screen re-search (NEWOPT re-positions the search at the
entered year-month) and SGM585FM start field.

### BR-004: Each row shows the month's processing schedule and audit
Each list row shows: the year-month, the payroll processing day, the royalty processing
day, the month's description, the last-updated date (day-month-year display format), and
the name of the user who last updated the record. When the updating user number does not
resolve in the school user file, the name is left blank.
Source: SGM585.RPG LDSFLE row build (description copy, date conversion, user chain with
blank default).

### BR-005: The list pages forward in blocks of 15
The subfile displays 15 rows per page with a 16-row buffer. The roll keys load
subsequent pages without re-prompting for the start month.
Source: SGM585.RPG screen size 15 and the row loop bounded by it; SGM585FM SFLSIZ(0016)
SFLPAG(0015) and ROLLUP(03).

### BR-006: The screen date is shown for reference
The current system date is obtained with century and displayed on the search screen
next to the "Date:" prompt.
Source: SGM585.RPG date utility call; SGM585FM date display field.

### BR-007: Marking a month with X ends the module
The screen prompts "Select with an X". If a list row carries an X select mark, the
module ends immediately, returning to the caller without any detail screen and without
returning any values. In practice the select field on the screen is not enterable (it
carries an edit check), so this path cannot be triggered by keying; see Known Gaps.
Source: SGM585.RPG select block (X ends the program); SGM585FM select field edit check
and the "Select with an X" prompt.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580] --> B[CLP: compute current year-month from system date]
    B --> C[Position list at current year-month and load first page]
    C --> D[Display month, payroll day, royalty day, description, updated date and by]
    D --> E{User action}
    E -->|Cmd 01 Return| Z[End module]
    E -->|Change Start at Yr/Mth| F[Reposition list at entered year-month] --> D
    E -->|Roll keys| G[Load next page] --> D
    E -->|Row marked with X| H[End module] --> Z
```

## 6. Validation Rules

| Rule | Condition | Error shown |
|---|---|---|
| (none) | -- | -- |

The module performs no field validation: the start year-month is accepted as entered
(an invalid month simply yields an empty list, since the file is positioned by that
key), and the other fields are display-only. No error messages are defined in the
module.

## 7. Data Entities

- **Payroll/Royalty processing month** (SGMTRD) -- one record per processing month with
  the payroll day, royalty day, description, and updated date/user. The listed entity.
- **School user** (SCHUSR) -- resolves the updated-by user number to a user name.
- **Menu control** (MENUCTL) -- screen control values read once at start-up.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check (called by the CLP) | Available (CTLSRC) |
| GETDAT | Current date (6-digit) for the CLP date chain | Available |
| DATCHG | Date conversion with century (CLP date chain) | Available (CTLSRC, staged as placeholder) |
| DAT505 | Century/date assembly to 8 digits (CLP date chain) | Available |
| DAT507 | Date format conversion (CLP and RPG) | Available (CTLSRC) |
| DATE10 | Current date with century (RPG, screen date) | Available (CTLSRC) |

### Database Files Used

| File | Business entity | Role |
|---|---|---|
| SGMTRD | Payroll/royalty processing month | Positioned and read forward; listed |
| SCHUSR | School user | Updated-by user name |
| MENUCTL | Menu control | Start-up control values |

## 9. Security and Authorization

- Authentication: SGM580 school-user check (type SCH, minimum level 1, program SGM585)
  in the CLP, before the RPG runs.
- No per-record security check; all processing months are visible to an authorised
  user.
- No data is written by this module.

## 10. Error Messages

The module defines no error messages. An unauthorised user's job ends silently in the
controller.

## 11. Known Gaps and Business Risks

1. **Select field not enterable.** The select column on the list screen carries an edit
   check, so although the screen prompts "Select with an X" and the program ends when a
   row is marked X, the mark cannot be entered by keying in the current screen
   definition. The module therefore behaves as a browse-only list. Whether the edit
   check is intentional is Unable to determine from source code.
2. **Stale header note.** The source header note says the program searches "E-Commerce
   Course Unit Records" (2005); the actual behaviour is the payroll/royalty processing
   month list. The header is outdated relative to the current function.
3. **Outdated change-history date.** The header change-history entry is written
   "12/06/12" while the dated change lines in the code are prefixed "12062"; both
   indicate the 2012 current-month-start change.
4. **Menu definition not staged.** The exact menu node that launches the module is not
   in the staged source; access is documented from the CLP authentication only.
5. **Return parameters unused.** The controller declares payroll/royalty date output
   variables but passes zeros and does not use any values after the call; the RPG never
   assigns them from a list row.

## 12. Considerations for Modernisation

- Replace the forward-only, month-keyed scroll with a proper month picker (from/to) and
  a paged or virtualised grid.
- Decide the fate of the X-select path: either make the select column functional or
  remove the prompt and the program-end branch.
- Correct the outdated source header note.
- Consolidate the six date-utility calls (CLP chain plus RPG) into platform date
  facilities.
- Store the updated-by name or use a user display service to avoid the chain-and-blank
  default.
