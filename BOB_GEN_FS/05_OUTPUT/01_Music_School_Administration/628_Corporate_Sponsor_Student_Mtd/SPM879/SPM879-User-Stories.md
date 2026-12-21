# Corporate Sponsor Student Mtd
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Corporate Sponsor Student Mtd**
module (menu S628, program SPM879 / controller SPM879CL). Every story is traceable to
the staged source (`SPM879CL.CLP`, `SPM879.RPG`, `SPM879FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S628 -- Corporate Sponsor Student Mtd |
| Primary Program | SPM879 |
| Controller | SPM879CL |
| Menu | S628 Corporate Sponsor Student Mtd |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', checked under program name 'SPM865') |
| Source Files | SPM879CL.CLP (27L), SPM879.RPG (151L, no D-spec section), SPM879FM.DSPF (240L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 |
| Epic 2: Choosing The Sponsor Customer | US-003, US-004 |
| Epic 3: Adding New Student Master Records | US-005, US-006 |
| Epic 4: Maintaining Existing Student Master Records | US-007 |
| Epic 5: Leaving The Module | US-008 |

## How To Access This Module

Menu S628 "Corporate Sponsor Student Mtd" runs controller SPM879CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program name
'SPM865') succeeds, the user sees the entry screen with the date/time header, the
control and command help text, the customer number field, the sponsor name display and
the command keys: Cmd 01 Return, Cmd 03 Search Customer, Cmd 07 Add New Student
Master, Cmd 08 Mtd Student Master.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can work with corporate sponsor
students.
Acceptance criteria:
- The controller retrieves the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM865' -- the authority
  check runs under another program's ID, not the controller's own).
- If the check does not return 'OK', the controller ends immediately; no screen is
  shown and no message is displayed.
- On success, the controller runs the main program (SPM879) with no parameters.

### US-002 | See the system date, time and control text on the entry screen
As a **school administration user**, I want the entry screen to show the current date,
time and the standard control/help text, so that I know the context of what I am
recording.
Acceptance criteria:
- The screen header shows the system date (fetched with century and formatted for
  display) and the current system time.
- The header control text and the command help line at the bottom come from the menu
  control file (control record key '1').

## Epic 2: Choosing The Sponsor Customer

### US-003 | Enter the sponsor customer number, or find it by searching
As a **school administration user**, I want to enter the corporate sponsor's customer
number or look it up, so that I can target the right sponsor quickly.
Acceptance criteria:
- I can type the customer number into the entry screen.
- Cmd 03 (Search Customer) opens the customer index search (ARR830); the in-search
  customer detail inquiry is disabled for this call.
- The search is repeated until I select a customer number; the selected number then
  fills the customer number field on the entry screen.

### US-004 | Have the customer number validated and see the sponsor name
As a **school administration user**, I want the customer number I enter to be checked
and the sponsor's name shown, so that I can confirm I have the right sponsor before
adding students.
Acceptance criteria:
- If the customer number is zero (not entered), the error "Customer # must be
  entered." is shown and the customer number field is flagged for attention.
- A non-zero customer number is checked against the customer master. As the code is
  written: if the number IS found in the customer master, the error "Customer # is not
  valid." is shown and I stay on the entry screen; if the number is NOT found, I may
  proceed to the commands.
- The sponsor name display shows the business name when available, otherwise the
  person's name compressed from the first, middle/last and last/maiden name parts.
- The intent of the found/not-found behaviour and the apparent inversion of the check
  against its error text are flagged in the Business Rules Wiki (BR-007) as "Unable to
  determine from source code."

## Epic 3: Adding New Student Master Records

### US-005 | Add a new student master record for the sponsor customer
As a **school administration user**, I want to create a new student master record for
the corporate sponsor I have entered, so that the sponsor's students can be registered
against the sponsor customer.
Acceptance criteria:
- With a customer number displayed that passed the BR-007 check, Cmd 07 (Add New
  Student Master) opens the student master maintenance program (SST511) in add mode.
- The call carries: my internal user number (derived from the menu user profile),
  "go to page" value 1, a student number starting at 0, the add flag 'A', the sponsor
  customer number, membership 0 and a blank control flag.
- The internal screens and validation rules of the student add session are "Unable to
  determine from source code." (SST511 not staged).
- If I return from the session without accepting, I am back on the entry screen with
  no record created by this module.

### US-006 | Keep adding students for the same sponsor without re-entry
As a **school administration user**, I want to add several students for the same
sponsor in one sitting, so that batch set-up for a corporate sponsor is fast.
Acceptance criteria:
- When a student record is accepted in the add session, the system converts the new
  student number to text and prepares the message "Student# <number> created
  successfully. Continue for new rec."
- A new add session for the same customer opens immediately afterwards, so I can add
  the next student without re-entering the customer number.
- The success message becomes visible on the entry screen when I next return to it (it
  is cleared at the start of the next screen pass).

## Epic 4: Maintaining Existing Student Master Records

### US-007 | Maintain existing student master records
As a **school administration user**, I want to open student master maintenance for
existing records, so that I can correct or update student data.
Acceptance criteria:
- Cmd 08 (Mtd Student Master) calls the student maintenance controller (SST500CL).
- The controller performs its own school user authority check (SGM580, group 'SCH',
  minimum level 1, program name 'SST500'); if I fail it, the maintenance program does
  not run.
- The maintenance program (SST500) runs in change mode (blank add flag, blank control
  flag, student number 0, membership number 0).
- When the maintenance run ends, I am returned to the Corporate Sponsor Student Mtd
  entry screen.
- The screens and rules inside the maintenance program are "Unable to determine from
  source code." (SST500 not staged).

## Epic 5: Leaving The Module

### US-008 | Leave the module without making changes
As a **school administration user**, I want to leave the module at any point, so that
I can exit once my work for the sponsor is done.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run.
- This module performs no direct data writes; all student record changes happen inside
  the called student programs, so returning leaves no partial state.

## Known Gaps And Business Risks

- SST511 (student add) and SST500 (student maintenance) are not staged; their screens,
  validations and writes cannot be verified ("Unable to determine from source code.").
- The authority check runs under program name 'SPM865' rather than the controller's own
  ID 'SPM879'; whether this shared-authority behaviour is intentional is "Unable to
  determine from source code."
- Two chain-indicator branches (user number from the menu user profile; customer
  master validity check) are inverted relative to their message text as written; the
  effective behaviour should be verified in production.
- The staged main program member has no D-specification section; field declarations
  are "Unable to determine from source code."

## Considerations For Modernisation

- Confirm or correct the authority program name ('SPM865' vs 'SPM879').
- Verify and, if wrong, correct the customer-master validity branch so the error text
  matches the intended rule.
- Pass the controller's authorised school/user numbers into the main program instead of
  re-deriving them from the menu user profile.
- Show the "created successfully" confirmation immediately on the entry screen rather
  than only after the next add session ends.
- Remove or restore the unused second display screen (SCRN2).
