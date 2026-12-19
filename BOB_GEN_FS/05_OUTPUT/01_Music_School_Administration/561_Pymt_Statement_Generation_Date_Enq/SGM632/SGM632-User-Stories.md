# Pymt Statement Generation Date Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document contains the business user stories for the **Pymt Statement
Generation Date Enquiry** module (S561). The module is a read-only subfile
enquiry (SGM632, called via SGM632CL with the payment statement program key
SPM649) that lists the monthly payment-statement generation dates and lets the
user select a generate month and day.

The same program serves the S537 menu (Enrolment Generate Date Enquiry, caller
key SEN500) and an SMS reminder entry (caller key SST979); those entries are
documented in their own packages and are only cross-referenced here.

## Metadata

| Item | Value |
|---|---|
| Module | S561 -- Pymt Statement Generation Date Enq |
| Primary Program | SGM632 |
| Controller (CLP) | SGM632CL |
| Menu | Pymt Statement Generation Date Enq (S561) |
| Access Level | No program-level auth in CLP (no SGM580/GETUSR); menu + IBM i object authority |
| Source Files | SGM632.RPG, SGM632CL.clp, SGM632C2.CLP, SGM632C3.CLP, SGM632FM.DSPF |
| Companion Entries | SGM632C2 (S537, SEN500), SGM632C3 (SST979) -- shared program |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: View generation dates | US-001, US-002, US-003 |
| Epic 2: Select a generate date | US-004 |
| Epic 3: Shared program behaviour | US-005, US-006 |

## How to Access This Module

Select **Pymt Statement Generation Date Enq** (S561) from the menu. The CLP
SGM632CL passes program key SPM649 and the enquiry sentinel month 999999 to
SGM632. No user-authority check is performed by the CLP.

## Epic 1: View generation dates

### US-001 | View the payment statement generation dates
As a **school administration user**, I want to see the list of monthly
payment-statement generation dates (generate month, day and remark) maintained
for the payment statement program, so that I know which months have a scheduled
generation date and on what day it runs.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it
  shows the system name, the system date and time, and a subfile of generation
  date lines with columns for month, day, remark, date and updated-by.
- Given the menu entry, when the list loads, then it is scoped to the payment
  statement program only (no enrolment or SMS records appear).
- Given the list loads from the menu, when the search field is not changed,
  then the list starts at the first month (the search field is defaulted to 0).

### US-002 | Search from a specific generate month
As a **school administration user**, I want to type a start month (YYYYMM) and
re-run the search, so that I can jump to a specific point in the generation-date
list.

Acceptance Criteria:
- Given I enter a 6-digit month (for example 202612) in "Start at Generate
  Month" and press the CHG key, when the screen re-displays, then the subfile
  lists generation dates from that month forward.
- Given no record exists at or after the month I entered, when the search
  completes, then the subfile shows no lines (no error message is produced).

### US-003 | Page through the generation date list
As a **school administration user**, I want to roll to the next page when the
list is longer than one screen, so that I can review all months.

Acceptance Criteria:
- Given the list contains more than 14 lines, when I press the roll key, then
  the next 14 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen
  stays on the last available lines.

## Epic 2: Select a generate date

### US-004 | Select a generate month and day
As a **school administration user**, I want to mark one line with "X" and
confirm, so that the chosen generate month and day are returned to the calling
process for its run.

Acceptance Criteria:
- Given the module was opened from the menu, when I mark a line with "X" and
  confirm, then the program returns that line's generate month and day as its
  result and ends.
- Given a line is marked "X" while the module was opened with a specific month
  by a caller program (not from the menu), when I confirm, then the selection is
  ignored and the screen simply re-displays (view-only mode).

## Epic 3: Shared program behaviour

### US-005 | See the correct screen title per entry
As a **user**, I want the header to identify which enquiry I am in, so that I am
not confused between the payment statement, enrolment and SMS reminder entries
that share this screen.

Acceptance Criteria:
- Given I entered via S561 (payment statement), when the screen appears, then
  the header title reads "Statement Generation Date Enquiry".
- Given the S537 entry (enrolment, documented separately), when the screen
  appears, then the header title reads "Enrolment Generation Date Enquiry".
- Given the SMS reminder entry (SST979 caller), when the screen appears, then the
  title area is blank because the title branch for that caller is commented out
  in the current source.

### US-006 | Use the module without a program-level authority prompt
As a **school administration user**, I want to open the module from my menu
without an additional authority prompt, so that my workflow is uninterrupted;
access is controlled by which menus my user profile is allowed to use.

Acceptance Criteria:
- Given my user profile includes the S561 menu, when I select it, then the
  enquiry opens without an SGM580/GETUSR authority call (none exists in the CLP).
- Given my user profile does not include the S561 menu, when I attempt to reach
  it, then the menu system (and IBM i object authority) prevents entry.

## Known Gaps and Business Risks

- The physical file definition of the generation-date table (SGMPTB) is not in
  the staging area; the exact key and field list are inferred from program usage
  (see Known Gaps in the Business Rules Wiki).
- The SMS entry (SST979) shows a blank title due to commented-out code; users of
  that entry lose the header identification.
- No error messages are defined: an empty search result is indistinguishable in
  the UI from a failed search.

## Considerations for Modernisation

- Convert the "X" selection and sentinel-month parameters into a modern form
  with an explicit mode (view vs select) and a proper month picker.
- Add an authoritative user check (or documented reliance on menu authority) so
  the security posture is explicit in source.
- Unify the three CLP variants (SGM632CL/C2/C3) into one parameterised entry so
  the shared program has a single, well-documented call contract.
