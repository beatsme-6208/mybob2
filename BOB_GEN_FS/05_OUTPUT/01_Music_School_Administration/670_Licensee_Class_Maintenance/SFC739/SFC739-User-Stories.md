# Licensee Class Maintenance

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee
Class Maintenance module (SFC739CL/SFC739) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee Class Maintenance (S670) |
| Primary Program | SFC739 |
| Controller | SFC739CL |
| Helper programs | SFC746 (class search, staged), SFC738 (add, not staged), SFC748 (change, not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee / Satellite Class Administration |
| Primary Users | Authorized school administration users maintaining licensee/satellite classes (school user group, minimum access level 1, plus a licensee-access entitlement per class) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC739CL.CLP, SFC739.RPG, SFC739FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check and user identification) |
| Epic 2: Locating the Class | US-002, US-003 | Finding a licensee class by search or by typed class number, with verification |
| Epic 3: Licensee Scope | US-004 | Only touching classes of licensees the user is entitled to |
| Epic 4: Maintenance Actions | US-005, US-006 | Opening an active class in the change helper; adding a new class |
| Epic 5: Leaving the Module | US-007 | Returning to the menu; the retired void function |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee Class Maintenance" (S No 670; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SFC739'). After entry,
each class is additionally checked against the licensee user access list.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC739CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee Class Maintenance Entry Screen

**As a** school administration user authorized for licensee work,
**I want to** open the "Licensee/Satellite Class Maintenance" entry screen,
**so that** I can start finding, opening or adding a licensee class.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC739'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then my internal user number is resolved and
  carried into the entry screen, where it drives every later
  licensee-access check.
- Given the screen opens, then it shows the program reference 'SFC739', the
  module control line and the title "Licensee/Satellite Class Maintenance",
  the current date (day/month/year, century included) and time, the class
  number entry field, the red error line, the screen description line, and
  the command labels 'Cmd 01=Return', 'Cmd 02=SrchClass', 'Cmd 07=Accept'
  and 'Cmd 09=AddRec'.
- Given I am on the screen, then nothing is created or changed by simply
  being there: the entry program writes nothing itself.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (internal
user number), BR-003 (entry screen changes nothing), BR-015 (control lines,
date and time) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen (record SCRN1, 24
rows by 80 columns). (green-screen title: "Licensee/Satellite Class
Maintenance")

Row 1 shows the program reference 'SFC739' at column 2, the module control
line at column 18 (reverse video), "Date:" at column 65 and the current
system date at column 71 (yellow, dd/mm/yyyy display). Row 2 shows the title
at column 18 (reverse video) and "Time:" with the current time at columns 65
and 71 (yellow). Row 10 carries "Class Number.:" at column 15, the class
number entry field (8-digit, zero-suppressed, yellow) at column 30 and a
course display area at column 39. The red error line is at row 20 column 12.
Row 21 shows the screen description line (underlined) from column 2. Command
labels: 'Cmd 01=Return' (row 22 column 2), 'Cmd 02=SrchClass' (row 22 column
31), 'Cmd 07=Accept' (row 22 column 67, red) and 'Cmd 09=AddRec' (row 23
column 67, green).

---

## Epic 2: Locating the Class

---

### US-002 | Find a Licensee Class by Search

**As a** school administration user,
**I want to** search the licensee classes in a picker screen instead of
remembering a class number,
**so that** I can open the class I need reliably.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search helper
itself is documented from its staged source; its full filter layout belongs
to module S681)

#### Acceptance Criteria

- Given I press Cmd 02 (SrchClass) on the entry screen, then the licensee
  class search helper opens over the licensee class master with no
  franchise and no location pre-filter.
- Given I mark a class row for selection and confirm it in the helper, then
  the entry program re-reads that class; if the class exists, I am entitled
  to its licensee and its status is ACTIVE, the class-change helper opens
  for it directly.
- Given the class that came back does not exist any more, or it exists but
  is not ACTIVE, then the search screen simply re-opens and I must choose
  again (no message is raised on the entry screen for these two cases).
- Given the chosen class belongs to a licensee I am not entitled to, then
  the search loop ends and the entry screen re-appears with "You are not
  authorised to access this class.Pls check." on the red error line.
- Given I try to leave the search helper without selecting a usable class,
  then the caller receives no usable class number and re-opens the search:
  a plain "cancel back to the entry screen" is not visible in the staged
  source (see Known Gaps).

**Business Rules Covered:** BR-004 (search invocation and loop), BR-005
(active-only gate on the search path), BR-006 (licensee-access check) --
Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee class search helper (the SFC746 picker, documented in
full under module S681 "Licensee/Satellite Class Info Enq"). From this
module's side only the contract is visible: it is opened with no pre-set
filters and returns the licensee, location and class number of the row the
user marks for selection.

---

### US-003 | Enter a Class Number Directly and Have It Verified

**As a** school administration user,
**I want to** type a known class number on the entry screen and have it
checked immediately,
**so that** I can see straight away whether the class can be opened.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a class number and press Enter, then the class is verified
  and the screen redraws; the class is not opened until I press Cmd 07
  (Accept).
- Given the class number does not exist in the licensee class master, then
  "Class not exits, please check !" is shown on the red error line and the
  class number field is highlighted.
- Given the class exists but I am not entitled to its licensee, then
  "You are not authorised to access this class.Pls check." is shown and the
  field is highlighted.
- Given the class exists, is mine to touch, but its status is 'V'
  (voiding), then "Class record BEING VOIDED......." is shown.
- Given the class status is anything other than 'A' (active) or 'V', then
  "Class record not in ACTIVE status." is shown.
- Given a course display area sits beside the class number field, then note
  that this module never populates it: it always shows blank (see Known
  Gaps).

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-011 --
Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen. "Class Number.:" at
row 10 column 15; the 8-digit entry field at row 10 column 30 (zero-
suppressed, yellow; shown highlighted and cursor-positioned after an error);
the (never-filled) course display area at row 10 column 39; the red 60-
character error line at row 20 column 12.

---

## Epic 3: Licensee Scope

---

### US-004 | Only Touch Classes of My Own Licensee

**As a** franchise/satellite operations user,
**I want to** be blocked from classes of licensees I do not look after,
**so that** each licensee's class data stays under its own administrators.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any class is about to be read for maintenance -- whether found via
  the search helper or typed directly -- then my internal user number and
  the owning licensee of that class are checked against the licensee user
  access list.
- Given no access-list entry links me to that licensee, then the class is
  not opened and "You are not authorised to access this class.Pls check."
  is shown on the red error line.
- Given an access-list entry exists, then the check passes silently and the
  status rules (voiding/active) decide whether the class can be opened.
- Given I need access to another licensee, then this module offers no way
  to grant it: the licensee user access list is maintained elsewhere
  (outside this module).

**Business Rules Covered:** BR-002 (internal number carried everywhere),
BR-006 (the access rule itself) -- Business Rules Wiki sections 4 and 9

#### User Interface

No dedicated screen: the entitlement check runs behind the entry screen and
the search path; the only visible effect is the access error message.

---

## Epic 4: Maintenance Actions

---

### US-005 | Open an Active Class for Maintenance

**As a** school administration user,
**I want to** open a verified, active class in the class-change screen,
**so that** the class itself can be updated.

**Priority:** P0 -- Must Have | **Confidence:** Low (the change helper
SFC748 is not staged; what can be changed there cannot be documented)

#### Acceptance Criteria

- Given my entered class number passed all verification (exists, licensee
  access, not voiding, active) and I press Cmd 07 (Accept), then my
  internal user number and the class number are handed to the class-change
  helper, which presents the class for maintenance.
- Given I came via the search helper and the class passed the same checks,
  then the change helper opens for it directly without a further Cmd 07 on
  the entry screen.
- Given the class is not active (or is voiding), then it is never opened;
  the corresponding error message explains why.
- Given the change helper finishes, then I return to the entry screen.
- Given what the change helper lets me edit and which files it writes,
  that is Unable to determine from source code (SFC748 not staged).

**Business Rules Covered:** BR-009 (active-only), BR-010 (change handoff) --
Business Rules Wiki section 4

#### User Interface

**Screen:** class-change helper (SFC748) -- not staged: Unable to determine
from source code. This module's part is the entry screen handoff described
above.

---

### US-006 | Add a New Licensee Class

**As a** school administration user,
**I want to** add a new licensee class through the add screen,
**so that** new licensee/satellite classes can be registered.

**Priority:** P0 -- Must Have | **Confidence:** Low (the add helper SFC738
is not staged; its screens, fields and written files cannot be documented)

#### Acceptance Criteria

- Given I press Cmd 09 (AddRec) on the entry screen, then the add-class
  helper is invoked with my internal user number and a class number
  (received back from the helper).
- Given the add session ends, then control is meant to return to the entry
  screen; the exact hand-back mechanism is not visible in this program's
  source (the add-program is called from inside a loop with no visible
  exit): Unable to determine from source code.
- Given which fields a new class needs and which files the add writes, that
  is Unable to determine from source code (SFC738 not staged).
- Given the original program name of this module in its own header is "Add
  Licencee Class Master", the add function was this screen's founding
  purpose; the change and search routes were layered on afterwards.

**Business Rules Covered:** BR-012 (add handoff) -- Business Rules Wiki
section 4

#### User Interface

**Screen:** add-class helper (SFC738) -- not staged: Unable to determine
from source code. On this module's screen the command label 'Cmd 09=AddRec'
(row 23 column 67, green and highlighted) is the visible entry to the
function.

---

## Epic 5: Leaving the Module

---

### US-007 | Leave the Module; Voiding Is No Longer Offered

**As a** school administration user,
**I want to** leave the module cleanly, and to know that voiding a licensee
class is no longer available here,
**so that** I do not look for a retired function.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) on the entry screen, then the module ends
  and I am back at the menu; nothing was written, so nothing needs undoing.
- Given I look for a void or delete function on this screen, then there is
  none: the former Cmd 08 "Void Class + All detail" block is commented out
  of the program and its three messages ("Please specify CLASS# to Void !",
  "Class not in 'ACTIVE' status, not allowed to VOID !", "Class record had
  PROCESSED, not allowed to VOID !") can no longer be displayed.
- Given a class record is in 'V' (voiding) status, then this module only
  reports it ("Class record BEING VOIDED.......") and refuses to open it;
  whatever process drives voiding lives outside this module.

**Business Rules Covered:** BR-003 (entry program writes nothing), BR-013
(retired void), BR-014 (return) -- Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen. 'Cmd 01=Return' at
row 22 column 2 ends the module. No void key or void label exists on the
screen.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Add helper not staged | SFC738 is not in staging; the add-class screens, fields and written files cannot be documented. | US-006 |
| Change helper not staged | SFC748 is not in staging; what may be changed on an open class cannot be documented. | US-005 |
| Cmd 09 loop exit not visible | The add-program is invoked inside a loop with no visible exit in this program; how control comes back after an add session depends on the unstaged helper. | US-006 |
| Search cannot be refused outright | The caller re-opens the search helper until a valid, authorised, active class is returned; a plain cancel path is not visible. | US-002 |
| Void function silently retired | The former Cmd 08 void path is commented out; three message-table entries remain dormant. Modern replacement must decide the void requirement explicitly. | US-007 |
| Course display area never filled | The course-code display area beside the class number field is never populated by this program; it always shows blank. | US-003 |
| Entitlement maintenance lives elsewhere | Nothing in this module grants or removes licensee access; the licensee user access list is maintained outside it. | US-004 |
| Roll-up key defined but unhandled | The screen file defines a roll-up key (F8) that the program never processes; its effect is Unable to determine from source code. | US-001 |

---

## Considerations for Modernisation

1. **Stage or rebuild SFC738 and SFC748** so the add and change behaviour
   behind US-005 and US-006 can be specified and tested.
2. **Decide the fate of voiding** (retired Cmd 08) rather than leaving it
   commented out: either restore a documented void workflow or remove the
   dead code and its three dormant messages.
3. **Make lookups cancellable**: class search should allow returning
   without selection instead of looping.
4. **Expose entitlements as an admin function**: licensee access
   (who touches which licensee) deserves a supported maintenance path.
5. **Clean the screen**: remove the never-filled course display area and
   the unprocessed roll-up key; keep the command labels consistent with the
   four processed keys.
6. **Replace shared utilities** (SGM580, DAT508, DAT507, MENUCTL header
   text) with platform-native identity, date and label handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739FM.DSPF*
