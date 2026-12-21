# Enrolment Count Cut-Off Date Maint
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Enrolment Count Cut-Off Date Maint**
module (menu S623, program SGM634 / controller SGM634CL). Every story is traceable to
the staged source (`SGM634CL.CLP`, `SGM634.RPG`, `SGM634FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S623 -- Enrolment Count Cut-Off Date Maint |
| Primary Program | SGM634 |
| Controller | SGM634CL |
| Menu | S623 Enrolment Count Cut-Off Date Maint |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', PRGNM 'SGM634') |
| Source Files | SGM634CL.CLP (30L), SGM634.RPG (357L), SGM634FM.DSPF (130L) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry |
| Epic 2: Finding and Browsing Records | US-002, US-003 | Roll-key browse and search |
| Epic 3: Maintaining Cut-Off Date Data | US-004, US-005, US-006, US-007, US-008 | Add, update, delete, validation, audit |
| Epic 4: Reporting | US-009 | Print the maintained table |

## How to Access This Module

Menu S623 "Enrolment Count Cut-Off Date Maint" runs controller SGM634CL. After the
school-user authorisation check (SGM580, group 'SCH', level 1, program 'SGM634')
succeeds, the user sees screen 1 with the date/time banner, the generation month
(YYYYMM) and the cut-off day, and the command keys Return, Search Generate YM, Print
File, Accept, Add rec plus the roll keys.

| Menu | Option | Called Program |
|---|---|---|
| S623 Enrolment Count Cut-Off Date Maint | S623 | SGM634CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can change enrolment count
cut-off dates.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I start the module, when the controller runs, then it obtains my signed-in
  user profile and calls the school authority check (SGM580, group 'SCH', minimum
  level 1, program 'SGM634').
- Given the check does not return 'OK', when the controller continues, then it ends
  immediately and no screen is shown.
- Given the check returns 'OK', when the main program starts, then my internal user
  number, access level, default school number and school level are available, and my
  internal user number is used to stamp any record I create or update.
Business Rules Covered: BR-001, BR-015.

## Epic 2: Finding and Browsing Records

### US-002 | Browse the maintained cut-off dates with the roll keys
As a **school administration user**, I want to move through the existing cut-off dates
with the roll keys, so that I can quickly find the month I am after.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I am on screen 1, when I use the roll-up key, then the system moves to the
  next existing record for the enrolment count program and fills in its generation
  month and cut-off day.
- Given I am on the last record, when I use the roll-up key, then the browsing wraps
  around to the first record (and roll-down wraps to the last record).
- Given the month and day are filled from an existing record, when I press Accept
  (Cmd 07), then the detail screen opens for that record.
Business Rules Covered: BR-002, BR-008.
User Interface: Screen 1 (green-screen title: 'Enrolment Count Cut-off Date Mtd',
internal label 'SGM634-1'); fields: Enrolment Count Cut-off YM (YYYYMM), Generate day;
keys: Cmd 01 Return, Cmd 03 Search Generate YM, Cmd 05 Print File, Cmd 07 Accept,
Cmd 09 Add rec, Roll keys.

### US-003 | Search for a generation month quickly
As a **school administration user**, I want to search the table by generation month,
so that I do not have to roll through months one by one.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I press Cmd 03 (Search Generate YM) on screen 1, when the search opens, then
  it runs against the enrolment count program's records ('SEN500').
- Given I select a month in the search, when I return, then its generation month and
  cut-off day fill screen 1 and the record detail screen opens.
- Given I leave the search without selecting a month, when I return, then I am back on
  screen 1 with nothing changed.
Business Rules Covered: BR-009.

## Epic 3: Maintaining Cut-Off Date Data

### US-004 | Add a new cut-off date for a generation month
As a **school administration user**, I want to add the cut-off date for a generation
month, so that the enrolment count program has a valid cut-off date for that month.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I press Cmd 09 (Add rec) on screen 1, when screen 2 opens, then it is in add
  mode with the month, day and remark fields blank and the audit fields hidden.
- Given I enter a valid month, a valid day within that month and an optional remark,
  when I press Cmd 07 (Accept), then a new record is written for the enrolment count
  program with my user number and the system date/time as the creation audit.
- Given a record already exists for the same month and day, when I press Accept, then
  the error "Generate rec with the same date exist.Pls check." is shown and nothing is
  written.
Business Rules Covered: BR-002, BR-003, BR-006, BR-010.
User Interface: Screen 2, add mode (green-screen title: 'Payment Statement Generation
Table' -- a leftover title from the shared statement generation family; internal label
'SGM631-2'); fields: Generation Month (YYYYMM), Generation Day, Remark; keys: Cmd 01
Return, Cmd 07 Accept (Cmd 24 Delete is not shown in add mode).

### US-005 | Update an existing cut-off date or its remark
As a **school administration user**, I want to change the cut-off day or the remark of
an existing month, so that the enrolment count uses the corrected date.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I open an existing record (via Accept on screen 1 or via search), when screen 2
  opens, then it shows the generation month, generation day, remark and the last
  updated date, time and user (number and name).
- Given I change the day or the remark, when I press Cmd 07 (Accept), then the record
  is updated and the last updated date, time and user are stamped with the system
  date, system time and my user number.
- Given I change nothing, when I press Cmd 07 (Accept), then the record is still
  re-stamped with the current audit values and saved (the source always re-stamps on
  accept in update mode).
Business Rules Covered: BR-007, BR-010.

### US-006 | Delete a cut-off date record
As a **school administration user**, I want to delete a cut-off date record for a
month, so that an incorrect month is not used by the enrolment count.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I have an existing record open on screen 2, when I press Cmd 24 (Delete, shown
  in red), then the record is verified to still exist and is deleted, and I return to
  screen 1.
- Given the record was added in the same session (add mode), when I look at the
  available keys, then Cmd 24 is not offered; deletion is only possible for existing
  records.
- Given I press Cmd 24, when the delete happens, then no confirmation prompt appears
  in the staged source.
Business Rules Covered: BR-012.

### US-007 | Have every entry validated against the calendar rules
As a **school administration user**, I want impossible dates rejected with a clear
message, so that the enrolment count never runs on a meaningless cut-off date.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I leave the generation month blank/zero, when I proceed, then "Generate month
  must be entered." is shown.
- Given I enter a month that is not a real month (for example month 00 or 13), when I
  proceed, then "Generate month must be in YYYYMM format." is shown.
- Given I enter a month whose year is outside the allowed range, when I proceed, then
  the year-range message "Year MUST be within <from> and <to>." is shown.
- Given I leave the day blank/zero, when I accept on screen 2, then "Day number must
  be entered." is shown.
- Given I enter a day that does not exist in the month (for example 31 in February),
  when I accept on screen 2, then "Day number must within the generate month." is
  shown.
- Given I try to accept a month/day on screen 1 for which no record exists, when the
  check runs, then "Statement generate rec does not exist.Pls check." is shown and I
  stay on screen 1.
Business Rules Covered: BR-004, BR-005, BR-006, BR-007.

### US-008 | See who last changed a record and when
As a **school administration user**, I want to see the audit details on the detail
screen, so that I know who last changed a cut-off date and when.
Priority: P2 | Confidence: High
Acceptance criteria:
- Given I open an existing record, when screen 2 is displayed, then the last updated
  date, the last updated time and the last updated by (user number and user name) are
  shown.
- Given the last updated user number cannot be found in the school user master, when
  the screen is displayed, then the name area is left blank while the number is still
  shown.
Business Rules Covered: BR-010, BR-011.
User Interface: Screen 2, update mode (green-screen title: 'Payment Statement
Generation Table' -- leftover title; internal label 'SGM631-2'); display-only audit
area: Last Updated Date, Last Updated time, Last Updated By number and name.

## Epic 4: Reporting

### US-009 | Print the maintained cut-off date table
As a **school administration user**, I want to print the table of maintained cut-off
dates, so that I can keep a hard copy for the records.
Priority: P2 | Confidence: Medium
Acceptance criteria:
- Given I press Cmd 05 (Print File) on screen 1, when the command is processed, then a
  print job is submitted that runs the listing program with the enrolment count
  program key 'SEN500'.
- Given the job is submitted, when the screen returns, then I am back on screen 1
  (the listing itself is produced by the print job).
- The exact listing content and layout are "Unable to determine from source code."
  (the listing program is not staged).
Business Rules Covered: BR-013.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Delete without confirmation | Cmd 24 deletes immediately; no confirm prompt exists in the staged source | US-006 |
| Single front-door authorisation | Any level-1 school user can add, change or delete any month's cut-off date; there is no per-school split or separate approval | US-001, US-004, US-005, US-006 |
| Missing print program | The print path (print driver and listing program) is not staged; listing content is "Unable to determine from source code." | US-009 |
| Consumer not staged | The enrolment count program itself (SEN500) is not staged; how the cut-off date is consumed is "Unable to determine from source code." | US-004, US-005 |
| Stale detail screen title | Screen 2 still shows the "Payment Statement Generation Table" title from the shared statement generation family | US-004, US-005, US-008 |
| Year range option records | The allowed year range comes from two option records (9911/9912); their configured values are outside this module's source | US-007 |

## Considerations for Modernisation

1. Add a confirmation step (or soft delete) before a record is removed.
2. Add a role/authority split for this module so that only designated users can change
   enrolment count cut-off dates, independent of general level-1 access.
3. Default the generation month to the current system month and validate the day as
   1-31 with a clearer message.
4. Fix the leftover detail-screen title from the shared statement generation family.
5. Make the program scope ('SEN500') selectable or configurable so the one shared
   maintenance screen can serve the other statement generation programs.
6. Store the user name with the audit trail, not just the user number, so history
   survives user-master changes.
