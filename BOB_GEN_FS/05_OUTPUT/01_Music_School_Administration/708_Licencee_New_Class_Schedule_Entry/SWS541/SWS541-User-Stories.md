# Licencee New Class Schedule Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licencee
New Class Schedule Entry module (SWS541CL/SWS541) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Where the staged source cannot prove a behaviour, the criteria say exactly
"Unable to determine from source code." (The add, existing-record and view
programs SWS542, SWS543 and SWS550 are not staged; their screens are
black-box here.)

---

## Metadata

| Field | Value |
|---|---|
| Module | Licencee New Class Schedule Entry (S708) |
| Primary Program | SWS541 |
| Controller | SWS541CL |
| Display file | SWS541FM |
| Batch job program | none -- no job is submitted; the entry screen, the lookups and the dispatch run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- web class schedule (licencee variant of the SWS5xx web schedule family) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SWS541CL.CLP, SWS541.RPG, SWS541FM.DSPF (staged); SGMWSD.pf and SGMWSDL6.lf (staged definitions); SFC667 source (staged, interface read only) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Selecting the Scope | US-002, US-003, US-004 | Web Upload Yr/Mth, franchise and licencee school, including the Cmd 02 store search |
| Epic 3: Viewing and Entering the Schedule | US-005, US-006 | Cmd 03 view of the active schedule; Accept dispatch to add or existing-record screen |
| Epic 4: Validation Feedback | US-007 | Clear error messages and field locks on every screen pass |
| Epic 5: Exiting | US-008 | Return to the menu at any time |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licencee New Class Schedule Entry" (S No 708; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SWS541').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SWS541CL |

---

## Epic 1: Access

---

### US-001 | Open the Licencee New Class Schedule Entry Screen

**As a** school administration user,
**I want to** open the "Licencee New Class Schedule Entry" screen,
**so that** I can enter or view a new class schedule for a licencee (franchise) school for web publication.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked
  against the school user group with minimum access level 1 for program
  'SWS541'; if the check does not return OK, the module ends immediately
  (the failure presentation is the shared check program's own; the
  controller itself shows nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job:
  no batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SWS541' at
  row 1, the reverse-video title "LICENCEE Web New Classes Schedule-Entry"
  at row 2, the current date beside "Date:", a "Time:" area (which is never
  filled -- see Known Gaps), the "Web Upload Yr/Mth..:" field, the
  "Franchise ID.......:" field, the "School / Store ....:" field, the red
  error line on row 20, and the legends 'Cmd 01 = Return',
  'Cmd 02 = Srch Store', 'Cmd 03 = View Active Records' (row 22) and
  'Cmd 07 = Accept' (row 23, red).
- Given the screen opens, then the Web Upload Yr/Mth field is pre-filled
  with the current year-month (YYYYMM); the Franchise ID and School/Store
  fields start blank; the franchise and school description areas start
  blank; the error line is blank.
- Given the screen opens, then the two control lines (rows 1 and 21) are
  filled from the menu control record (a miss does not stop the run).
- Given I am on the screen, then nothing is written to any master file by
  this screen itself: schedule rows are created or changed only on the
  downstream add/existing-record screens (SWS542/SWS543, not staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date and current month pre-loaded) -- Business Rules
Wiki sections 4 and 9

#### User Interface

**Screen:** Licencee New Class Schedule Entry (record SCRN1, 24 rows by 80
columns). (green-screen title: 'LICENCEE Web New Classes Schedule-Entry')

Row 1: 'SWS541' at column 2 (white), the control line at column 18 (reverse
video), "Date:" at column 65, the current date at column 71 (dd/mm/yyyy,
yellow high intensity). Row 2: the reverse-video title at column 18,
"Time:" at column 65 and the time area at column 71 (yellow; never filled).
Row 7: 'Web Upload Yr/Mth..:' at column 13, the 6-digit month field at
column 34 (zero-decimal, input, protected and reversed while the month
error is shown), '( YYYYMM )' at column 41. Row 9: 'Franchise ID.......:'
at column 13, the 3-digit franchise field at column 34 (yellow, protected
and reversed while the franchise error is shown), the franchise description
at column 38. Row 11: 'School / Store ....:' at column 13, the 3-digit
school field at column 34 (cyan, protected and reversed while the school
error is shown), the school description at column 38 (blue). Row 20: the
red error line at column 12 (60 characters). Row 21: the second control
line at column 2 (underlined). Row 22: 'Cmd 01 = Return' (column 2),
'Cmd 02 = Srch Store' (column 27), 'Cmd 03 = View Active Records' (column
52, pink). Row 23: 'Cmd 07 = Accept' at column 65 (red).

---

## Epic 2: Selecting the Scope

---

### US-002 | Set the Web Upload Year and Month

**As a** school administration user,
**I want to** set the web upload year/month for the schedule work,
**so that** the new class schedule is published against the correct month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the Web Upload Yr/Mth field holds the
  current year-month, so the common case (entering this month's schedule)
  needs no keying.
- Given I leave the month blank (zero) and the header is validated, then
  "Web Upload Yr/Mth must not be blank !" is shown on the red error line,
  the month field is reversed and protected, and the screen re-displays.
- Given I key a value that is not a valid calendar month (for example a
  month part of 00 or 13), then "Web Upload Yr/Mth must be in YYYYMM
  format." is shown, the month field is locked and the screen re-displays.
  (The check is delegated to the shared date-check program SGM525, which is
  not staged; the rejection condition is proven by usage.)
- Given I key a month outside the allowed year range, then the year-range
  check (DAT506, not staged) rejects it and its own message is shown on the
  error line; the exact boundaries and the exact text are Unable to
  determine from source code.
- Given I key a month earlier than the current month, then "Past Month
  Schedule not allowed to View/Input !" is shown, the month field is locked
  and the screen re-displays.
- Given I key the current month, then the past-month check passes (only
  months strictly before the current month are rejected).
- Given any error is shown, then all field locks are cleared and the error
  line is blanked on the next screen pass.

**Business Rules Covered:** BR-004 (mandatory, YYYYMM format), BR-005
(year range), BR-006 (no past months), BR-014 (feedback on every pass) --
Business Rules Wiki section 4

---

### US-003 | Select the Franchise and the Licencee School

**As a** school administration user,
**I want to** key in (or search) the franchise and the licencee school the
schedule belongs to,
**so that** the schedule is attached to the correct franchisee school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Franchise ID blank (zero) and the header is validated,
  then "Franchise ID must not be blank !" is shown, the franchise field is
  locked and the screen re-displays.
- Given I key a franchise ID that does not exist in the franchise master,
  then "Franchise ID not exist, please check !" is shown, the franchise
  field is locked and the screen re-displays.
- Given I key a valid franchise ID, then the franchise description is shown
  beside the field.
- Given I leave the School/Store blank (zero) and the header is validated,
  then "School must not be blanks !" is shown, the school field is locked
  and the screen re-displays.
- Given I key a school that does not exist in the licensee school master
  under the keyed franchise, then "Licencee School/Store not exist, please
  check !" is shown, the school field is locked and the screen re-displays.
- Given I key a school that exists only under a different franchise, then
  the same "not exist" rejection applies (the lookup is by the combination
  of franchise and school).
- Given I key a valid school under the keyed franchise, then the school
  description is shown beside the field.

**Business Rules Covered:** BR-007 (franchise present and exists), BR-008
(school present and exists under the franchise) -- Business Rules Wiki
section 4

---

### US-004 | Search a Licencee School with Cmd 02

**As a** school administration user,
**I want to** look up a licencee school with Cmd 02 instead of keying the
numbers,
**so that** I pick the right franchise and school from a searchable list.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd 02 (Srch Store), then the shared franchise school
  search screen (SFC667) opens, showing a searchable list of
  licensee/satellite schools; the current Franchise ID is passed to the
  search. (The search screen itself belongs to SFC667 and is documented in
  that module.)
- Given I select a school in the search and return, then the selected
  school number is written into the School/Store field, the selected
  franchise is written into the Franchise ID field, and -- if the school is
  found in the licensee school master -- its description is shown beside
  the field.
- Given the search returns without a selection, then the Franchise ID and
  School/Store fields keep their previous values.
- Given the selected school cannot be found in the licensee school master
  at that point, then no error is raised immediately; the store is
  re-validated on the next header validation (US-007).
- Given the search returns, then as staged the flow continues into the
  header validation and the Accept dispatch (US-006) rather than
  re-displaying the entry screen; whether that fall-through was intended is
  Unable to determine from source code (see Known Gaps).

**Business Rules Covered:** BR-009 (Cmd 02 store search) -- Business Rules
Wiki section 4

---

## Epic 3: Viewing and Entering the Schedule

---

### US-005 | View the Active Schedule with Cmd 03

**As a** school administration user,
**I want to** view the active schedule for the keyed month, franchise and
school with Cmd 03,
**so that** I can check what schedule data is already there before
entering or amending it.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd 03 (View Active Records) with an invalid header (month,
  franchise or school failing US-002/US-003), then the validation error is
  shown and the view screen is not opened.
- Given I press Cmd 03 with a valid header, then the schedule viewing
  program (SWS550) opens, receiving my internal user number, the Franchise
  ID and the School/Store. The contents and checks of the view screen are
  Unable to determine from source code (SWS550 is not staged).
- Given the view screen returns, then as staged the flow continues into the
  header validation and the Accept dispatch (US-006); whether the user
  should simply return to the entry screen instead is Unable to determine
  from source code (see Known Gaps).

**Business Rules Covered:** BR-010 (Cmd 03 view with prior validation) --
Business Rules Wiki section 4

---

### US-006 | Accept and Open the Add or Existing-Record Schedule Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) or Enter to proceed,
**so that** I reach the screen where the schedule for that month, franchise
and school is added or opened.

**Priority:** P0 -- Must Have | **Confidence:** High (dispatch rule) / Low
(downstream screens)

#### Acceptance Criteria

- Given I press Cmd 07 or Enter with an invalid header, then the first
  failing validation is shown (US-007) and no downstream screen is opened.
- Given I press Cmd 07 or Enter with a valid header, then the system looks
  up the WMT Class Schedule file by the combination of the Web Upload
  Yr/Mth, the Franchise ID and the School/Store.
- Given no schedule row exists for that combination, then the add program
  (SWS542) is opened, receiving my internal user number, the month, the
  franchise, the school and the flag 'A'. The add screen itself is Unable
  to determine from source code (SWS542 is not staged).
- Given at least one schedule row exists for that combination, then the
  existing-record program (SWS543) is opened, receiving my internal user
  number, the month, the franchise and the school. That screen is Unable to
  determine from source code (SWS543 is not staged).
- Given either downstream program is closed, then the entry screen is
  re-displayed with the same header values.
- Given this screen is in use, then the entry screen itself writes no data:
  all schedule row creation or amendment happens on the downstream screens
  (Unable to determine from source code -- programs not staged).

**Business Rules Covered:** BR-011 (accept dispatch), BR-013 (read-only
entry screen) -- Business Rules Wiki section 4

---

## Epic 4: Validation Feedback

---

### US-007 | See Clear Validation Feedback

**As a** school administration user,
**I want to** see exactly which field failed and why,
**so that** I can correct the entry without guessing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any header validation fails, then the message is shown on the red
  error line (row 20), only the failing field is reversed and protected
  (month for messages 01/02/09, franchise for 10/11, school for 04/06), and
  the screen re-displays with my input preserved.
- Given I correct the field and the screen is passed again, then all field
  locks are cleared and the error line is blanked before the next check
  runs.
- Given the validation is re-run, then the checks run in a fixed order:
  month blank, month format, month year range, month past, franchise blank,
  franchise exists, school blank, school exists -- the first failure is
  reported.
- Given I press a plain Enter (without Cmd 07), then the validation still
  runs, as do the Cmd 02 and Cmd 03 paths: errors are raised on every
  screen pass, not only on Accept.

**Business Rules Covered:** BR-004 to BR-008 (the checks and messages),
BR-014 (feedback on every pass) -- Business Rules Wiki sections 4, 6 and 10

---

## Epic 5: Exiting

---

### US-008 | Return to the Menu

**As a** school administration user,
**I want to** leave the module with Cmd 01,
**so that** I can get back to the menu without changing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any point on the entry screen, then the
  module ends immediately and returns to the menu; no validation, lookup or
  downstream screen is triggered.
- Given the module ends, then no file has been written by the entry screen
  (US-006).

**Business Rules Covered:** BR-012 (Cmd 01 cancels) -- Business Rules Wiki
section 4

---

## Known Gaps and Business Risks

- The downstream screens (SWS542 add, SWS543 existing-record, SWS550 view)
  are not staged: everything after the Accept dispatch -- what the user
  sees, what is validated there, which schedule rows and web publish/remove
  dates are written -- is Unable to determine from source code.
- The 'A'/'B' flag passed to SWS542 is proven as wiring (set to 'A' on the
  no-record path only) but its business meaning is Unable to determine from
  source code.
- The SGM525 month check and the DAT506 year-range check are not staged:
  the exact year-range boundaries and the DAT506 message text are Unable to
  determine from source code.
- The staged screen program has no per-school user authorization (the user
  access file declaration is commented out and the "not authorised" message
  is never used): a user can key any school number and is checked only for
  existence under the keyed franchise. Whether the downstream programs
  re-check scope is Unable to determine from source code; flagged as a
  business risk.
- As staged, Cmd 02 and Cmd 03 fall through into the Accept dispatch
  instead of re-displaying the entry screen after the lookup/view returns;
  the intended behaviour is Unable to determine from source code.
- The SFCSTR and SFCMST file definitions are not staged; the franchise and
  school descriptions shown on the screen come from fields whose meanings
  are inferred from the staged SFC667 source.

## Considerations for Modernisation

- A guided month/franchise/school picker (calendar control + franchise and
  school dropdowns fed by the same search used in Cmd 02) would remove the
  free-keyed 3-digit numbers and the five separate legacy date calls.
- An explicit "add new schedule" versus "open existing schedule" choice on
  Accept would replace the silent existence-based dispatch and make the
  fall-through after the lookups impossible.
- Restoring the per-school authorization (or documenting the downstream
  scope control) would close the flagged business risk.
- One shared validation service for the web schedule family (school SWS537
  and licencee SWS541) would retire the copy/paste residue visible in the
  staged source (commented-out file declarations, unused messages, dead
  code).
- Exposing the WMT Class Schedule (with its web publish/remove dates and
  the class-number logical file) through a standard API would let the web
  publication workflow be driven without the green-screen dispatch chain.
