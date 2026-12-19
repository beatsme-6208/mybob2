# Movement Txn Code Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Movement Txn Code
Enquiry module (SST612CL/SST612) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Movement Txn Code Enquiry |
| Module No | S576 |
| Primary Program | SST612 |
| Controller | SST612CL |
| Menu | Music School Administration (exact option number: Unable to determine from source code) |
| Business Area | Music School Administration -- Student Movement |
| Primary Users | School administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST612CL.CLP, SST612.RPG, SST612FM.DSPF (staged); SSTMOV.pf (shared staging) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Movement Txn Code Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Searching and Browsing Movement Txn Codes | US-002, US-003 | Locating and paging through the code library |
| Epic 3: Selecting a Movement Txn Code | US-004 | Marking and returning a code to the calling function |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is not confirmed from source code. The staged controller performs no in-program
authentication; access is enforced by the calling menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number: Unable to determine from source code) | SST612CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Movement Txn Code Enquiry module.

---

### US-001 | Secure Access to Movement Txn Code Enquiry

**As a** system owner,
**I want to** be sure that only users who can reach this menu option and have authority to
run the program can open the Movement Txn Code Enquiry module,
**so that** movement transaction reference data is only visible to authorised school staff.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given a user with authority for the program selects the menu option, when the system
  launches the module, then the Search For Movement Txn Code screen opens.
- Given a user without *USE authority for the program, when the menu option is run, then
  the IBM i system rejects the program call by object authority (no module screen is shown).
- Given the staged controller source, when inspected, then no SGM580 or GETUSR
  authentication call exists in it -- access control is enforced by the calling menu and
  IBM i object authority, not by an in-program check.

**Business Rules Covered:** BR-001 (no programmatic authentication in the staged entry point)

#### User Interface

No screen is presented during any access check. The module screen opens directly when the
program runs. (green-screen title: 'Search For Movement Txn Code', DDS record format: SCRN1)

---

## Epic 2: Searching and Browsing Movement Txn Codes

This epic covers how a school administration user finds movement transaction codes and
their movement rules.

---

### US-002 | Start the List at a Specific Movement Txn Code

**As a** school administration user,
**I want to** enter a start movement transaction code before the list is shown,
**so that** I can begin viewing the list at (or just after) the code I am interested in
instead of paging from the top of the library.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a start code that exists: when the list loads, then the description of that
  exact code is shown in the header line above the list and the list includes codes from
  that code upward.
- Given I enter a start code that does not exist: when the list loads, then the list starts
  at the first code higher than the value I entered and the header description is blank;
  no error message is shown.
- Given I leave the start code blank (zero): when the list loads, then the list starts at
  the first movement transaction code in the library.
- Given the module is opened from this menu (enquiry mode): when the list loads, then only
  codes flagged for display are shown; codes flagged off are not listed.

**Business Rules Covered:** BR-002 (enquiry mode lists display-flagged codes only), BR-007
(start code positions the list)

#### User Interface

**Screen:** Search For Movement Txn Code (green-screen title: 'Search For Movement Txn
Code-', DDS record format: SCRN1). The 'Start at Movement txn code :' entry field is on row
4, column 35 (2-digit numeric). The header description field (up to 40 characters, pink)
is on row 4, column 39.

---

### US-003 | Browse and Page Through the Movement Txn Code List

**As a** school administration user,
**I want to** see the movement transaction codes with their movement rules in a paged
list, and page forward through the library,
**so that** I can review all the movement types and understand, for each code, how many
months backward and forward movement is allowed, the allowed gap, whether movement to
another school is possible, and whether an exit reason is required.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is displayed: when I look at the list, then each row shows the
  selection marker column, the code, its short name, its description, months backward
  (blue), months forward (pink), months gap (pink), the "to other school" flag, and the
  "exit reason" flag.
- Given a full page: when I press the Roll-Up key, then the next page of up to 14 rows is
  loaded.
- Given the last page has been reached: when I press the Roll-Up key, then nothing happens
  -- the key is inoperative at the end of the file and there is no wrap-around.
- Given there is no roll-down key: when I want to see an earlier part of the list, then I
  must enter a new start code and press the Change key to reload the list from that code.
- Given I press the Change key: when the subfile reloads, then it is cleared first and
  refilled from the current start code.
- Given I press Cmd01 (End): when the module ends, then I return to the calling menu.

**Business Rules Covered:** BR-008 (14-row forward-only pages), BR-009 (Change key reloads
from current start code), BR-010 (list columns show movement rule attributes)

#### User Interface

**Screen:** Search For Movement Txn Code (green-screen title: 'Search For Movement Txn
Code-', DDS record format: SCRN1, subfile: SCRN2). The list header row (row 7, underlined)
reads: 'X Code Name Description - BkWard FWard Gap Sch ? - Reason ?'. The subfile rows
start at row 8. The footer (DDS record format: SCRN3) shows on row 24: 'Cmd 01 = End',
'Select with an ''X''' (blue), and 'Roll Keys to Page'.

---

## Epic 3: Selecting a Movement Txn Code

This epic covers how the user marks and returns a movement transaction code.

---

### US-004 | Select a Movement Txn Code

**As a** school administration user,
**I want to** mark a movement transaction code with an "X" and press Enter,
**so that** that code is returned to the calling function and the search ends.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I have marked one row with "X" and press Enter: when the system scans the list,
  then the marked code is returned as the selection result and the program ends.
- Given I press Enter with no row marked "X": when the system scans the list, then no code
  is returned and the screen simply redisplay.
- Given I have marked a row and press Enter: when the selection is processed, then any "X"
  marks on other rows are cleared in the display.
- Given the module was opened from this standalone menu: when I select a code, then the
  code is returned to the controller but no further screen or message displays the result
  -- the visible effect is only that the search ends and control returns to the menu.

**Business Rules Covered:** BR-004 (X selection returns the code and ends the search),
BR-006 (selection works in both modes under current source)

**Important Note for Business Owners:** The underlying program (SST612) is shared with
movement maintenance functions that call it in "maintenance mode". In those functions the
selected code is used directly. When this module is run standalone from its own menu, the
selected value is held only in a controller variable and never displayed again.

#### User Interface

**Screen:** Search For Movement Txn Code (green-screen title: 'Search For Movement Txn
Code-', DDS record format: SCRN1, subfile: SCRN2). The first column of each subfile row is
the selection marker (an "X" toggled by the user; shown in turquoise with a checkmark
attribute). Row 24 displays the hint 'Select with an ''X'''.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No in-program authentication | The staged controller has no authentication call. Protection depends entirely on the menu and IBM i object authority. | US-001 |
| Selection in standalone mode gives no visible result | In this module the selected code is returned but never shown. Users may expect confirmation that does not exist. | US-004 |
| No error for unknown start code | An invalid start code silently repositions the list; the user gets no feedback. | US-002 |
| Forward-only navigation | No roll-down key and no wrap; going back requires re-typing a start code. | US-003 |
| Display flag hides codes from enquiry users | Codes not flagged for display are invisible in this module though they are valid codes used by other functions. | US-002 |
| Maintenance-mode callers not confirmed from this source | The dual-mode design implies other callers (movement maintenance programs) but they are not named in the staged source of this module. | US-004 |
| Date utilities are shared dependencies | The header date display depends on shared CTLSRC utilities (DATE10, DAT507). | US-003 |

---

## Considerations for Modernisation

1. **Add an explicit access check or document role-based menu control.** Most modules in
   the system gate entry with an in-program authentication call; this module relies on
   object authority alone.

2. **Give selection a visible outcome in standalone mode.** Display the selected code and
   its full movement rule set in a confirmation panel, or drop the "X" affordance in
   standalone mode.

3. **Validate the start code and message the user.** Show a clear "code not found"
   message or auto-correct to the nearest code.

4. **Add bidirectional paging or free-text search.** A modern list would support scrolling
   both ways and searching by description rather than by 2-digit code position.

5. **Replace shared date utilities with built-in date handling** to remove the DATE10 and
   DAT507 dependencies.

6. **Separate the two calling modes.** Expose standalone enquiry and embedded selection as
   two documented entry points instead of a single mode flag shared across the system.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST612CL_Movement_Txn_Code_Enquiry\SST612FM.dspf*
