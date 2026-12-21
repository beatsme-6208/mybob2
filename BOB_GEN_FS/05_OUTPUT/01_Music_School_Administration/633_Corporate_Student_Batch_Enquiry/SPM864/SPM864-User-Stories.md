# Corporate Student Batch Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Corporate Student Batch Enquiry**
module (menu S633, program SPM864 / controller SPM864CL). Every story is traceable
to the staged source (`SPM864CL.CLP`, `SPM864.RPG`, `SPM864FM.DSPF`). Acceptance
criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S633 -- Corporate Student Batch Enquiry |
| Primary Program | SPM864 |
| Controller | SPM864CL |
| Menu | S633 Corporate Student Batch Enquiry |
| Access Level | Menu + IBM i object authority only (no SGM580/GETUSR in the staged entry point) |
| Source Files | SPM864CL.CLP (14L), SPM864.RPG (408L), SPM864FM.DSPF (220L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Session Setup | US-001, US-002, US-010 |
| Epic 2: Search Key and Criteria | US-003, US-004 |
| Epic 3: Result List and Filtering | US-005, US-006, US-007 |
| Epic 4: List Limits, Detail Enquiry and Exit | US-008, US-009, US-011, US-012 |

## How to Access This Module

Menu S633 "Corporate Student Batch Enquiry" runs controller SPM864CL, which calls
SPM864 with a batch number (initially zero) and a mode flag fixed to 'I' (enquiry).
The controller performs no authorisation call. On start the user sees the entry
screen titled "Corporate Sponsor Student Batch Search" with the date/time banner,
the "Now Searching on.." search key description, the customer number and batch
number fields, and an empty list -- the list of matching corporate sponsor records
(customer number, customer name, batch number) is loaded when a search is run. The
parent module S629 (SPM863) also calls SPM864 directly with a batch number and mode
'M'.

## Epic 1: Entry and Session Setup

### US-001 | Be started from the menu with a batch number pre-filled or a clean start
As a **school administration user**, I want the module to open in the right search
mode based on what the menu passes, so that I can start my enquiry immediately.
Acceptance criteria:
- If a non-zero batch number is passed, the module opens in batch number search
  mode with that batch pre-filled; the list is loaded when I run a search (for
  example the change command).
- If no batch number is passed (zero, as the menu does), the module opens in
  customer number search mode with an empty list and the customer number field
  active.
- The module runs in enquiry mode ('I'); the alternate method mode ('M') is used
  only by the parent module S629.

### US-002 | Have my internal user identity resolved for the school authority filter
As a **school administration user**, I want my internal user number to be resolved
from my menu user profile at start-up, so that the school authority filter can tell
which rows I am allowed to see.
Acceptance criteria:
- The program chains the menu user profile on my signed-in user profile.
- If a profile record exists, my internal user number is taken from it.
- If no profile record exists, my internal user number is set to zero and the
  module continues (the downstream effect on the authority filter is documented as
  not determinable from source).

### US-010 | See the session banner (date, time, control centre, active search key)
As a **school administration user**, I want the screen banner to show the current
context, so that I know when I am looking and which search is active.
Acceptance criteria:
- The banner shows the system date (with century), the time of day, and the
  control centre text from the menu control file.
- The "Now Searching on.." line shows the active search key description; the text
  is copied from a key description data area that is never written in the staged
  source, so the exact text is "Unable to determine from source code." (the listing
  tail records the intent: Customer Number / Batch Number).
- The starting position of the list is shown.

## Epic 2: Search Key and Criteria

### US-003 | Search sponsor records by customer number with customer search support
As a **school administration user**, I want to find a customer and then see that
customer's corporate sponsor records, so that I can trace what a corporate customer
sponsors.
Acceptance criteria:
- In customer number search mode, the **Search Customer** command (Cmd 03) calls
  the customer search program with the customer entry field.
- If a customer is found (non-zero customer number returned), the returned number
  is added to the customer entry field and the list is loaded with that
  customer's sponsor records.
- If no customer is found, the screen is redisplayed and I may try again.
- The Search Customer command prompt is shown only while customer number search
  mode is active; in batch number mode the same command re-runs the list load.

### US-004 | See which search key is active, switch it, and be blocked from the inactive field
As a **school administration user**, I want only the active search field to be
editable and to be able to switch the search key, so that I can search by customer
or by batch as needed.
Acceptance criteria:
- The active search field is underlined/highlighted and editable; the inactive
  field is protected and zeroed.
- Typing into the inactive field produces a data check error and is rejected.
- The toggle command (Cmd 05) switches the search key (customer/batch, with
  wrap-around) and re-runs the search.
- The search-key pick command (Cmd 04) opens the pick screen; marking a key line
  with 'X' makes that key active and re-runs the search.
- The "Now Searching on.." description text is not determinable from the staged
  source (the key description data area is never written; the listing tail records
  the intent: customer number / batch number).

## Epic 3: Result List and Filtering

### US-005 | See the list of matching corporate sponsor records
As a **school administration user**, I want a list of the corporate sponsor records
matching my search, so that I can see the customer number, customer name and batch
number for each.
Acceptance criteria:
- Each list row shows the selection flag, the customer number, the customer display
  name and the batch number.
- In batch number mode the file is read sequentially from the requested batch
  number; in customer number mode it is read from the requested customer number
  through the customer-keyed logical file.
- In customer number mode, a row is skipped only when both the customer number and
  the batch number duplicate the last accepted row; otherwise all of the customer's
  rows are loaded up to the subfile capacity.
- In batch number mode, a row is skipped when its batch number equals the last
  accepted row's batch number (the practical effect is at most one row per batch
  number, with later batch numbers included).

### US-006 | Have records from schools I am not authorised for silently filtered
As a **school administration user**, I want to see only rows for schools I am
authorised for, so that I do not see data outside my authority.
Acceptance criteria:
- For each candidate row whose class is found in the class master, the school
  access authority check (SGM527) is run with my internal user number and the
  class's school number.
- Rows for which the check does not return 'Y' are omitted from the list without a
  message.
- Rows whose class is not found in the class master are kept (no authority check is
  applied to them).

### US-007 | See the customer display name (business name, else personal name)
As a **school administration user**, I want a meaningful name on each row, so that
I can identify the sponsoring customer.
Acceptance criteria:
- If the customer has a business name, it is shown.
- If the customer has no business name, the personal name is built from the
  customer's first, last and maiden name parts and shown.
- If the customer number is not found in the customer master, the name is left
  blank on the row.

## Epic 4: Display Constraints and Exit

### US-008 | Understand how the list is loaded and bounded
As a **school administration user**, I want to be aware of the list's limits, so
that I interpret what I see correctly.
Acceptance criteria:
- A search reads the list source to end of file and loads every accepted row (the
  10-row page-size comparison does not stop the read).
- The subfile is declared to hold 11 rows with a 10-row display page; up to 10
  rows are shown on one screen.
- The roll-up key re-runs the list load but adds no rows to a list that has
  already been loaded (no visible effect).
- What happens when the accepted rows exceed the declared subfile capacity is not
  determinable from the staged source.

### US-009 | Leave the module without changing any data
As a **school administration user**, I want the module to be read-only, so that
using the enquiry can never alter corporate sponsor data.
Acceptance criteria:
- The module opens every database file input-only and writes no records.
- The Return command (Cmd 01) ends the program at any point with no update.

### US-011 | Open the per-student detail enquiry from a list row
As a **school administration user**, I want to see the students behind a sponsor
batch, so that I can check who is in the batch without leaving the enquiry.
Acceptance criteria:
- Typing 'I' in the selection cell of a list row opens the detail enquiry screen
  ("Corporate Sponsor Student Details") with the row's batch, customer and name as
  the header.
- The detail subfile lists one row per sponsor record of that batch: student #,
  student name, school number, class # and course unit name (students whose class
  or unit is not found show blank school/unit values).
- Cmd 01 on the detail screen returns to the list.
- Any other character typed in the selection cell is cleared without effect.

### US-012 | Return the selected batch when the module runs in method mode
As a **system integrator** calling the program in method mode ('M') (the parent
module S629), I want to select a row and have its batch number returned, so that I
can continue with the chosen batch.
Acceptance criteria:
- When the module is called with mode 'M', the 'X' = Select prompt is shown and
  the selection cell of changed rows requires an entry (display file data check).
- Selecting a row with 'X' adds the row's batch number to the batch parameter and
  ends the program; the caller (which zeroed the parameter before calling)
  receives the selected row's batch number.
- In enquiry mode ('I', the menu path) the 'X' selection has no effect and no
  batch number is returned to the controller.

## Known Gaps and Business Risks

- No entry authorisation exists in the staged entry point (no SGM580/GETUSR);
  access is governed by the calling menu and IBM i object authority.
- The school authority filter (SGM527) is silent and asymmetric: rows for classes
  not found in the class master pass through unchecked, while rows for found
  classes are dropped without explanation when the user lacks school authority.
- A user with no menu user profile record runs with internal user number zero; the
  downstream effect on the SGM527 check is "Unable to determine from source code."
- Batch number mode shows at most one row per batch number and extends into
  successive batch numbers beyond the requested one; this is very likely a defect
  for a "batch enquiry" and its intent is "Unable to determine from source code."
- The list load reads to end of file but the subfile is declared for only 11
  rows; what happens when the accepted rows exceed that capacity is "Unable to
  determine from source code.", and the roll-up key adds no rows to an
  already-loaded list.
- The first screen always shows an empty list: the only pre-display load path is a
  RELOAD command tag that is not defined on the display file (unreachable).
- The "Now Searching on.." description text and the key pick screen descriptions
  are copied from a data area that is never written in the staged listing; the
  displayed text is "Unable to determine from source code."
- File definitions for SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS and SGMCCU are not
  staged; layouts are documented from program usage and the sibling S629 set.
- The staged RPG is a compiled listing without a control specification section and
  without work-field description specifications; the DSPF listing carries no keyed
  entries for the subfile record number fields; declared messages/data areas and
  work-field attributes are "Unable to determine from source code."

## Considerations for Modernisation

- Add an explicit entry authorisation consistent with the sibling maintenance
  module, or document menu/object-authority-only access as the intended model.
- Make the list load and the subfile agree: the load reads to end of file while
  the subfile holds 11 rows -- either bound the load to the capacity with a
  "more rows exist" indicator, or add real paging (the roll-up / row-counter
  logic as coded does not page).
- Correct the batch mode list build to return all rows of the requested batch only,
  and load the list on first display (or make the pre-display load path reachable)
  instead of opening an empty list.
- Surface the school authority filtering (count of hidden rows or a hint) instead
  of silent row drops.
- Fail or warn at entry when the signed-in user has no menu user profile record.
