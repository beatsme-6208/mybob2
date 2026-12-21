# Print StudioBooking Debit Note
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This document captures the user stories for the module **Print StudioBooking Debit Note**
(module S702, called program SPM068CL / main program SPM068) in plain business language.
Each story is traceable to the staged source (SPM068CL.CLP, SPM068.RPG, SPM068FM.DSPF).
Where the staged source does not prove a behaviour (notably the screen-2 program SPM069 and
the payer search program SPM064, both not staged), the story says so explicitly instead of
guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S702 -- Print StudioBooking Debit Note |
| Primary Program | SPM068 (RPG) |
| Controller | SPM068CL (CLP) |
| Menu | Print StudioBooking Debit Note (menu number: Unable to determine from source code.) |
| Access Level | School user, SGM580 minimum level 1, program name 'SPM068' |
| Source Files | SPM068CL.CLP (31 lines), SPM068.RPG (160 lines), SPM068FM.DSPF (57 lines) |
| Display File | SPM068FMC (staged DDS source: SPM068FM.DSPF), record SCRN1, 24 x 80 |
| Called Programs | SGM580 (staged), DAT508, DAT507 (shared utilities), SPM064 (Not found), SPM069 (Not found) |
| Batch Jobs | None -- the staged entry point runs interactively, no batch submission |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry to the module |
| Epic 2: The Payer Entry Screen | US-002, US-003, US-004 | Seeing, entering and finding a payer |
| Epic 3: Payer Validation | US-005 | Being blocked when the payer has an active invoice |
| Epic 4: Studio Booking Debit Note | US-006, US-007 | Proceeding to screen 2 and processing the next payer |
| Epic 5: Leaving the Module | US-008 | Ending the session cleanly |

## How to Access This Module

The user selects the menu option "Print StudioBooking Debit Note" from the calling menu.
The menu number is not recoverable from the staged sources (the local CSV mirror for this
batch carries no menu-number column). The module then runs the school-user authority check
and displays the payer entry screen.

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Print StudioBooking Debit Note | SPM068CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a school administration user, I want the system to verify my authority before the
module starts, so that only authorised users can produce studio-booking debit notes.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am logged on, when I select the menu option, the controller derives my user
  profile and calls the school-user authority check with environment 'SCH', minimum level
  1 and program name 'SPM068'.
- Given the authority check returns anything other than 'OK', when the controller
  continues, then the main program is never started and the session ends.
- Given the authority check returns 'OK', when the controller continues, then the main
  program starts with the menu item number returned by the check.

Business Rules Covered: BR-001, BR-002.

## Epic 2: The Payer Entry Screen

### US-002 | See the payer entry screen with my screen name, date and clock
As a school administration user, I want the entry screen to show the module's screen name,
the current system date and a live clock, so that I know which function I am in and what
date the work applies to.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the menu control record for my menu item exists, when the screen displays, then the
  screen name from the menu control master is shown on the screen.
- When the screen displays, the current system date with century (obtained via the date
  utilities and re-formatted) is shown in a DD/MM/YYYY-style date field.
- While the screen is displayed, the on-screen time refreshes every 60 seconds.
- Note: the staged display file also references the invoice master layout
  (REF(*LIBL/INVMST)); the green-screen title area shows the program code 'SPM068' at line
  1, while the business title 'Print OrganizationStudioBookingDebitNote' appears at line 2.
  (green-screen title: 'Print OrganizationStudioBookingDebitNote')

Business Rules Covered: BR-003, BR-005.

Notes for Business Owners: at start the program also opens, chains and closes a table
called INVDAT without any visible use of the result in the staged logic; its purpose is:
Unable to determine from source code.

### US-003 | Enter a payer number and have it validated
As a school administration user, I want to type a payer number and have it validated
immediately, so that I can only proceed with a payer the system accepts.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I leave the payer number blank (zero) and press accept, when the program validates,
  then the message "Payer Number cannot be blank !" is shown in red at line 20, the payer
  entry row is highlighted, and I stay on the entry screen.
- Given I enter a payer number and press accept, when the program looks the payer up in the
  payer master (keyed on payer number and record type '0'), then: as the staged source
  stands, a payer that IS found in the payer master raises "Payer Number not exist, please
  check !" and returns me to the entry screen, while a payer that is NOT found passes
  through with the payer name and customer number fields repopulated from the (blank)
  record area. This found/not-found handling appears to be a copy/paste defect from the
  sibling program SPM073; the intended rule is: Unable to determine from source code.
- Given any validation fails, when the entry screen re-displays, then the previous error
  highlight is cleared first and the new error (if any) is highlighted.

Business Rules Covered: BR-006, BR-007, BR-009, BR-014.

### US-004 | Search for a payer via the payer search screen
As a school administration user, I want to open a payer search screen (Cmd 02) when I do
not know the payer number, so that I can pick the correct payer.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given I press Cmd 02 (Payer Search), when the program continues, then the payer search
  program (SPM064) is opened with my current payer number field passed to it, and the payer
  number it returns is used going forward.
- Given the search returns a payer, when the program validates, then the same payer-master
  and active-invoice checks apply, and on success the program advances directly to the
  studio-booking debit note screen.
- The payer search program itself is not staged; its search fields, list and selection
  behaviour are: Unable to determine from source code.

Business Rules Covered: BR-010, BR-007, BR-008.

## Epic 3: Payer Validation

### US-005 | Be blocked when the payer already has an active invoice
As a school administration user, I want the system to stop me when the payer already has
an active (outstanding) invoice, so that a new studio-booking debit note is not produced
on top of an existing one.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given a payer number passes the payer-master check, when the program looks for an active
  invoice-header record for that payer (record type '0', invoice status 'A' = active only),
  then if such a record exists the message "Payer has no Debit Note to print, please check
  !" is shown in red at line 20, the entry row is highlighted, and I stay on the entry
  screen.
- Given no active invoice record exists for the payer, when the check completes, then the
  program advances to the studio-booking debit note screen.
- The check runs on both paths: after a Cmd 02 payer search and on a normal accept.
- The precise business meaning of the gate (for example, which statuses count as
  outstanding) depends on the invoice-header file definitions, which are not fully staged:
  Unable to determine from source code.

Business Rules Covered: BR-008.

## Epic 4: Studio Booking Debit Note

### US-006 | Proceed to the studio-booking debit note screen for the payer
As a school administration user, I want to move from the payer entry screen to the
studio-booking debit note screen once my payer is accepted, so that I can produce the
debit note for that payer's organization studio booking.

Priority: P0 | Confidence: Low

Acceptance Criteria:
- Given all entry-screen validations pass, when the program advances, then it calls the
  screen-2 program (SPM069), passing the menu item number and the accepted payer number.
- The screen-2 program is not staged: what is displayed, what the user confirms, and how
  the debit note is produced or printed are: Unable to determine from source code.
- Note: two messages defined by this program ("This is not Organization Customer, please
  check !" and "This customer has record in StudioBooking, key in by Payer!") are not used
  by the staged entry-screen logic and presumably belong to the screen-2 program.

Business Rules Covered: BR-011, BR-015.

### US-007 | Process the next payer in the same session
As a school administration user, I want to be returned to a cleared entry screen after I
finish with one payer, so that I can process several payers in a single session.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the screen-2 program has returned and I press any key other than the return key
  (Cmd 01), when the program re-displays the entry screen, then the payer number, payer
  name and customer number fields are all reset (blank/zero) and no previous payer remains.
- Given the entry screen re-displays, when I enter another payer number, then the full
  validation sequence applies again from the start.

Business Rules Covered: BR-012.

## Epic 5: Leaving the Module

### US-008 | Leave the module without producing anything
As a school administration user, I want to leave the module at any time by pressing Cmd 01,
so that I can stop the session without producing any debit note.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am on the entry screen and press Cmd 01 (Return), when the program continues,
  then it ends the session without calling the screen-2 program.
- Given the screen-2 program has returned and I press the return key (Cmd 01), when the
  program continues, then it ends the session.

Business Rules Covered: BR-013, BR-012.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Payer master branch inversion | As the staged source stands, a payer that EXISTS in the payer master triggers the "not exist" error while a payer that does not exist passes through. This appears to be a copy/paste defect inherited from the sibling program SPM073 (identical file size, 93 differing bytes). Real-world behaviour must be confirmed on the live system. | US-003 |
| Screen 2 not staged | The actual debit note production/printing happens in SPM069, which is not staged; the module's core business outcome is not documented here. | US-006 |
| Payer search not staged | SPM064 (Cmd 02) is not staged; search behaviour is undocumented. | US-004 |
| INVDAT start-up lookup | A table (INVDAT) is opened, chained and closed at start with no visible use of the result; purpose unknown. | US-002 |
| Display file name mismatch | The program references display file SPM068FMC while the staged DDS source member is SPM068FM; the "C"-suffixed variant is not staged. | US-002 |
| Menu number not recoverable | The local CSV mirror for this batch carries no menu-number column, so the exact menu/option cannot be quoted. | US-001 |

## Considerations for Modernisation

1. Re-verify the payer-master validation against the live program and the sibling SPM073
   before re-implementation; the staged found/not-found handling contradicts the error
   message text.
2. Stage SPM064, SPM069 and the SPMPAX/SPMIVH/INVDAT file definitions to complete the
   debit note flow documentation.
3. Align error messages with their actual trigger conditions (payer exists vs payer not
   found vs active invoice outstanding).
4. Move validation rules (blank payer, payer-master check, active-invoice gate) into a
   testable service layer shared by all studio-booking modules in this family.
5. Replace the GOTO-based two-screen loop with explicit navigation states that map cleanly
   to a modern UI.
6. Remove or reassign the unused message definitions (04, 05) to the program that actually
   uses them.
