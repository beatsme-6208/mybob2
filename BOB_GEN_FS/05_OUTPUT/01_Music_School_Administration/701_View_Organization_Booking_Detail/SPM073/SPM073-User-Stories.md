# View Organization Booking Detail

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
View Organization Booking Detail module (SPM073CL/SPM073) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

The module is a single-screen gateway: it does not itself show the studio
booking detail. It validates the payer the operator selects, displays the
payer's name and linked customer number, and then hands the operator over to
the booking detail screen (a separate program, SPM076, not staged) for the
actual viewing.

---

## Metadata

| Field | Value |
|---|---|
| Module | View Organization Booking Detail (S701) |
| Primary Program | SPM073 |
| Controller | SPM073CL |
| Display file | SPM073FM |
| Batch job program | none -- no job is submitted; the selection screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization booking detail view) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM073CL.CLP, SPM073.RPG, SPM073FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Payer Selection | US-002, US-003, US-004 | Payer number by key or by search (Cmd 02); confirmation via payer name and linked customer number |
| Epic 3: Validation Feedback | US-005 | Clear error messages and the payer field lock on every keypress |
| Epic 4: Accept | US-006 | Handoff to the studio booking detail screen |
| Epic 5: Repeat and End | US-007, US-008 | Repeat for the next payer; end with Cmd 01 (Return) |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"View Organization Booking Detail" (S No 701; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM073').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM073CL |

The entry program (SPM073CL) retrieves the signed-in user ID, calls the
central authorization program (SGM580) with user group 'SCH', the operating
user ID, minimum level 1 and program name 'SPM073' (the module's own name;
there is no name substitution), and the internal user number returned by the
check. If the authorization result is not OK, the module ends silently: no
message is displayed and the screen never appears. If authorized, the entry
program starts the screen program (SPM073) with the internal user number and
the selection screen is displayed. There is no other entry path in the staged
source; the module is not called by any other staged program.

---

## Epic 1: Access

---

### US-001 | Open the View Organization Booking Detail Screen

**As a** school administration user,
**I want to** open the "View Organization Booking Detail" screen,
**so that** I can look at an organization's studio bookings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM073'; if
  the check does not return OK, the module ends immediately and silently --
  no message is displayed and the screen is never shown.
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted, no job-queue announcement is made, and nothing is
  printed.
- Given the screen opens, then it shows the program reference 'SPM073' at
  row 1, the reverse-video title "View Organization StudioBooking Detail" at
  row 2, the current date (word-form date with century) beside "Date:" at row
  1, a "Time:" area at row 2 (never filled -- see Known Gaps), the payer
  entry area at row 8, the control lines at rows 1 and 21, the red error line
  at row 20, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search' and
  'Cmd 07 = Accept' at row 22.
- Given the screen opens, then the payer number, the payer name and the
  linked customer number all start blank.
- Given I am on the screen, then nothing is written to any master file: this
  module only reads; the studio booking detail itself is shown on the next
  screen (program SPM076, not staged).

**Business Rules Covered:** BR-01 (authorization checked once, at entry),
BR-02 (the internal user number is carried through the whole session), BR-03
(the screen date and time are set once, at start), BR-04 (the fixed
three-command screen), BR-13 (the module is strictly read-only), BR-16 (no
batch, print, or report activity) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** View Organization Booking Detail (record SCRN1, 24 rows by 80
columns). (green-screen title: 'View Organization StudioBooking Detail')

Row 1: 'SPM073' at column 2, the control line at column 18 (reverse video,
filled from the menu control record), "Date:" at column 65, the current date
at column 71 (8Y 0, word-form date with century, yellow high intensity).
Row 2: the reverse-video title at column 18, "Time:" at column 65 and the
time area at column 71 (never filled, see Known Gaps). Row 8: 'Payer
Number.:' at column 8, the 8-digit payer number field at column 23 (yellow,
EDTCDE(Z), reverse video with the cursor under the payer lock, indicator 21)
and the payer name at column 32 (40 characters, pink). Row 9: the linked
customer number at column 32 (9 digits, output only; the staged display file
carries no adjacent label for it). Row 20: the red error line at column 9 (60
characters). Row 21: the second control line at column 3. Row 22: 'Cmd 01 =
Return' (column 3), 'Cmd 02 = Payer Search' (column 30), 'Cmd 07 = Accept'
(column 66, red).

---

## Epic 2: Payer Selection

---

### US-002 | Key In the Payer Number

**As a** school administration user,
**I want to** key in a payer number,
**so that** I can identify the organization whose bookings I want to see.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a payer number on the selection screen, then the number is the
  only identity the module needs: on the next screen pass the module checks
  it against the organization payer master.
- Given the payer number is zero (blank) when the operator tries to proceed,
  then "Payer Number cannot be blank !" is shown on the red error line, the
  payer field is locked for editing (the lock is released on the next screen
  pass) and the screen is re-displayed; the detail screen is not opened.
- Given the payer number exists in the organization payer master, then the
  payer name and the linked customer number are refreshed from the payer
  record (the displayed values are never trusted from the screen).
- Given the payer number does not exist in the organization payer master,
  then "Payer Number not exist, please check !" is shown, the displayed payer
  name is cleared, the payer field is locked and the screen is re-displayed.
- Given the payer passes both checks, then the selection is ready for
  Accept (see US-006).

**Business Rules Covered:** BR-05 (a payer number is mandatory), BR-06 (the
payer must exist in the organization payer master), BR-07 (payer details are
always re-derived from the payer master) -- Business Rules Wiki sections 4
and 6

#### User Interface

'Payer Number.:' at row 8 column 8; the 8-digit field at column 23 (yellow,
EDTCDE(Z), reverse video and cursor under the payer lock, indicator 21). The
error line is row 20 (red, column 9). The field lock is cleared before every
display pass, so a corrected re-entry shows no stale lock.

---

### US-003 | Use the Payer Search (Cmd 02)

**As a** school administration user,
**I want to** use the payer search command so that I can find a payer number
I do not have memorized,
**so that** I can select the organization without keying its number.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the payer search
program SPM064 is not staged)

#### Acceptance Criteria

- Given I press Cmd 02 (Payer Search), then the payer search program (SPM064)
  is called with the payer number field; the search screen itself is not
  staged: what it presents is Unable to determine from source code.
- Given the search returns a payer number that exists in the organization
  payer master, then the payer name and the linked customer number are
  refreshed on the screen from the payer record.
- Given the search returns a number that is not in the payer master, then the
  search block takes no corrective action of its own: control falls through
  to the mandatory-payer check (blank number: "Payer Number cannot be blank
  !") and, if the number is non-zero and unknown, to the existence check
  ("Payer Number not exist, please check !").
- Given the search returns nothing usable, then the screen simply
  re-displays with the fields as they stand.

**Business Rules Covered:** BR-08 (Cmd 02 opens the payer search and
re-validates the result) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 02 = Payer Search' legend is at row 22 column 30. The payer number
field is row 8 column 23; the payer name is row 8 column 32 (pink); the
linked customer number is row 9 column 32.

---

### US-004 | Confirm the Organization (Payer Name and Linked Customer Number)

**As a** school administration user,
**I want to** see the payer name and linked customer number next to the
payer number,
**so that** I can confirm I have the right organization before opening the
detail screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid payer number (keyed or returned by the search), then the
  payer name (40 characters, pink) is displayed beside the field and the
  linked customer number (the customer number stored on the payer record, 9
  digits) is displayed on the next line.
- Given the displayed values, then they are always re-derived from the payer
  master on every accepting pass: they are never trusted from the screen.
- Given the payer number is cleared or the screen re-displays after an error,
  then the displayed name is cleared with it (the existence-error path blanks
  the payer name explicitly).
- Note: the staged display file carries no printed label beside the linked
  customer number field (see Known Gaps); the field shows the 9-digit number
  taken from the payer record.

**Business Rules Covered:** BR-07 (payer details are always re-derived from
the payer master) -- Business Rules Wiki sections 4 and 7

#### User Interface

Row 8: the payer number field (column 23) and the payer name (column 32,
pink). Row 9: the linked customer number (column 32, 9 digits, output only).

---

## Epic 3: Validation Feedback

---

### US-005 | See Clear Validation Feedback

**As a** school administration user,
**I want to** get a clear message and a locked payer field whenever my input
is not acceptable,
**so that** I know exactly what to correct before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any check fails, then the message is shown on the red error line at
  row 20 (60 characters) and the payer field is shown in reverse video with
  the cursor placed on it (the payer lock, indicator 21); the screen
  re-displays with my input preserved.
- Given I press a key, then the checks run in source order: blank-payer check
  ("Payer Number cannot be blank !"), then payer-existence check ("Payer
  Number not exist, please check !") -- so an error can appear on a plain
  Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given the open-booking check, then it is disabled in the staged source: the
  message "Payer has no Booking to View, please check !" exists in the
  message table but can never fire, and the module does not check whether the
  payer has anything to view before opening the detail screen (BR-11, see
  Known Gaps).

**Business Rules Covered:** BR-05, BR-06 (the two live checks and their
messages), BR-11 (the disabled open-booking check) -- Business Rules Wiki
sections 4 and 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). The
payer field lock (indicator 21) shows reverse video with the cursor while
locked. The lock and the error line are cleared before every display pass
(MOVEA '0000000' from indicator 21; the error line is blanked at the same
point), so a corrected re-entry shows no stale lock or message.

---

## Epic 4: Accept

---

### US-006 | Accept and Open the Studio Booking Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the studio booking detail
screen for the payer I selected,
**so that** I can read the organization's studio booking information.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM076 is not staged)

#### Acceptance Criteria

- Given the Accept command is given with a valid payer, then the module calls
  the booking detail screen program (SPM076) with exactly two values, in
  this order: (1) the internal user number, (2) the payer number. Nothing
  else is passed.
- Given only the Accept command, then control leaves the validation block:
  every other key (including plain Enter) simply re-displays the selection
  screen.
- Note: what the detail screen shows, which of its keys signal exit back to
  this module, and everything else about the viewing itself is Unable to
  determine from source code (SPM076 not staged).

**Business Rules Covered:** BR-09 (Cmd 07 hands over to the booking detail
screen), BR-02 (the internal user number is carried unchanged) -- Business
Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 22 column 66 (red). After a clean
pass, pressing the Accept key leaves the screen for the detail program; there
is no confirmation message in the staged source.

---

## Epic 5: Repeat and End

---

### US-007 | View Another Payer or End After the Detail Screen

**As a** school administration user,
**I want to** be returned to a clean payer selection screen after I finish
viewing a payer, or to end the module when the detail screen signals exit,
**so that** I can check the next payer or leave in one step.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM076 is not staged)

#### Acceptance Criteria

- Given the detail screen returns with the program's exit signal (the shared
  two-character exit key code field, 'KA'), then this module terminates
  immediately and returns to the menu; nothing more is displayed and nothing
  is written.
- Given the detail screen returns with any other result, then the payer
  number, the payer name and the linked customer number are all cleared and
  the selection screen re-displays, ready for the next payer.
- Note: the detail program is not staged, so which of its keys produce the
  exit signal is Unable to determine from source code. A further key-code
  branch ('TA', return to the selection screen) exists in the staged source
  but is unreachable dead code: as coded, every non-'KA' return clears the
  fields and re-displays the selection screen (see Known Gaps).

**Business Rules Covered:** BR-10 (after the detail screen returns, the
session either ends or restarts clean) -- Business Rules Wiki section 4

#### User Interface

On repeat, the cleared selection screen re-displays with the error line
blank; the payer fields are empty and unlocked.

---

### US-008 | Return to the Menu (Cmd 01)

**As a** school administration user,
**I want to** press Return at any time,
**so that** I can leave the module without viewing any payer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) on the selection screen, then the module
  records the exit code and ends: the detail screen is never called and
  nothing is written.
- Given the module ends, then control returns to the Music School
  Administration menu.

**Business Rules Covered:** BR-04 (the fixed three-command screen) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Staged display file / program key mismatch (principal anomaly) | The staged display file defines the screen keys Cmd 01/Cmd 02/Cmd 07 setting indicators 1/2/7, while the staged program tests the key indicators 11/12/17 (KA/KB/KG). As the two staged files stand, none of the three commands can ever be recognised and the program's "not-Accept" guard re-displays the screen on every pass. The live display file may differ; this cannot be verified from the staged source | US-001 to US-008 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Detail screen not staged | SPM076 (the booking detail screen) is not staged; what the operator sees after Accept, and which of its keys signal exit, is Unable to determine from source code | US-006, US-007 |
| Payer master definition not staged | SPMPAX (organization payer master) layout and full key are not in staging; only the fields the program references (payer name, linked customer number) are documented | US-002, US-004 |
| Open-booking check disabled | The rule "do not open the detail screen for a payer with no open booking" is not enforced as staged: the checking code is fully commented out and its message ("Payer has no Booking to View, please check !") can never fire. Operators can open the detail screen for any valid payer, including payers with nothing to view | US-005, US-006 |
| Organization-customer verification removed | Two more messages ("This is not Organization Customer, please check !" and "This customer has record in StudioBooking, key in by Payer!") exist in the message table with no trigger at all -- dead twin-family residue | US-005 |
| Untested start-up reads | The menu control record and the current date record are read at start and the not-found results are never tested: missing control records fail silently with no message and no audit trail | US-001 |
| Dead 'TA' branch | The key-code 'TA' branch after the detail screen is unreachable dead code; as coded, every non-'KA' return clears the fields and re-displays | US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program (the current time is taken into a program field that no screen field shows) and always displays blank; the screen date, by contrast, is filled and displayed | US-001 |
| No label beside the linked customer number | The staged display file shows the linked customer number (row 9, column 32) with no adjacent printed label | US-004 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Staged RPG sequence-area markers corrupted | 22 non-ASCII bytes (14 in column 2, 8 in column 5) are invalid high bytes in the sequence-number area of otherwise active lines -- legacy change markers from the source maintenance system, not comment markers; the logic was verified from column 7 onward (160 lines, 66 column-7 '*' comment lines, 0 column-7 '-' lines) | all |

---

## Considerations for Modernisation

1. **Rebuild the key contract in one place.** Define the commands
   (Return / Payer Search / Accept) once, bound to both the screen and the
   handler, eliminating the whole class of staged-file key mismatch.
2. **Payer pick-list.** Replace free entry plus a separate search program
   with an autocomplete picker against the payer master; the blank/unknown
   payer failures then become essentially impossible and the field lock can
   go.
3. **Decide the business position on the disabled checks.** Either restore
   the open-booking and organization-customer checks (if the business still
   wants them) or formally delete the dead messages and commented blocks;
   the current state -- messages present, logic absent -- is the worst of
   both.
4. **Recover or rebuild SPM076 and SPM064** so the booking detail screen and
   the payer search can be documented and tested before any replacement is
   scoped.
5. **Give the untested start-up chains a defined failure message** (or drop
   them): silent tolerance of missing control records hides environment
   problems.
6. **Remove dead code paths** (the unreachable second blank-payer guard, the
   dead 'TA' branch, the unused date conversion, the unused key list and
   student-type constant) during any rewrite so that the documented business
   rules and the code match one-to-one.
7. **Carry the handoff contract explicitly.** The two-value handoff to the
   detail screen (internal user number, payer number) should become a
   documented, typed interface, including the exit-signal mechanism, so that
   the detail screen can be modernised independently.
8. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   open/chain/close of the date table with native IBM i date handling, and
   fill or remove the "Time:" area so the label is not misleading.
