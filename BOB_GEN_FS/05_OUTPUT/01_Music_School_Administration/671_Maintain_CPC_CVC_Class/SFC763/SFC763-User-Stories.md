# Maintain CPC/CVC Class

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 | Screen
SFC763FM
Version 2.0 | December 2026

Every story below is traced from the staged source of the module (the CL
controller, the interactive program and the display file). Behaviour that the
source does not prove -- principally what the two called programs, the class
search and the class control maintenance programs, do -- is stated as
"Unable to determine from source code." rather than assumed.

---

## Metadata

| Field | Value |
|---|---|
| Module | Maintain CPC/CVC Class (S671) |
| Primary Program | SFC763 (OPM RPG, 133 staged lines) |
| Controller | SFC763CL (CL, 31 staged lines) |
| Display file | SFC763FM (24 x 80, one record format) |
| Called out for the real work | SFC765 (View Class In Control search), SFC764 (class control maintenance) -- both Not found (no staged source) |
| Batch job | None: the module never submits a job |
| Menu | Music School Administration, option S671 "Maintain CPC/CVC Class" (option number not confirmed from source) |
| Business Area | Licensee / Satellite operations -- class control |
| Primary Users | Licensee and satellite administration users (school user group 'SCH', minimum access level 1) |
| Data written by this module | Nothing: all files are read-only |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC763CL.CLP, SFC763.RPG, SFC763FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the class control panel (with the entry access check) |
| Epic 2: Getting To The Right Class | US-002, US-003 | Rolling through the class-control list; searching with View Class In Control |
| Epic 3: Accepting A Class For Maintenance | US-004, US-005 | The four checks before acceptance; handing the class to the maintenance program |
| Epic 4: Leaving The Module | US-006 | Return, and what is (not) left behind |

---

## How to Access This Module

The module is reached from the Music School Administration menu as option
"Maintain CPC/CVC Class" (S No 671; option number not confirmed from source).
The controller checks the signed-on user with the shared school-user authority
program before anything is displayed: education/school group 'SCH', minimum
access level 1, program name 'SFC763'. A result other than 'OK' ends the
module silently -- no panel and no message.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Maintain CPC/CVC Class (S671) | SFC763CL |

Panel once open (green-screen headings, exactly as coded): 'SFC763' at row 2
column 2, the licensee system name at row 1 column 18, the title "Maintain
Licensee Class Control" at row 2 column 18, "Date:" and the date at the top
right, "Time:" and the time below it, the "Class#..:" label at row 9 column 22
with the keyable class number next to it and the course unit in pink beside
that, a red error line at row 19, the control line at row 21, and the command
legends at row 22: "Cmd 01 = Return", "Cmd 02 = ViewClassInControl" and, in
red, "Cmd 07 = Accept".

---

## Epic 1: Access

---

### US-001 | Open the Maintain CPC/CVC Class Panel

**As a** licensee or satellite administration user,
**I want to** open the "Maintain Licensee Class Control" panel,
**so that** I can select one class and open its class control record for
maintenance.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed on and choose menu option "Maintain CPC/CVC Class", then
  my user id is checked with the shared school-user authority program as group
  'SCH', minimum level 1, program 'SFC763'.
- Given that check returns anything other than 'OK', then the module ends
  immediately and nothing is displayed by this module; any explanation the
  operator sees comes from the authority program itself: Unable to determine
  from source code.
- Given the check passes, then the panel is displayed with the licensee system
  name and the bottom control line taken from the menu control record (key
  value 1), the date captured once at open time, and the clock time.
- Given the menu control record cannot be read, then no message is issued and
  the panel is still displayed, with those two control lines without their
  values.
- Given the panel is displayed, then the class number field is the only field
  I can key in, and no data has been changed by merely opening the module.
- Given I open the panel and press no command key, then the module keeps
  showing the panel; there is no time-out and no automatic exit.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-005, BR-021 --
Business Rules Wiki section 4.

#### User Interface

**Screen:** SFC763FM, record SCRN1, 24 rows by 80 columns, with the Roll Up and
Roll Down keys enabled, the panel kept on screen between passes so that
redisplay does not flicker, and the panel marked printable although nothing in
this module prints.

Row 1: 'SFC763' (col 2, white), system name (col 18, reverse image), "Date:"
(col 65) and the century-inclusive date (col 71, yellow, high intensity).
Row 2: title "Maintain Licensee Class Control" (col 18), "Time:" (col 65) and
the time (col 71, yellow). Row 9: "Class#..:" (col 22), the class number field
(col 32, 8 digits, zero-suppressed display, yellow) and the course unit (col
42, pink). Row 19: the 60-character red error line. Row 21: the control line
(underlined). Row 22: "Cmd 01 = Return" (col 2), "Cmd 02 =
ViewClassInControl" (col 29), "Cmd 07 = Accept" (col 65, red, high intensity).

---

## Epic 2: Getting To The Right Class

---

### US-002 | Step Through The Class-Control List With The Roll Keys

**As a** licensee or satellite administration user,
**I want to** step class by class through the class-control list,
**so that** I can work along a run of classes without having to remember their
numbers.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the panel is displayed, then pressing the Roll Up key puts the next
  class number from the class-control list in the class number field and the
  course unit belonging to that record beside it.
- Given the end of the class-control list is reached, then Roll Up wraps round
  and shows the first record of the list.
- Given the panel is displayed, then pressing the Roll Down key puts the
  previous class number and its course unit on the panel.
- Given the start of the class-control list is reached, then Roll Down wraps
  round and shows the last record of the list.
- Given I have typed a class number and then press a roll key, then the roll
  starts from the list's own position, not from the number I typed; the first
  roll after entering the module shows the first record of the list.
- Given the list is empty or a read fails, then no message is shown: the class
  number field simply keeps or receives the last value read from the list.
- Given a roll key has been used, then the class number on the panel is a real
  class-control entry, but the four acceptance checks are not run at that
  point; they only run on Accept.

Note on direction: Roll Up moves forward through the list and Roll Down moves
back, which is the opposite of the usual reading of those two keys (Business
Rules BR-011, BR-012). Reported exactly as the source behaves.

**Business Rules Covered:** BR-011, BR-012, BR-013, BR-014 -- Business Rules
Wiki section 4.

---

### US-003 | Pick The Class With View Class In Control (Cmd 02)

**As a** licensee or satellite administration user,
**I want to** search for the class instead of typing or scrolling for it,
**so that** I can find the right class quickly when I do not know its number.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given the panel is displayed, then pressing Cmd 02 ("Cmd 02 =
  ViewClassInControl") calls the class-control search program, passing it my
  internal user number and the class number currently on the panel.
- Given the search returns zero (nothing chosen), then the panel is redisplayed
  unchanged and nothing else happens.
- Given the search returns a class number, then that number is placed on the
  panel and the module hands the class straight to the class control
  maintenance program -- the blank / exists / being-voided / already-ended
  checks are not run on this route.
- Given the search program is running, then what it lists, how it filters the
  classes for my user and whether it can be cancelled: Unable to determine from
  source code (the search program is not staged).
- Given the search route was used, then the course unit beside the class number
  is whatever the class-control list last supplied, because this module does
  not refresh it from the search result.

**Business Rules Covered:** BR-015, BR-016, BR-014 -- Business Rules Wiki
section 4.

---

## Epic 3: Accepting A Class For Maintenance

---

### US-004 | Have The Class Checked Before It Is Accepted

**As a** licensee or satellite administration user,
**I want to** be told when the class I pointed at cannot be maintained,
**so that** I do not waste time trying to maintain a class that is missing,
being voided or already finished.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 07 (Accept) with no class number on the panel, then I see
  "Class# cannot be blank !" on the red line, the class number field is
  highlighted, the cursor is put back in it and the class is not sent for
  maintenance.
- Given I press Cmd 07 with a class number that is not in the licensee class
  master, then I see "Class# is not exist, please check !" and the same
  follow-up.
- Given I press Cmd 07 with a class whose status is the being-voided status,
  then I see "Class record BEING VOIDED......." and the same follow-up.
- Given I press Cmd 07 with a class whose end date is today or earlier, then I
  see "Class# is ENDED, please check !" and the same follow-up.
- Given the class has no end date recorded, then it counts as not ended and is
  allowed through.
- Given the checks pass, then no success message is shown; the class is simply
  sent for maintenance.
- Given the panel has been open since before midnight, then "today" for the
  ended-class test is still the date the panel was opened.
- Given an earlier refusal is on the screen and I press a key that passes, then
  the old refusal is cleared before the panel is shown again.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010 --
Business Rules Wiki section 4.

---

### US-005 | Hand The Class To The Class Control Maintenance Program

**As a** licensee or satellite administration user,
**I want to** open the chosen class's class control record for maintenance
from this panel,
**so that** I can change it without hunting for another menu option.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given Cmd 07 is pressed and all four checks pass, then the class control
  maintenance program is called with the class number and my internal user
  number.
- Given Cmd 02 returns a class number, then the same maintenance program is
  called with the same two values, without the four checks being run first.
- Given the maintenance program returns, then the panel is shown again with the
  class number still on it, so I can carry straight on with the next class;
  the panel keeps its previous appearance instead of being rebuilt.
- Given the maintenance program changes (or refuses to change) the class, then
  this module reports nothing about the outcome and tests no return value; what
  the program actually does is Unable to determine from source code.
- Given I have been working in the module, then it has itself written, updated
  or deleted no class data: every file it opens is read-only.

**Business Rules Covered:** BR-016, BR-017, BR-018, BR-019 -- Business Rules
Wiki section 4.

---

## Epic 4: Leaving The Module

---

### US-006 | Return From The Module With Nothing Left Running

**As a** licensee or satellite administration user,
**I want to** leave the module with one key at any point,
**so that** I can be sure nothing has been started, printed or queued behind
my back.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 ("Cmd 01 = Return") at any point, then the panel closes,
  the controller ends and I am back at the menu.
- Given I leave with Cmd 01, then no confirmation is asked for, because the
  module holds nothing to lose: no work file, no override, no printed output.
- Given I leave at any point, then no batch job was ever submitted by this
  module and no "job queued" message was ever sent.
- Given I press a key that is not Cmd 01, Cmd 02, Cmd 07, Roll Up or Roll Down,
  then the module does not treat it as an exit: the panel is redisplayed (with
  the acceptance checks run if the class number is present).
- Given the maintenance program was the last thing called, then Cmd 01 still
  works normally after returning from it.

**Business Rules Covered:** BR-019, BR-020, BR-021 -- Business Rules Wiki
section 4.

---

## Known Gaps and Business Risks

| # | Gap or risk | Affects |
|---|---|---|
| G1 | The Cmd 02 search route goes straight to maintenance without the four checks (US-003 vs US-004) | A class that is missing, being voided or already ended can reach the maintenance program |
| G2 | No outcome is reported after the maintenance program runs (US-005) | Operators cannot tell whether anything changed; no support trail |
| G3 | The course unit beside a typed class number can belong to a different class (US-002, US-003) | Wrong-looking data on screen next to the class being maintained |
| G4 | Roll keys ignore the typed class number, and the two roll directions are reversed from convention (US-002) | Missed classes in a run; operator confusion |
| G5 | The ended-class test uses the date the panel was opened (US-004) | A class that ends today can still be opened on a panel left open overnight |
| G6 | No licensee/school restriction inside the module; the user number is only passed through (US-001, US-005) | Any authorized user can attempt any class; protection, if any, is inside unstaged programs |
| G7 | A missing menu control record, a refused authority check and an empty search result are all silent (US-001, US-003) | "The option did nothing" support cases with no diagnostic |
| G8 | The screen shows no legend for the two roll keys and no legend for what happens after Accept | Trainability of the panel |

---

## Considerations for Modernisation

- **One route to a class, with the same checks on every route.** The panel's
  three ways of arriving at a class (typed number, roll keys, search) produce
  three different levels of checking and two different levels of data
  freshness. A single class picker that always reloads the class and its course
  unit together closes G1, G3 and G4 in one change.
- **Report the outcome of the maintenance step.** The story that matters to
  the operator -- "did the class change?" -- is currently unanswered. A
  returned status should be shown on the panel.
- **Say why access was refused.** Two of the three silent paths (authority
  refusal, missing menu control record) are one-line fixes with a large support
  benefit.
- **Scope the class list to the user's licensees explicitly**, and state in the
  design whether that scoping belongs in the panel or in the picker service.
- **Preserve the good parts:** the module writes nothing, so it can be lifted
  onto a new front end without touching data; and it keeps the operator in the
  panel between classes, which is the workflow users actually want when they
  maintain a run of classes.
- **Naming:** "CPC/CVC Class" (menu), "Maintain Licensee Class Control"
  (screen) and "Liceesee Class Control Maintenance" (program header) describe
  the same thing three ways, and the expansion of CPC and CVC is nowhere in the
  staged source: Unable to determine from source code.
