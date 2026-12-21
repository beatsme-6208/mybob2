# Cancel Organization Studio Booking

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Cancel
Organization Studio Booking module (SPM083CL/SPM083) from the perspective of
the people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

This module is the first screen of the cancellation process: the actual
cancellation is performed on the next screen (program SPM084), which is not
staged.

---

## Metadata

| Field | Value |
|---|---|
| Module | Cancel Organization Studio Booking (S704) |
| Primary Program | SPM083 |
| Controller | SPM083CL |
| Display file | SPM083FM |
| Batch job program | none -- no job is submitted; the entry screen and the handoff to the cancellation detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization studio booking cancellation) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM083CL.CLP, SPM083.RPG, SPM083FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Payer Selection | US-002, US-003 | Keying the payer number, or finding it with Cmd 02 Payer Search |
| Epic 3: Booking Eligibility | US-004 | The payer must hold a booking in the cancellable (pre-billing) status |
| Epic 4: Validation Feedback | US-005 | Clear error messages and the payer field lock on every keypress |
| Epic 5: Accept, Repeat, End | US-006, US-007 | Handoff to the cancellation detail screen; repeat for another payer or return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Cancel Organization Studio Booking" (S No 704; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM083').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM083CL |

---

## Epic 1: Access

---

### US-001 | Open the Cancel Organization Studio Booking Screen

**As a** school administration user,
**I want to** open the "Cancel Organization Studio Booking" screen,
**so that** I can cancel a studio booking for an organization customer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM083'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SPM083' at row
  1 column 2, the reverse-video title at row 2 (which is split across the
  row-80 limit as "Cancel Organization StudioBook-" / "ing"), the current
  date with century beside "Date:", a "Time:" area, the "Payer Number.:"
  field, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search' (row 22)
  and 'Cmd 07 = Accept' (row 22, red).
- Given the screen opens, then the payer number field, the payer name, and
  the organization customer number all start blank (zero).
- Given the screen opens, then the control lines at rows 1 and 21 are filled
  from the menu control record (a miss does not stop the run); the current
  time is computed but the "Time:" area is never filled and always displays
  blank (see Known Gaps).
- Given I am on the screen, then nothing is written to any master file: the
  staged screen program is read-only with respect to every master file; the
  cancellation itself is performed by the next screen (program SPM084, not
  staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date, time and control lines pre-loaded) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Cancel Organization Studio Booking (record SCRN1, 24 rows by 80
columns). (green-screen title: 'Cancel Organization StudioBook-' with the
remainder 'ing' on the continuation of the title line)

Row 1: 'SPM083' at column 2, the control line at column 18 (reverse video),
"Date:" at column 65, the current date at column 71 (dd/mm/yyyy, yellow).
Row 2: the reverse-video title at column 18 (row 80 limits the title to
"Cancel Organization StudioBook-" with "ing" on the wrap), "Time:" at column
65 and the time area at column 71 (never filled, see Known Gaps). Row 8:
'Payer Number.:' at column 8, the 8-digit payer field at column 23 (yellow,
reverse video with the cursor when the payer field is locked) and the payer
name at column 32 (pink, 40 characters). Row 9: the organization customer
number (9 digits) at column 32 -- no label is shown for this field (see Known
Gaps). Row 20: the red error line at column 9. Row 21: the second control
line at column 3. Row 22: 'Cmd 01 = Return' (column 3), 'Cmd 02 = Payer
Search' (column 30), 'Cmd 07 = Accept' (column 66, red).

---

## Epic 2: Payer Selection

---

### US-002 | Key In the Payer Number

**As a** school administration user,
**I want to** key in the payer number of the organization whose studio
booking is to be cancelled,
**so that** the system can identify the organization and its bookings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the payer number blank (zero) and press any key, then "Payer
  Number cannot be blank !" is shown on the red error line and the payer
  field is locked (reverse video with the cursor); the screen re-displays.
- Given I key a payer number that does not exist in the organization payer
  master, then "Payer Number not exist, please check !" is shown and the
  payer field is locked.
- Given I key a payer number that exists, then the payer name is shown beside
  the field and the payer record's organization customer number is shown on
  the line under the payer field.
- Note: the first keypress after the screen opens -- before I have keyed
  anything -- already runs these checks, so the "Payer Number cannot be blank
  !" message appears on that first pass (see Known Gaps).

**Business Rules Covered:** BR-004 (payer number present), BR-005 (payer
exists, name and customer number filled) -- Business Rules Wiki section 4

#### User Interface

'Payer Number.:' at row 8 column 8; the 8-digit field at column 23 (yellow,
reverse video with the cursor while the payer field is locked); the payer
name (40 characters, pink) at column 32; the organization customer number (9
digits) at row 9 column 32, with no label on the screen.

---

### US-003 | Find the Payer with Cmd 02 Payer Search

**As a** school administration user,
**I want to** find the payer number with the Cmd 02 payer search instead of
remembering it,
**so that** I can select the correct organization.

**Priority:** P1 -- Should Have | **Confidence:** Low-Medium (the payer
search program SPM064 is not staged)

#### Acceptance Criteria

- Given I press Cmd 02 (Payer Search), then the payer selection program
  SPM064 is called and, on return, the payer number it selected fills the
  payer field; the payer search screen itself is not staged: what it presents
  is Unable to determine from source code.
- Given the payer search returns a number, then the payer name and the
  organization customer number displayed beside and under the field are
  filled from the organization payer master on the following validation pass;
  if that number is not in the organization payer master, the "Payer Number
  not exist, please check !" message is shown and the payer field is locked.
- Note: on the search pass itself the field is locked (reverse video with the
  cursor) and the payer name is blanked before the search returns; the name
  and customer number appear on the next pass.

**Business Rules Covered:** BR-006 (Cmd 02 payer search) -- Business Rules
Wiki section 4

#### User Interface

The 'Cmd 02 = Payer Search' legend is at row 22 column 30. The payer field
(row 8, column 23) receives the number the search returns.

---

## Epic 3: Booking Eligibility

---

### US-004 | Verify the Payer Has a Cancellable Booking

**As a** school administration user,
**I want to** be told immediately that the payer has nothing to cancel,
**so that** I do not waste time pressing accept on a payer with no
cancellable booking.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the payer exists and I press any key, then the program scans the
  payer's studio booking headers in sequence and considers only the bookings
  in the cancellable status ('W'; the business meaning of the status code is
  Unable to determine from source code -- the booking file definition is not
  staged).
- Given the payer has no booking in that status, then "Payer has no BOOKING
  to cancel, please check !" is shown, the payer field is locked, and the
  screen re-displays.
- Given the payer has a booking in that status, then the pass continues to
  the accept test; for each such booking the program looks at its detail
  lines for the invoice number (the marker of a billing).
- Note (change of 23 September 2013): as staged, a booking that already
  carries an invoice number is no longer rejected at this screen -- the
  rejection code (the message "Studio Booking Batch already process, CANCEL
  not allow !") is commented out and the handoff proceeds; the program note
  states the check will be added in SPM084, the next screen, which is not
  staged.

**Business Rules Covered:** BR-007 (only pre-billing status bookings are
cancellable here), BR-008 (billed-booking rejection retired at this screen)
-- Business Rules Wiki section 4

#### User Interface

No dedicated screen area: eligibility is determined by the scan after every
keypress; a failure uses the red error line at row 20 and the payer field
lock.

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
  row 20 and the payer field is shown in reverse video with the cursor placed
  on it; the screen re-displays with my input preserved.
- Given I press a key, then the checks run in source order -- payer number
  present, payer exists in the organization payer master, the payer holds a
  booking in the cancellable status -- so an error can appear on a plain
  Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given I press Cmd 07 (Accept) on a pass in which every check succeeded,
  then the cancellation detail screen is called (see US-006).
- Given I correct the payer and press a key again, then the previous lock is
  cleared before the new pass (the field lock is cleared on every display
  pass), so no stale lock remains after a correction.

**Business Rules Covered:** BR-004 to BR-007 (the full validation set and its
messages) -- Business Rules Wiki section 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). The
payer field (row 8, column 23) shows in reverse video with the cursor while
locked. The lock is cleared before every display pass, so a corrected
re-entry shows no stale lock.

---

## Epic 5: Accept, Repeat, End

---

### US-006 | Accept and Proceed to the Cancellation Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the cancellation detail
screen with my payer resolved,
**so that** I can select and cancel the booking for that organization.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM084 is not staged)

#### Acceptance Criteria

- Given all validations pass and I press Cmd 07 (F7), then the cancellation
  detail program (SPM084) is called with, in order: my internal user number
  (from the access check) and the payer number.
- Note: what the detail screen shows and what it changes (the cancellation
  itself, and where the "already billed" check now lives after the 23
  September 2013 change) is Unable to determine from source code (SPM084 not
  staged). There is no confirmation message in the staged source before the
  handoff.

**Business Rules Covered:** BR-009 (accept handoff and parameter set) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 22 column 66 (red). After a clean
pass, pressing F7 leaves the screen for the detail program.

---

### US-007 | Cancel Another Booking or Return

**As a** school administration user,
**I want to** stay in the module to cancel the next organization booking, or
return when I am done,
**so that** I can process several cancellations in one session without
re-entering the menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the detail screen returns with the "end" return key ('KA'), then the
  module ends: nothing more is displayed and nothing is written.
- Given the detail screen returns with any other key, then the payer number,
  the payer name and the displayed organization customer number are all
  cleared and the first screen re-displays, ready for the next organization.
- Given I press Cmd 01 (Return, F1) at any time, then the module ends without
  ever calling the detail screen.
- Note: a further return key value ('TA', return to the first screen) is
  checked in the staged source, but that branch is unreachable dead code; as
  coded, every non-'KA' return clears the fields and re-displays the first
  screen (see Known Gaps).

**Business Rules Covered:** BR-010 (detail screen return key: repeat or end),
BR-011 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3. On repeat, the cleared
first screen re-displays with the payer field blank and the error line blank.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Detail screen not staged | SPM084 (the cancellation detail screen) is not staged; everything that actually performs the cancellation -- screens, fields, validations, files written -- is Unable to determine from source code | US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Payer and booking file definitions not staged | SPMPAX, SROHDRL1 and SRODTL layouts and full keys are not in staging; field lists beyond the names referenced by this program (payer name, customer number, booking status, booking number, invoice number) cannot be documented, and the business meaning of the booking status code 'W' is Unable to determine from source code | US-002, US-004 |
| Billed-booking rejection retired at this screen | As staged, a booking that already carries an invoice number is no longer rejected here (the rejection code is commented out); the program note says the check will be added in SPM084, which is not staged: whether billed bookings are in fact blocked anywhere before the cancellation is performed is Unable to determine from source code | US-004 |
| First pass shows a blank-payer error | The first keypress after the screen opens already runs the validation set, so "Payer Number cannot be blank !" is shown before the user has typed anything; this is by construction of the staged code, not a configurable prompt | US-002, US-005 |
| Payer search fill appears on the next pass | The payer name and customer number filled by the Cmd 02 search appear on the following validation pass, not on the search pass itself | US-003 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set, including the booking scan, before re-display; errors can appear without an accept attempt | US-002 to US-005 |
| Command key wiring not visible | The staged display file definition does not carry the option that ties the CF01/CF02/CF07 command fields to the program's return-key indicators (the sibling S700 screen definition does); how Cmd 01/02/07 set those indicators is Unable to determine from source code | US-003, US-006, US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | US-001 |
| Customer number has no label | The organization customer number shown at row 9 column 32 has no screen label; its meaning is inferable only from context | US-002 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | US-007 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the system date record read (open/chain/close) consumes no field | US-001 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 13 lines, column 5 on 16 lines) are invalid bytes in the staged copy; the logic was verified from column 7 onward (188 lines, 61 comment lines, 0 commented-out code lines) | all |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM084 and SPM064** so the cancellation detail
   screen and the payer search can be documented and tested before any
   replacement is scoped.
2. **Re-establish the billed-booking check deliberately**: the "already
   process" rejection was commented out and pushed to the next screen;
   document (or re-implement) where a billed booking is actually blocked, so
   a cancel-after-billing cannot slip through.
3. **Document the booking status codes**: replace the undocumented 'W'
   status test with named booking states (for example Waiting / Billed /
   Cancelled).
4. **Remove the dead code**: the unreachable 'TA' branch, the dead date
   computation, and the unused system date record read.
5. **Run accept-only validations on accept**, so a plain Enter (and the
   first keypress) never produces error messages.
6. **Replace the shared date utilities** (DAT508, DAT507) with native IBM i
   date handling.
7. **Fill the time area** (or remove it) so the screen's "Time:" label is not
   misleading, and add a label for the customer number displayed under the
   payer line.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.
