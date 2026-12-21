# Organization Studio Booking Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Organization Studio Booking Entry module (SPM990CL/SPM990) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Organization Studio Booking Entry (S700) |
| Primary Program | SPM990 |
| Controller | SPM990CL |
| Display file | SPM990FM |
| Batch job program | none -- no job is submitted; the entry screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization studio booking entry) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM990CL.CLP, SPM990.RPG, SPM990FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Choosing the School | US-002 | The school/store defaulted to the user's default school; per-school authorization |
| Epic 3: Keying the Booking | US-003, US-004 | Payer number (booked before) or customer number (first-time booking organization) |
| Epic 4: Validation Feedback | US-005 | Clear error messages and field locks on every keypress |
| Epic 5: Accept, Repeat, End | US-006, US-007 | Handoff to the studio booking detail screen; repeat for another booking or return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Organization Studio Booking Entry" (S No 700; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM990').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM990CL |

---

## Epic 1: Access

---

### US-001 | Open the Organization Studio Booking Entry Screen

**As a** school administration user,
**I want to** open the "Organization Studio Booking Entry" screen,
**so that** I can book a studio for an organization customer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM990'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SPM990' at
  row 1, the reverse-video title "Organization Studio Booking Entry" at row 2,
  the current date with century beside "Date:", a "Time:" area, the
  "School / Store#.:" field pre-filled with my default school, the payer and
  customer entry areas, the on-screen notes about monthly billing and the
  debit note, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search',
  'Cmd 03 = Customer Srch' (row 22) and 'Cmd 07 = Accept' (row 23).
- Given the screen opens, then the school/store field is pre-filled with my
  default school taken from my school access records (the row flagged as
  default); the school short name and description are shown beside it; the
  payer number, payer name, customer number, customer name and the linked
  customer number all start blank.
- Given the screen opens, then the control lines at rows 1 and 21 are filled
  from the menu control record (a miss does not stop the run); the current
  time is computed but the "Time:" area is never filled and always displays
  blank (see Known Gaps).
- Given I am on the screen, then nothing is written to any master file: this
  module only reads; the studio booking record itself is created on the next
  screen (program SPM999, not staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date, time and default school pre-loaded) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Organization Studio Booking Entry (record SCRN1, 24 rows by 80
columns). (green-screen title: 'Organization Studio Booking Entry')

Row 1: 'SPM990' at column 2, the control line at column 18 (reverse video),
"Date:" at column 65, the current date at column 71 (dd/mm/yyyy, yellow).
Row 2: the reverse-video title at column 18, "Time:" at column 65 and the
time area at column 71 (never filled, see Known Gaps). Row 4:
'School / Store#.:' at column 2, the 3-digit school/store field at column 20
(cyan under the lock), the school short name at column 24. Row 5: the school
description at column 23 (pink). Row 7: 'If Organization Booked Studio
Before, Retrieve Record By Payer Number:' (underlined, green) spanning rows
7-8. Row 8: 'Payer Number....:' at column 2, the 8-digit payer field at
column 20 (yellow, locked under the payer lock) and the payer name at column
29 (pink). Row 9: 'CustomerNumber..:' at column 2 (blue) and the linked
customer number at column 20 (9 digits). Row 11: 'For First Time Booking
Organization:' (underlined, green) spanning rows 11-12. Row 12:
'Customer Number.:' at column 2, the 9-digit customer field at column 20
(locked under the customer lock) and the customer name at column 30. Row 15:
'Notes:' and rows 16-19: the yellow billing notes (billing is on monthly
basis; print the DEBIT NOTE and send it to the organization from the 1st day
of the following month; proceed to cashiering with the DEBIT NOTE#; payment
modes CASH, NETS, CHEQUE). Row 20: the red error line at column 9. Row 21:
the second control line at column 3. Row 22: 'Cmd 01 = Return' (column 3),
'Cmd 02 = Payer Search' (column 30), 'Cmd 03 = Customer Srch' (column 59).
Row 23: 'Cmd 07 = Accept' at column 66 (red).

---

## Epic 2: Choosing the School

---

### US-002 | Choose the School or Store

**As a** school administration user,
**I want to** see my default school pre-filled and be able to change it to
any school I am authorized for,
**so that** the studio booking is entered against the correct school/store.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the school/store field holds my default
  school: the first of my school access rows flagged as default supplies it.
- Given I have no default-flagged row in my school access records, then the
  school/store field opens blank and the first pass of validation locks the
  field with "School not valid, please check !" until I key a valid school.
- Given I key a school/store that does not exist in the store table, then
  "School not valid, please check !" is shown and the school field is locked.
- Given I key a school that exists but is not in my school access records,
  then "You're not authorised for transactions for SCHOOL specify!" is shown
  and the school field is locked.
- Given the school passes both checks, then the school short name and full
  description are filled beside the field.

**Business Rules Covered:** BR-003 (default school), BR-004 (school exists
and user authorized) -- Business Rules Wiki section 4

#### User Interface

'School / Store#.:' at row 4 column 2; the 3-digit field at column 20 with
reverse video and cursor under the school lock indicator (indicator 21); the
school short name (8 characters) at column 24; the school description (40
characters, pink) at row 5 column 23. The error line is row 20 (red, column
9).

---

## Epic 3: Keying the Booking

---

### US-003 | Key In the Booking by Payer Number

**As a** school administration user,
**I want to** key in the booking by payer number when the organization has
booked a studio before,
**so that** the system can find the existing organization record, including
its linked customer number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a payer number, or press Cmd 02 (Payer Search, F2) to fill one
  through the payer selection program SPM064, then the payer name is looked
  up in the organization payer master and shown beside the field; the payer
  search screen itself is not staged: what it presents is Unable to determine
  from source code.
- Given I leave both payer and customer blank and press any key, then
  "Please input either by Payer Number or Customer Number only!" is shown
  and both number fields are locked.
- Given I fill both payer and customer and press any key, then "Input only
  allowed either by Payer or Customer Number only !" is shown and both
  number fields are locked.
- Given I key a payer number that does not exist in the organization payer
  master, then "Payer Number not exist, please check !" is shown and the
  payer field is locked.
- Given the payer is found, then the payer name is displayed and the payer
  record's linked organization customer number is shown in the
  "CustomerNumber.:" field; on accept this number becomes the customer number
  passed to the next screen.
- Note: as staged, the payer path runs the "organization customer" check a
  second time against the same file with the same key; the "This is not
  Organization Customer" message is unreachable on the payer path (see Known
  Gaps and BR-007).

**Business Rules Covered:** BR-005 (exactly one of payer/customer), BR-006
(Cmd 02 payer search), BR-007 (payer exists, linked customer number) --
Business Rules Wiki section 4

#### User Interface

'Payer Number....:' at row 8 column 2; the 8-digit field at column 20
(yellow, reverse video and cursor under the payer lock, indicator 22); the
payer name (40 characters, pink) at column 29. 'CustomerNumber..:' at row 9
column 2 (blue); the linked customer number (9 digits) at column 20. The
'Cmd 02 = Payer Search' legend is at row 22 column 30.

---

### US-004 | Key In the Booking by Customer Number (First-Time Organization)

**As a** school administration user,
**I want to** key in the booking by customer number when the organization is
booking a studio for the first time,
**so that** the booking can be created for the organization before a payer
record exists.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03 (Customer Srch, F3), then the customer number is
  first blanked and the customer alpha index search program (ARR830) is
  called with the allow-not-found option; if the search returns nothing (or
  I cancel), the field simply stays blank and the screen re-displays;
  otherwise the returned customer number fills the field and is validated on
  the same pass.
- Given I key (or search) a customer number that does not exist in the
  common customer file, then " Customer is not VALID, please check !" is
  shown and the customer field is locked.
- Given the customer exists but is not of the organization type (the
  customer type field must hold the code '5'), then "This is not
  Organization Customer, please check !" is shown and the customer field is
  locked. (The staged customer file definition documents this field as
  "Tourist (Y/N)"; the business meaning of '5' is Unable to determine from
  source code.)
- Given the customer already has a studio booking record (the customer number
  is in the existing studio booking customer table), then " This customer has
  record in StudioBooking, key in by Payer!" is shown and the customer field
  is locked: I must key in the payer number instead.
- Given the customer is valid, of the organization type, and has no studio
  booking record yet, then the customer name is shown beside the field and
  the entry is accepted for the handoff; on accept the customer name is
  copied into the payer name field for the next screen.

**Business Rules Covered:** BR-005 (exactly one of payer/customer), BR-008
(customer validation set), BR-009 (Cmd 03 customer search) -- Business Rules
Wiki section 4

#### User Interface

'For First Time Booking Organization:' at rows 11-12 (underlined, green);
'Customer Number.:' at row 12 column 2; the 9-digit field at column 20
(reverse video and cursor under the customer lock, indicator 23); the
customer name (40 characters) at column 30. The 'Cmd 03 = Customer Srch'
legend is at row 22 column 59.

---

## Epic 4: Validation Feedback

---

### US-005 | See Clear Validation Feedback

**As a** school administration user,
**I want to** get a clear message and a locked field whenever my input is not
acceptable,
**so that** I know exactly what to correct before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any check fails, then the message is shown on the red error line at
  row 20 and the affected field is shown in reverse video with the cursor
  placed on it; the screen re-displays with my input preserved.
- Given I press a key, then all checks run in source order -- school exists,
  user authorized for the school, exactly one of payer/customer, payer exists
  (payer path), customer exists, customer is of the organization type and
  customer has no studio booking record (customer path) -- so an error can
  appear on a plain Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given I press Cmd 07 (Accept) on a pass in which every check succeeded,
  then the booking is handed to the studio booking detail screen (see
  US-006).

**Business Rules Covered:** BR-004 to BR-008 (the full validation set and its
messages) -- Business Rules Wiki section 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). Field
locks: the school field (indicator 21), the payer field (indicator 22) and
the customer field (indicator 23) show in reverse video with the cursor while
locked. The locks are cleared before every display pass, so a corrected
re-entry shows no stale locks.

---

## Epic 5: Accept, Repeat, End

---

### US-006 | Accept and Proceed to the Studio Booking Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the studio booking detail
screen with my organization resolved,
**so that** I can enter the booking details for that organization.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM999 is not staged)

#### Acceptance Criteria

- Given all validations pass and I press Cmd 07 (F7), then the program
  resolves the handoff: on the payer path the customer number is set from the
  payer record's linked organization customer number; on the customer path
  the customer name is copied into the payer name (so the detail screen shows
  a payer name).
- Given the handoff resolves, then the studio booking detail program (SPM999)
  is called with, in order: the customer number, my internal user number, the
  customer name, the school short name, the school/store number, the payer
  number, the payer name, and a return key.
- Note: what the detail screen shows and what it writes (the studio booking
  record itself) is Unable to determine from source code (SPM999 not staged).

**Business Rules Covered:** BR-010 (accept handoff and parameter set) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 66 (red). After a clean
pass, pressing F7 leaves the screen for the detail program; there is no
confirmation message in the staged source.

---

### US-007 | Enter Another Booking or Return

**As a** school administration user,
**I want to** stay in the module to enter the next organization booking, or
return to the menu when I am done,
**so that** I can process several bookings in one session without re-entering
the menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the detail screen returns with the "end" return key ('KA'), then the
  module ends: nothing more is displayed and nothing is written.
- Given the detail screen returns with any other key, then the payer number,
  payer name, customer number, customer name and the linked customer number
  are all cleared and the first screen re-displays with the same school,
  ready for the next booking.
- Given I press Cmd 01 (Return, F1) at any time, then the module ends without
  ever calling the detail screen.
- Note: a further return key value ('TA', return to the first screen) is
  checked in the staged source, but that branch is unreachable dead code; as
  coded, every non-'KA' return clears the fields and re-displays the first
  screen (see Known Gaps).

**Business Rules Covered:** BR-011 (detail screen return key: repeat or end),
BR-012 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3. On repeat, the cleared
first screen re-displays with the school/store still filled; the error line
is blank.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Detail screen not staged | SPM999 (the studio booking detail screen) is not staged; everything that actually creates the booking -- screens, fields, validations, files written -- is Unable to determine from source code | US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Payer and booking-customer file definitions not staged | SPMPAX (organization payer master) and SPMPAXL1/PAXL1 (existing studio booking customer table) layouts and full keys are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003, US-004 |
| Staged customer type field mismatch | The staged CUSINF definition documents the type field (1 char) as "Tourist (Y/N)", but the program requires it to equal '5' for an organization customer; the staged definition may not match the live file, and the business meaning of '5' is Unable to determine from source code | US-004 |
| Staged file name artifact | The F-spec for the Non-YAMAHA payer master is staged with the leading character of the file name replaced by '*' ('*PMPAY'); the commented-out code shows the file is the payer master SPMPAY; the exact live file name declared: Unable to determine from source code | US-003 |
| Payer-path "not Organization Customer" branch unreachable | As staged, the payer path chains the organization payer master twice with the same key; the payer-existence check runs first, so the "not Organization Customer" message on the payer path can never fire; the message is reachable only via the customer path | US-003 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return clears the fields and re-displays the first screen | US-007 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 to US-005 |
| No default school means a forced manual entry | A user with no default-flagged row in the school access file opens the screen with a blank school; the school validation then locks the field until a valid, authorized school is keyed | US-001, US-002 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the indicator clear (indicators 10-19) that follows serves no later logic | US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 19 lines, column 5 on 11 lines) are invalid bytes in the staged copy (each renders as a replacement character); the logic was verified from column 7 onward (281 lines, 66 comment lines, 0 commented-out lines) | all |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM999 and SPM064** so the booking detail screen
   and the payer search can be documented and tested before any
   replacement is scoped.
2. **Resolve the customer type field**: align the customer file
   definition, the '5' organization code and the documentation; replace the
   undocumented code with a named organization-customer type.
3. **Remove the dead payer-path organization check** (or restore the
   intended two-file logic from the commented-out lines) and delete the
   orphaned roll-up factor line and the dead 'TA' branch.
4. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
5. **Add a message for the no-default-school case** at open (instead of
   relying on the school validation lock on the first pass).
6. **Fill the time area** (or remove it) so the screen's "Time:" label is
   not misleading.
7. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   OPEN/CHAIN/CLOSE of the date table with native IBM i date handling.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.
