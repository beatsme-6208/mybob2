# Licensee/Satellite Course Unit Enquiry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Course Unit Enquiry module (SFC773CL/SFC773, menu option
S682) from the perspective of the people who use it. Stories are written in
plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Behaviour is documented exactly
as the staged source implements it; where the staged source makes a capability
effectively unreachable, that is stated in the acceptance criteria.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Course Unit Enquiry (S682) |
| Primary Program | SFC773 |
| Control Program | SFC773CL |
| Screen | SFC773FM (list screen + detail screen) |
| Document Standard | Business View v2 |
| Related documents | SFC773-Business-Rules-Wiki.md, SFC773-ERD.md, SFC773-Complete-Functional-Specification.md |

---

## Theme 1: Browsing the Assignment List

### US-01 Browse all licensee/satellite course unit assignments

As a Yamaha administrator I want to see the full list of course units
assigned to licensee/satellite schools so that I can check which units a
licensee is set up to run.

Acceptance criteria:

- Entering the module from menu S682 shows the list from the first record,
  sorted by licensee ID and then course unit.
- Each row shows: a selection flag column, the licensee ID, the course unit,
  the course unit description, the course unit name, the course code, the
  course level and the course type.
- The list shows 14 rows per page.
- Pressing the rollup key loads the next 14 rows.
- If the unit description cannot be found in the course unit master, that
  cell is shown blank and the row is still listed.
- If the search matches no records, the list area is empty and no error
  message is shown.
- The screen shows the current date, time and controller identifier in the
  header, and a legend of available commands at the bottom.

### US-02 See course detail inline in the list

As a Yamaha administrator I want the course name, code, level and type to
appear on the same row as the licensee and course unit so that I can assess
the assignment without opening another screen.

Acceptance criteria:

- The row displays the course unit name (12 characters), the course code
  (10 characters), the course level (2 digits) and the course type
  (1 character) taken from the mapping record.
- The course unit description (30 characters) is looked up from the course
  unit master by the course unit code and shown on the same row.

### US-07 Leave the enquiry screen at any time

As a user I want to end the enquiry with one key so that I can get back to my
menu quickly.

Acceptance criteria:

- Pressing F1 (Cmd 01 = End) on the list screen ends the module and returns
  to the caller.
- Pressing F1 on the detail screen (Cmd 01 = Return) returns to the list
  without losing the list contents.

---

## Theme 2: Helper Search Screens

### US-03 Launch the Franchise ID search screen

As a Yamaha administrator I want to open the Franchise ID (licensee/
satellite school) search screen from the list so that I can look up licensee
identifiers.

Acceptance criteria:

- Pressing F2 (Cmd 02 = Franchise ID) opens the Licensee/Satellite School
  Enquiry screen (SFC667) for the user to search licensee/satellite schools.
- When the user returns without a selection (cancel), the Licensee search
  field is reset to zero and the full list is reloaded.
- When the user returns with a selection, the list is re-displayed. Note:
  the staged source does not copy the selected identifier into the search
  field, so the list content is unchanged after a selection (see BR-007).

### US-04 Launch the YMA Course Unit search screen

As a Yamaha administrator I want to open the YMA Course Unit search screen
from the list so that I can look up course unit codes and names.

Acceptance criteria:

- Pressing F3 (Cmd 03 = YMA Course Unit) opens the Course Unit Search screen
  (SGM551) for the user to search course units.
- When the user returns without a selection (cancel), the Course Unit search
  field is reset to blank and the list is reloaded.
- When the user returns with a selection, the list is re-displayed. Note:
  the staged source does not copy the selected unit into the search field,
  so the list content is unchanged after a selection (see BR-008).

---

## Theme 3: Record Detail and Selection

### US-05 View the full detail of a mapping record

As a Yamaha administrator I want to open the detail of a specific
licensee/satellite and course unit assignment so that I can see the
franchise description, the full course details and who created and last
updated the record.

Intended behaviour (as designed in the staged source):

- Typing I in the selection column of a row and pressing Enter opens the
  detail screen (SCRN4, titled SFC773-2).

Acceptance criteria:

- The detail screen shows the licensee ID and the franchise description
  from the licensee/satellite master (blank when the master has no record).
- The detail screen shows the course unit, its description (from the course
  unit master, blank when not found), the course unit name, the course code,
  the course level and the course type.
- The audit block shows: Created By (user ID plus resolved user name) and
  Create Date/Time; Last Updated By (user ID plus resolved user name) and
  Last Update Date/Time. Dates are displayed in DD/MM/YYYY form.
- User names are resolved from the school user master; when no user record
  exists, the name is shown blank.
- F1 (Cmd 01 = Return) returns to the list.

Reachability caveat (static analysis of the staged source): the subfile
"changed" indicator is raised by typing any selection code, and the program
reloads the list (wiping the typed code) before it processes selection
codes. As staged, the detail screen is therefore not reachable by normal
user input; live-system verification is recommended (see BR-011).

### US-06 Select a row and pass it to a calling program (reserved)

As a calling program (for example a screen that needs the user to pick one
licensee/satellite course unit) I want the user to mark a row X and have the
module return that row's licensee ID and course unit so that I can continue
with the user's choice.

Acceptance criteria:

- This capability is only active when the module is started with a licensee
  ID other than 999 (select mode): the legend then shows "X-Select Code".
- With select mode active, typing X in the selection column of a row and
  pressing Enter ends the module and returns the row's licensee ID and
  course unit to the caller.
- Menu S682 always starts the module with 999, so from the menu this
  capability is not available; no staged caller uses a non-999 start value.
- The same reachability caveat as US-05 applies: as staged, a typed X is
  wiped by the list reload before the selection is processed (see BR-011).

---

## Out of Scope (behaviours this module does not have)

- No update or delete of any data (read-only module).
- No authorization check inside the module (no SGM580 / GETUSR call); access
  is controlled by menu availability.
- No message or alert of any kind (no error format on the display file).
- No backward paging and no "back to top" on the list.
- No re-search from the on-screen "Start at Licensee Id/Course Unit" fields
  by pressing Enter (see BR-006).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial business-view release, reverse-engineered from staged source (SFC773CL.CLP, SFC773.RPG, SFC773FM.DSPF) |
