# Payroll/Royalty Dates Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the user stories for the Payroll/Royalty Dates Enquiry module.
Acceptance criteria are testable and traceable to the staged source (SGM585.RPG,
SGM585CL.CLP, SGM585FM.DSPF). Business rule cross-references (BR-xxx) point to
`SGM585-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | Payroll/Royalty Dates Enquiry |
| Primary Program | SGM585 |
| Controller | SGM585CL |
| Menu | Music School Administration |
| Access Level | School user, minimum level 1 (program SGM585) |
| Source Files | SGM585.RPG (147 lines), SGM585CL.CLP (43 lines), SGM585FM.DSPF (86 lines) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Viewing the Processing Schedule | US-002, US-003, US-004 |
| Epic 3: Ending the Enquiry | US-005 |

## How to Access This Module

Select the Payroll/Royalty Dates Enquiry option from the Music School Administration
menu. The user must be an authorised school user (level 1 or higher for this program).
An unauthorised user's job ends before any screen appears.

## Epic 1: Access and Security

### US-001 | Access the enquiry as an authorised school user
**As a** school administration user
**I want to** open the Payroll/Royalty Dates Enquiry only after my user authority is
checked
**So that** only authorised users can see the payroll and royalty processing schedule.

Acceptance criteria:

- Given a signed-in user with a school user record at level 1 or above for program
  SGM585, when I select the menu option, then the screen titled "Search Payroll/Royalty
  Processing - Dates" is displayed.
- Given a signed-in user without that authority, when I select the menu option, then
  the job ends and no enquiry screen is displayed.
- The current system date is shown on the screen next to the "Date:" prompt.

## Epic 2: Viewing the Processing Schedule

### US-002 | View payroll and royalty processing dates from the current month
**As a** payroll/HR user
**I want to** open the enquiry and see the processing schedule starting from the
current month
**So that** I immediately see the upcoming payroll and royalty processing days.

Acceptance criteria:

- When the screen first appears, then the list starts at the current year-month
  (computed by the controller from the system date) and shows every processing month
  from there forward.
- Each row shows the year-month, the payroll processing day, the royalty processing day,
  the month's description, the last-updated date (DD/MM/YYYY) and the name of the user
  who last updated the record.
- Given an updated-by user number that does not resolve in the school user file, when
  the row is shown, then the updated-by name is left blank.

Business rules covered: BR-002, BR-004, BR-006.

### US-003 | Change the starting month
**As a** payroll/HR user
**I want to** change the "Start at Yr/Mth" field to an earlier or later month
**So that** I can review past or future processing months.

Acceptance criteria:

- Given an entered year-month that matches at least one processing month, when I press
  Enter, then the list is repositioned at that month and the first page is loaded.
- Given an entered year-month for which no processing month exists at or after it, when
  I press Enter, then the list is empty.
- No validation error is raised for the start month (the module defines no error
  messages).

Business rules covered: BR-003.

### US-004 | Page forward through the processing months
**As a** payroll/HR user
**I want to** use the roll keys to page forward through the processing months
**So that** I can review more months than fit on one screen.

Acceptance criteria:

- Each page displays at most 15 rows.
- Given a list longer than one page, when I press a roll key, then the next page of
  months is displayed without re-prompting for the start month.
- The screen prompts "Roll Keys to Page".

Business rules covered: BR-005.

## Epic 3: Ending the Enquiry

### US-005 | End the enquiry
**As a** school administration user
**I want to** leave the enquiry at any time with the Return command key
**So that** I can return to the menu.

Acceptance criteria:

- Given command key 01 (Return), when I press it, then the module ends and control
  returns to the menu.
- The screen prompts "Cmd 01 = Return".

## Known Gaps and Business Risks

1. The screen prompts "Select with an X" and the program ends when a row is marked X,
   but the select column is defined as not enterable (edit check) on the screen, so the
   path cannot be triggered by keying; the module behaves as browse-only. Whether this
   is intentional is Unable to determine from source code.
2. The source header note ("Search E-Commerce Course Unit Records") is outdated and does
   not describe the current function.
3. The controller's payroll/royalty date output variables are declared and passed (as
   zeros) but never used; no selection values are returned to the caller.
4. The menu definition that launches the module is not staged.

## Considerations for Modernisation

- A from/to month range picker with a paged or virtualised grid would replace the
  forward-only scroll and the single start field.
- Either make the X-select path functional or remove the "Select with an X" prompt and
  the program-end branch.
- Consolidate the six date-utility calls into platform date facilities.
- Correct the outdated source header note.
