# Admin. Charge Generation Date Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document contains the business user stories for the **Admin. Charge
Generation Date Enquiry** module (S562). The module is a read-only subfile
enquiry (SGM609, called via SGM609CL with the sentinel month 999999) into the
administrative charge table: item month, day, charge amount and remark, with an
"X" selection that returns the chosen item month to the caller.

## Metadata

| Item | Value |
|---|---|
| Module | S562 -- Admin. Charge Generation Date Enq |
| Primary Program | SGM609 |
| Controller (CLP) | SGM609CL |
| Menu | Admin. Charge Generation Date Enq (S562) |
| Access Level | No program-level auth in CLP (no SGM580/GETUSR); menu + IBM i object authority |
| Source Files | SGM609.RPG, SGM609CL.clp, SGM609FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: View admin charge items | US-001, US-002, US-003 |
| Epic 2: Select an item month | US-004 |
| Epic 3: Caller support | US-005 |

## How to Access This Module

Select **Admin. Charge Generation Date Enq** (S562) from the menu. The CLP
SGM609CL passes the sentinel month 999999 to SGM609. No user-authority check is
performed by the CLP.

## Epic 1: View admin charge items

### US-001 | View the admin charge items
As a **school administration user**, I want to see the list of administrative
charge items with their month, day, charge amount and remark, so that I can
check the charge schedule at a glance.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it
  shows the system name, the system date and time, and a subfile with columns
  for month, day, amount (dollar formatted) and remark.
- Given the menu entry, when the list loads, then it starts at the first item
  month (the search field is defaulted to the beginning of the list).
- Given a line is displayed, when I read it, then the amount is shown in dollar
  format with two decimals.

### US-002 | Search from a specific item month
As a **school administration user**, I want to type a start item month (YYYYMM)
and re-run the search, so that I can jump to a specific point in the charge
list.

Acceptance Criteria:
- Given I enter a 6-digit month (for example 202612) in "Start at Item Month"
  and press the CHG key, when the screen re-displays, then the subfile lists
  charge items from that month forward.
- Given no item exists at or after the month I entered, when the search
  completes, then the subfile shows no lines (no error message is produced).

### US-003 | Page through the admin charge list
As a **school administration user**, I want to roll to the next page when the
list is longer than one screen, so that I can review all items.

Acceptance Criteria:
- Given the list contains more than 14 lines, when I press the roll key, then
  the next 14 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen
  stays on the last available lines.

## Epic 2: Select an item month

### US-004 | Select an admin charge item month
As a **school administration user**, I want to mark one line with "X" and
confirm, so that the chosen item month is returned as the result of the enquiry
for my workflow.

Acceptance Criteria:
- Given the module was opened from the menu, when I mark a line with "X" and
  confirm, then the program returns that line's item month as its result and
  ends.
- Given I mark more than one line with "X", when I confirm, then the first
  marked line encountered in the subfile is the one returned.

## Epic 3: Caller support

### US-005 | Position the enquiry at a caller-specified month
As a **calling program** (batch or maintenance screen), I want to run the
enquiry with a specific item month so that the user is positioned at that
month, and I want the screen to show a different select-column appearance in
that mode, so that view-only positioning is visually distinguishable from the
free enquiry.

Acceptance Criteria:
- Given a caller passes an item month other than 999999 and non-zero, when the
  screen appears, then the list starts at that month and the select column is
  displayed with the caller-mode attributes (colour/underline change).
- Given the menu entry (999999), when the screen appears, then the select
  column is displayed with the menu-mode attributes.
- Note: the staged source does not prove that selection is hard-disabled in
  caller mode; see Known Gaps in the Business Rules Wiki.

## Known Gaps and Business Risks

- The physical file definition of the admin charge table (SGMACT) is not staged;
  the field list is inferred from program and display usage.
- The 13/06/2012 change note ("Get system YM as item YM") does not match the
  current staged code, which starts the search at month 0; behaviour is
  documented from the code.
- No error messages are defined; an empty result is indistinguishable from a
  failed search in the UI.

## Considerations for Modernisation

- Implement a real view-only mode (program-disabled select column) to match the
  documented 06/10/2006 intent.
- Replace the sentinel month and indicator-based mode distinction with an
  explicit mode parameter.
- Add an explicit authority check (or documented reliance on menu authority).
- Convert the fixed subfile to a paged grid with month range filtering.
