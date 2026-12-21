# AdHoc Organization Booking Billing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the AdHoc Organization
Booking Billing module (SPM077CL/SPM077) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

This module is the entry screen of the ad-hoc organization booking billing transaction.
It identifies and validates the paying customer (payer) and then hands the payer to the
booking and billing screen (SPM078), whose source is not staged and whose behaviour is
therefore outside the scope of these stories.

---

## Metadata

| Field | Value |
|---|---|
| Module | AdHoc Organization Booking Billing |
| Module No. | S703 |
| Primary Program | SPM077 |
| Controller | SPM077CL |
| Menu | Music School Administration (source manifest row S703) |
| Access Level | 1 (hardcoded in the controller) |
| Source Files | SPM077CL.CLP, SPM077.RPG, SPM077FM.DSPF |
| Business Area | Music School Administration -- organization/studio booking family |
| Primary Users | School administration users (fee/billing staff) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the AdHoc Organization Booking Billing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Identifying the Payer | US-002, US-003 | Entering or searching the paying customer |
| Epic 3: AdHoc Booking and Billing Entry | US-004, US-005 | Accepting the payer and processing several in a row |
| Epic 4: Session and Exit | US-006 | Leaving the module cleanly |

---

## How to Access This Module

This module is accessed from the Music School Administration menu, per the source
manifest ("Menu and Programs - 16122026 SCH_Fritz.csv", row S703). Access is subject to
the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | S703 -- AdHoc Organization Booking Billing | SPM077CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the AdHoc Organization Booking Billing module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to AdHoc Organization Booking Billing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the AdHoc Organization Booking
Billing module,
**so that** organization booking billing data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member selects the module, when the system checks the user's identity
  against the list of registered School Users at the minimum access level for this
  module, then only users who pass the check are allowed in.
- Given an authorised user passes the access check, then the payer entry screen opens
  immediately with the current date and time shown in the header.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access
level 1 applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date
user accounts and access levels. If the register or the authority program is
unavailable, no one can open this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently
before any screen is displayed. If the user passes, the AdHoc Organization Booking
Billing screen opens immediately. If the user does not pass, the system returns quietly
to the calling menu. (green-screen title: 'AdHoc Billing For Organization Booking ')

---

## Epic 2: Identifying the Payer

This epic covers how the user identifies the paying customer (payer) for the ad-hoc
organization booking billing -- either by typing the payer number or by using the payer
search screen.

---

### US-002 | Enter and Validate a Payer Number

**As a** school administration user,
**I want to** type the payer number directly and have the system confirm whose account
it is,
**so that** I bill the correct organization without having to look the number up.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a valid payer number and press Enter: the system looks up the payer in
  the Payer Account table (the lookup always uses the fixed type code '0') and displays
  the payer's name and account reference on the screen.
- Given I type a payer number that does not exist in the Payer Account table and press
  Enter: the system shows "Payer Number not exist, please check !", clears the payer
  name, marks the payer number field, and waits for a corrected number.
- Given I press Enter with no payer number: the system shows "Payer Number cannot be
  blank !" and waits for a number.
- Given a payer is validated: the payer name and account reference are display-only; I
  cannot edit them on this screen.

**Business Rules Covered:** BR-003 (payer number must not be blank), BR-004 (payer must
exist in the Payer Account table with type code '0'), BR-005 (payer name and account
reference auto-displayed)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). A full-screen form (24 rows x 80 columns). Header shows the
system name, the current date (row 1) and time (row 2). Body: "Payer Number.:" entry
field (numeric, up to 8 digits) on row 8; payer name displayed in pink on row 8; account
reference displayed on row 9. Footer: "Cmd 01 = Return", "Cmd 02 = Payer Search",
"Cmd 07 = Accept". Errors appear in red on row 20.

---

### US-003 | Search for a Payer From the Payer Search Screen

**As a** school administration user,
**I want to** open a payer search screen and select a payer without knowing the number,
**so that** I can bill the correct organization even when I only remember the name or
other details.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the entry screen: a separate payer search screen opens.
- Given I select a payer in the search screen and return: the payer number is filled in
  on the entry screen and immediately re-validated against the Payer Account table.
- Given the search returns nothing: the entry screen shows "Payer Number cannot be
  blank !" and waits for input.
- Note: the search screen's own layout and search criteria are not documented here --
  its program (SPM064) is not staged. Unable to determine from source code.

**Business Rules Covered:** BR-006 (Cmd02 opens the payer search and the result is
re-validated), BR-003, BR-004 (validation applies to the returned number)

#### User Interface

**Screen:** AdHoc Organization Booking Billing -- Payer Search (the entry screen offers
the "Cmd 02 = Payer Search" key on row 22). The search itself runs on a separate screen
owned by program SPM064. (green-screen title: 'AdHoc Billing For Organization Booking '
on the entry screen; search screen title not available -- SPM064 not staged)

---

## Epic 3: AdHoc Booking and Billing Entry

This epic covers the hand-off of the validated payer to the booking and billing screen
and the ability to process several payers in one session.

---

### US-004 | Accept the Payer and Open the Booking and Billing Screen

**As a** school administration user,
**I want to** accept a validated payer and have the booking and billing screen open for
that payer,
**so that** I can enter the ad-hoc organization booking and the related billing in one
continuous transaction.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a payer number has been validated (payer name and account reference displayed)
  and I press Cmd07 (Accept): the booking and billing screen (SPM078) opens, receiving
  my user identity and the payer number.
- Given I have not validated a payer: I cannot reach the booking screen -- the blank
  check (error 01) and the existence check (error 02) block the path first.
- Given the booking screen is open: everything that happens there (booking entry,
  billing, records written) is handled by SPM078 and is outside this module. Unable to
  determine from source code for SPM078.

**Business Rules Covered:** BR-007 (Cmd07 hands the payer to SPM078 with the internal
number and payer number), BR-003, BR-004 (validation is a precondition)

#### User Interface

**Screen:** AdHoc Organization Booking Billing -- Accept (the "Cmd 07 = Accept" key is
shown in red at row 22). On acceptance the booking and billing screen (SPM078) takes
over. (green-screen title: 'AdHoc Billing For Organization Booking ' on the entry
screen; SPM078 screen title not available -- SPM078 not staged)

---

### US-005 | Process Multiple Payers in One Session

**As a** school administration user,
**I want to** return to a clean entry screen after finishing one organization's
booking billing,
**so that** I can process the next payer immediately without re-entering the menu.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I have been working on the booking and billing screen and control returns to
  this module: the payer number, payer name, and account reference are cleared and the
  clean payer entry screen is displayed again.
- Given I want to stop working: I can exit the module from the entry screen (see US-006).
- Note: the staged source contains an additional "exit after the booking screen" branch
  keyed on a return flag, but that flag is only ever set when the user presses Cmd01 on
  the entry screen (which exits directly). As staged, the post-booking-screen exit
  branch appears unreachable. Unable to determine from source code how the running
  system actually behaves when the next screen requests an exit.

**Business Rules Covered:** BR-008 (reinitialise on return from the booking screen),
BR-010 (no records are written by this module)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). On return from the booking screen, row 8 (payer number, payer
name) and row 9 (account reference) are blank and ready for the next payer.

---

## Epic 4: Session and Exit

This epic covers how the user leaves the module.

---

### US-006 | Exit the Module

**As a** school administration user,
**I want to** leave the module at any time from the entry screen,
**so that** I can return to the menu without affecting any data.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I am on the payer entry screen and I press Cmd01 (Return): the module closes
  and I am returned to the calling menu.
- Given I exit: no records are created, updated, or deleted by this module (it is
  read-only), so exiting is always safe.

**Business Rules Covered:** BR-009 (Cmd01 exits), BR-010 (read-only module)

#### User Interface

**Screen:** AdHoc Organization Booking Billing (green-screen title: 'AdHoc Billing For
Organization Booking '). The "Cmd 01 = Return" key is shown at row 22, column 3.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Downstream screen not documented | The booking and billing screen (SPM078) is where the actual billing happens, but its source is not staged. Nothing in this module's documentation describes what is entered or written there. | US-004, US-005 |
| Payer search not documented | The payer search screen (SPM064) source is not staged; its search criteria and layout are unknown. | US-003 |
| Payer table structure unknown | Only the four payer fields used by this module are known; the full Payer Account table definition is not staged. | US-002 |
| Organization-customer check unverified | A message defined in this module ("This is not Organization Customer, please check !") is never raised here. If a business rule restricts this entry to organization customers, the enforcement point cannot be confirmed from staged source. | US-002, US-004 |
| Copy/paste residue | The module was clearly copied from the studio booking variant (wrong description in the program header, unused invoice-view file definition, unused file reference, unused date conversion, unused system-date read, three unused error messages). Harmless at runtime, but a maintenance and migration risk. | All |
| Post-booking-screen exit branch appears unreachable | The branch that would exit the module after the booking screen relies on a flag that the staged source never sets on that path. The real exit behaviour of the running transaction is unproven. | US-005 |
| Minimum access level is hardcoded | The required access level (1) is set in the program source code. Changing it requires a code change and recompile, not a configuration setting. | US-001 |
| Shared date utilities | Date/time display depends on shared utility programs that are not part of this module. If they are unavailable in a target environment, the header date/time will not display. | US-001 |

---

## Considerations for Modernisation

1. **Share the payer-selection step across the booking family.** The entry screens of
   the SPM0xx organization/studio booking modules are near-identical copies. A single
   shared "select and validate payer" component (web or modernized) would eliminate the
   duplicated code and the divergent stale messages.

2. **Document or remove the unused messages.** Messages 03, 04 and 05 ("no Booking to
   View", "not Organization Customer", "record in StudioBooking") are never raised by
   this module. Confirm with the business owners which screen is meant to raise them and
   wire them up, or remove them.

3. **Fix the module description.** The program header says "AdHoc Studio Booking
   Billing" while the module is the organization variant; correct the comment and the
   display-file leftovers (unused file reference, unused invoice-view definition).

4. **Make the access level configurable.** The minimum access level is currently a fixed
   value in the controller. In a modern system this should be configurable through the
   security administration screens.

5. **Replace shared date utilities with built-in date handling.** The header date/time
   depends on a chain of external date utilities. Modern IBM i handles date formats
   natively, removing the dependency.

6. **Define explicit error handling for the payer search call.** If the search program
   fails, the staged code transfers to a label that is not defined. A modern
   implementation needs an explicit, tested error path (for example, an on-screen
   "search failed, please retry" message).

7. **Clarify the return contract with the booking screen.** The next screen (SPM078) and
   this screen have an implicit return-flag convention that appears broken as staged.
   Define and test the contract: what does the booking screen return, and how does the
   user exit the whole transaction.

8. **Verify the organization-customer rule end-to-end.** If only organization customers
   may use this entry, confirm where the check happens (this module or the booking
   screen) and make it visible to users.

---

*Document standard: Business View v2 | December 2026*
*Stories traced to local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077CL.CLP, SPM077FM.DSPF)*
