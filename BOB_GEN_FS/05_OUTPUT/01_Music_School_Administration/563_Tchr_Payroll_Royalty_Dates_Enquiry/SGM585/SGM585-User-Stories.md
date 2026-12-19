# Tchr Payroll/Royalty Dates Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document contains the business user stories for the **Tchr Payroll/Royalty
Dates Enquiry** module (S563). The module is a read-only subfile enquiry
(SGM585, called via SGM585CL after a school user authority check) into the
teacher payroll/royalty processing date schedule: processing month, payroll
processing day, royalty processing day, description, last update date and
updated-by user.

## Metadata

| Item | Value |
|---|---|
| Module | S563 -- Tchr Payroll/Royalty Dates Enquiry |
| Primary Program | SGM585 |
| Controller (CLP) | SGM585CL |
| Menu | Tchr Payroll/Royalty Dates Enquiry (S563) |
| Access Level | SGM580 school user check (group SCH, minimum level 1, program SGM585) in the CLP |
| Source Files | SGM585.RPG, SGM585CL.CLP, SGM585FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: View the processing date schedule | US-001, US-002, US-003 |
| Epic 2: Audit and identification | US-004 |
| Epic 3: Authority and exit | US-005, US-006 |

## How to Access This Module

Select **Tchr Payroll/Royalty Dates Enquiry** (S563) from the menu. The CLP
SGM585CL first runs the school user authority check (SGM580, group SCH, level
1, program SGM585) and then calls SGM585 with the current system month as the
search start.

## Epic 1: View the processing date schedule

### US-001 | View the payroll/royalty processing dates
As a **school administration user**, I want to see the monthly schedule of
teacher payroll and royalty processing dates, so that I know on which day of
each month payroll and royalty processing runs.

Acceptance Criteria:
- Given I am authorised and open the module, when the first screen appears,
  then it shows the system name, the system date and time, and a subfile with
  columns for Yr/mth, Payroll Day, Royalty Day, Description, Updated Date and
  Updated By.
- Given the menu entry, when the list loads, then it starts at the current
  system month (the "Start at Yr/Mth" field is pre-filled with the current
  YYYYMM by the CLP).
- Given a line is displayed, when I read it, then the updated date is shown in
  day-month-year format.

### US-002 | Search from a specific processing month
As a **school administration user**, I want to type a start year/month (YYYYMM)
and re-run the search, so that I can review the schedule for a specific period.

Acceptance Criteria:
- Given I enter a 6-digit year/month (for example 202601) in "Start at Yr/Mth"
  and press the CHG key, when the screen re-displays, then the subfile lists
  schedule lines from that month forward.
- Given no schedule line exists at or after the month I entered, when the
  search completes, then the subfile shows no lines (no error message is
  produced).

### US-003 | Page through the date schedule
As a **school administration user**, I want to roll to the next page when the
list is longer than one screen, so that I can review all months.

Acceptance Criteria:
- Given the schedule contains more than 15 lines, when I press the roll key,
  then the next 15 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen
  stays on the last available lines.

## Epic 2: Audit and identification

### US-004 | See who last updated each month
As a **school administration user**, I want to see the last update date and the
name of the user who last updated each schedule line, so that I can trust the
currency of the schedule and identify its maintainer.

Acceptance Criteria:
- Given a schedule line has an updated-by user that exists in the school user
  table, when the line is displayed, then the "Updated By" column shows that
  user's name.
- Given a schedule line has an updated-by user that does not exist in the
  school user table, when the line is displayed, then the "Updated By" column
  is blank.
- Given a line is displayed, when I read it, then the update date is in
  day-month-year format.

## Epic 3: Authority and exit

### US-005 | Be checked against the school user authority
As the **system**, I want the module to verify that the signed-on user is a
school user at minimum level 1 for program SGM585 before the enquiry runs, so
that only authorised users see the payroll/royalty schedule.

Acceptance Criteria:
- Given a signed-on user passes the SGM580 check (group SCH, level 1, program
  SGM585), when the menu is selected, then the enquiry runs.
- Given a signed-on user fails the SGM580 check, when the menu is selected,
  then the CLP ends and the enquiry screen does not appear.

### US-006 | End the enquiry
As a **school administration user**, I want to leave the enquiry at any time,
so that I can return to my previous task.

Acceptance Criteria:
- Given I am on the enquiry screen, when I press Cmd 01, then the program ends.
- Given I mark a line with "X" and confirm, when the screen closes, then the
  program ends without returning any value (view-only behaviour).

## Known Gaps and Business Risks

- The RPG header comment describes the program as an "E-Commerce Course Unit"
  search, which contradicts its actual function; documentation and code comments
  are out of sync.
- The "Select with an 'X'" prompt has no selection effect beyond ending the
  program; the intended use of the key is not provable from the staged source.
- A failed authority check ends silently from this module's perspective; the
  user message (if any) comes from the SGM580 utility, whose source behaviour
  is outside this module.

## Considerations for Modernisation

- Correct the RPG header comment to describe the payroll/royalty date enquiry.
- Clarify or remove the "Select with an 'X'" prompt: either implement a real
  selection (e.g. drill-down to that month) or change the prompt to "X = End".
- Replace numeric YYYYMM / YYYYMMDD fields with native date types.
- The schedule maps directly to a relational table keyed by processing month,
  with the updated-by number as a foreign key to the user table.
