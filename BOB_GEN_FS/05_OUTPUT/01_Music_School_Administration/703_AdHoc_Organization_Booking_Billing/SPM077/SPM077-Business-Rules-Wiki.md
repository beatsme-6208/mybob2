# AdHoc Organization Booking Billing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the AdHoc
Organization Booking Billing module (SPM077) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code (SPM077CL, SPM077, SPM077FM).
Statements marked "Unable to determine from source code" indicate areas where the staged
source does not provide sufficient evidence to make a definitive claim.

This module is the first (entry) screen of the ad-hoc organization booking billing
transaction. It identifies and validates the paying customer (payer), then hands the
payer over to the next screen (SPM078) where the actual booking and billing is entered.
SPM078's source is not staged; its behaviour is not described in this document.

**DDS screen references:** SCRN1 (payer entry) -- confirmed from local read of
SPM077FM.DSPF. Green-screen title: 'AdHoc Billing For Organization Booking '.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The AdHoc Organization Booking Billing module allows authorised school staff to start an
ad-hoc billing transaction for an organization's studio booking. On a single screen the
user enters or searches for a payer (paying customer), the system validates the payer
against the Payer Account table and displays the payer's name and account reference, and
-- on acceptance -- the system opens the next screen where the booking details and
billing are entered.

This module itself performs no create, update, or delete of any business record. It is a
read-only entry and validation step; all booking and billing data is handled by the next
screen's program (SPM078), whose source is not staged in this project.

| Property | Value |
|---|---|
| Module Name | AdHoc Organization Booking Billing |
| Module No. (source manifest) | S703 |
| Primary Program | SPM077 |
| Controller | SPM077CL |
| Screen File | SPM077FM |
| DDS Record Formats | SCRN1 (payer entry, 24 rows x 80 columns) |
| Primary Database File | SPMPAX -- Payer Account (lookup only) |
| Related Files | MENUCTL (screen header/footer), INVDAT (system current date) |
| Downstream Program | SPM078 -- booking/billing next screen (source not staged) |
| Business Area | Music School Administration -- organization/studio booking family |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The source manifest
("Menu and Programs - 16122026 SCH_Fritz.csv", row for S703) lists the called program as
SPM077CL. Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the AdHoc Organization Booking Billing option |
| 4 | The system silently checks the School User registration and access level |
| 5 | If authorised, the AdHoc Organization Booking Billing screen (SCRN1) opens |

If the access check fails, the program ends silently and the user is returned to the
calling menu with no message.

---

## 3. User Stories

The full user stories, acceptance criteria, and screen detail are in the companion
document SPM077-User-Stories.md.

- US-001: Secure Access to AdHoc Organization Booking Billing
- US-002: Enter and Validate a Payer Number
- US-003: Search for a Payer From the Payer Search Screen
- US-004: Accept the Payer and Open the Booking and Billing Screen
- US-005: Process Multiple Payers in One Session
- US-006: Exit the Module

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SPM077CL) retrieves the IBM i user profile and calls the
school user authority program SGM580 with the user profile, a fixed school user type, the
minimum access level, and the program name 'SPM077'. If the check does not return 'OK',
the program ends immediately with no message to the user.

**Business Impact:**
- Pass: SCRN1 (green-screen title: 'AdHoc Billing For Organization Booking ') opens.
- Fail: The program exits silently. The user returns to the calling menu.

Source: SPM077CL.CLP -- SGM580 call and cancellation-code check.

### BR-002: Access Level Minimum of 1 (Hardcoded)

**Rule:** The minimum access level required to use this module is 1.

**Detail:** The threshold is fixed in the controller program. It cannot be changed
through any configuration screen -- a source code change and recompile are required.

Source: SPM077CL.CLP -- minimum-level variable initialised to 1.

### BR-003: Payer Number Must Not Be Blank

**Rule:** A payer number must be present before the system will do anything with the
screen content. If the payer number is zero (blank) when the user presses Enter or the
Accept key, or when the payer search returns nothing, the system rejects the input.

**Business Impact:**
- Fail: Error "Payer Number cannot be blank !" is shown and the payer number field is
  marked. The user must enter a payer number before continuing.

Source: SPM077.RPG -- zero-check on payer number with error message 01.

### BR-004: Payer Number Must Exist in the Payer Account Table

**Rule:** The entered payer number must exist as a record in the Payer Account table.
The lookup key is the payer number combined with a fixed type code of '0' that the
program always supplies. If no matching record is found, the system rejects the input.

**Business Impact:**
- Fail: Error "Payer Number not exist, please check !" is shown, the payer name is
  cleared, and the payer number field is marked. The user must correct the number.

Source: SPM077.RPG -- payer account lookup by payer number plus fixed type code, error
message 02 on miss.

### BR-005: Payer Name and Account Reference Are Auto-Displayed (Read-Only)

**Rule:** When a valid payer is found, the payer's name and account reference (the
internal customer account number) are loaded from the Payer Account table and displayed
on the screen. Both are display-only; the user cannot edit them on this screen.

**Business Impact:**
- The user gets immediate confirmation of whose account will be billed before proceeding
  to the booking and billing screen. The account reference is also carried forward to
  the next screen.

Source: SPM077.RPG -- copy of account reference and payer name fields to the screen on a
successful lookup.

### BR-006: Cmd02 Opens the Payer Search Screen

**Rule:** Pressing Cmd02 (Payer Search) opens a separate payer search screen (SPM064)
where the user can find a payer. When the search returns, the returned payer number is
immediately validated against the Payer Account table exactly as if it had been typed in.

**Business Impact:**
- Users who do not know the payer number can still find and select the correct payer.
- Whatever the search screen returns is re-validated, so a stale or invalid number cannot
  reach the booking screen.

Source: SPM077.RPG -- Cmd02 block: call to SPM064 followed by payer account lookup.

### BR-007: Cmd07 Accept Hands the Payer to the Booking and Billing Screen

**Rule:** Pressing Cmd07 (Accept) with a validated payer number opens the next screen of
the transaction (SPM078). The system passes the authenticated user's internal number and
the payer number. What happens on that screen (booking entry, billing) is outside this
module.

**Business Impact:**
- Pass: The booking/billing screen opens for the selected payer.
- The payer validation of BR-003 and BR-004 must have passed for the user to reach this point.

Source: SPM077.RPG -- Accept block: call to SPM078 with internal number and payer number.

### BR-008: After Returning From the Booking Screen the Entry Screen Reinitialises

**Rule:** When control returns from the booking/billing screen, the program checks a
return flag. If the flag indicates the user chose to return to this module's start, the
module exits. Otherwise the payer number, payer name, and account reference are cleared
and the entry screen is displayed again for the next payer.

**Business Impact:**
- The user can process several organization booking billings in one session without
  re-entering through the menu.
- Note: in the staged source the return flag is only ever set when the user presses
  Cmd01 on this screen, which exits the program directly; the exit path after returning
  from the booking screen therefore appears to be unreachable. See Known Gaps.

Source: SPM077.RPG -- return handling after the call to SPM078.

### BR-009: Cmd01 Returns to the Menu

**Rule:** Pressing Cmd01 (Return) on the entry screen exits the module and returns to
the calling menu.

Source: SPM077.RPG -- Cmd01 block: sets the return flag and ends the program.

### BR-010: This Module Is Read-Only

**Rule:** SPM077 performs no create, update, or delete of any database record. It reads
the Payer Account table for lookups and the system control and current-date records for
screen decoration only. All booking and billing data changes happen in the downstream
program SPM078.

**Business Impact:**
- Running this module cannot corrupt booking or billing data. No records are written
  even if the user accepts a payer.

Source: SPM077.RPG -- no write, update, or delete operations present in the staged source.

### BR-011: Screen Shows the Current Date and Time

**Rule:** The entry screen header shows the current system date (converted to include
the century) and the current time. The date is obtained through shared date utility
programs rather than by reading the system date directly.

**Business Impact:**
- The user can see when the transaction is being processed. If the shared date utilities
  are unavailable in a target environment, the date/time display will fail.

Source: SPM077.RPG -- calls to the shared date utilities and the time function at
program start.

### BR-012: Screen Header and Footer Come From the System Control Record

**Rule:** The centred system name shown across the top of the screen and the footer
text line are taken from a single shared system control record (MENUCTL). The control
record is read at program start and is never updated by this module.

Source: SPM077.RPG -- chain to MENUCTL at program start.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option S703 selected] --> B[SPM077CL retrieves user profile]
    B --> C{SGM580 school user check with access level 1 passes}
    C -->|not authorised| X[Exit silently to menu]
    C -->|authorised| E[Load screen header from MENUCTL, fetch current date and time]
    E --> G[SCRN1 displayed: payer number entry, date, time]
    G --> H{User action}
    H -->|Cmd01 Return| X
    H -->|Cmd02 Payer Search| J[SPM064 payer search screen returns a payer number]
    J --> N{Payer number zero}
    H -->|Enter or Cmd07 Accept| N
    N -->|yes| O[Error 01: Payer Number cannot be blank]
    N -->|no| P{Payer found in Payer Account table with type code 0}
    P -->|no| Q[Error 02: Payer Number not exist]
    P -->|yes| L[Load payer name and account reference onto screen]
    L --> S{Cmd07 Accept pressed}
    S -->|no| G
    S -->|yes| T[SPM078 booking and billing screen called with internal number and payer number]
    T --> U{Return flag set to Return}
    U -->|yes| X
    U -->|no| V[Clear payer number, payer name, account reference]
    V --> G
    O --> G
    Q --> G
```

Numbered walkthrough:

1. The user selects AdHoc Organization Booking Billing from the menu. SPM077CL
   retrieves the user profile and calls SGM580 (school user type, minimum level 1,
   program name SPM077). On failure the program exits silently.
2. On success SPM077 loads the system control record (screen header/footer), reads the
   system current-date record, obtains the current date with century via the shared date
   utility, and displays SCRN1 with the date and time.
3. The user either types a payer number, or presses Cmd02 to open the payer search
   screen (SPM064) and select one.
4. On every screen cycle (Enter or Cmd07), the system checks:
   - Payer number is zero: error 01 "Payer Number cannot be blank !", back to SCRN1.
   - Payer number not found in the Payer Account table (payer number plus fixed type
     code '0'): error 02 "Payer Number not exist, please check !", payer name cleared,
     back to SCRN1.
   - Payer found: payer name and account reference are displayed.
5. If Cmd07 (Accept) was not pressed in that cycle, control returns to SCRN1.
6. If Cmd07 was pressed, SPM078 is called with the internal number and payer number.
   When SPM078 returns, the program either exits (return flag) or clears the payer
   fields and re-displays SCRN1 for the next payer.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Payer Number (Enter, Cmd07, or after Cmd02) | Must not be zero/blank | "Payer Number cannot be blank !" -- payer field marked, back to SCRN1 |
| V-002 | SCRN1 | Payer Number (Enter, Cmd07, or after Cmd02) | Must exist in the Payer Account table, key = payer number plus fixed type code '0' | "Payer Number not exist, please check !" -- payer name cleared, payer field marked, back to SCRN1 |
| V-003 | SCRN1 | Return from Cmd02 payer search (SPM064) | The search program must return normally | The program has a defined error transfer for a failed search call, but the transfer target is not defined in the staged source. Unable to determine from source code. |

---

## 7. Data Entities

### Payer Account (SPMPAX)

**Purpose:** Register of payers (paying customers) for the school. This module reads it
only, to validate the entered payer and to display the payer name and account reference.
The file definition is not staged; only the fields used by SPM077 are documented here.

| Business Field Name | Description | Rule |
|---|---|---|
| Payer Number | Numeric identifier of the payer; entered by the user on SCRN1 | 8-digit numeric entry field; must exist with type code '0' (BR-004) |
| Type Code | Fixed part of the Payer Account lookup key supplied by this program | Always '0' in this module; business meaning of the code values: Unable to determine from source code |
| Account Reference | Internal customer account number of the payer | Display-only on row 9 of SCRN1; carried forward to SPM078 |
| Payer Name | Name of the payer | Display-only on row 8 of SCRN1 (pink) |

### System Control (MENUCTL)

**Purpose:** Single shared control record providing the centred system name (screen
header, row 1) and the screen footer text (row 21). Read-only for this module.

| Business Field Name | Description |
|---|---|
| System Name (centred) | Shown centred in the top header row |
| Screen Name | Footer line shown at the bottom of SCRN1 |

### Current Date (INVDAT)

**Purpose:** System current-date record. The module opens and reads it at startup, but
the displayed date is actually derived through the shared date utility (BR-011); the
record read at startup is not used further by any visible screen logic.

### School User (via SGM580)

**Purpose:** Register of authorised school staff. Used by the authentication gate before
SCRN1 opens. The authenticated user's internal number is passed to SPM077 and forwarded
to SPM078.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (called by SPM077CL with minimum level 1 and program name 'SPM077') | Available (known-available shared utility, batch spec 10.5 list) |
| SPM064 | Payer search screen (Cmd02); returns the selected payer number | Not found (source not staged) |
| SPM078 | Booking and billing next screen (Cmd07); receives internal number and payer number | Not found (source not staged) |
| DAT508 | Current date with century for the screen header | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | Date format conversion (day-month-year to year-month-day) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATCHG | Date conversion sub-utility (called by DAT508, not directly by SPM077) | Available (known-available shared utility) |
| DAT505 | Date utility (called by DAT508, not directly by SPM077) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SPMPAX -- Payer Account | Read (lookup by payer number plus type code) | File definition not staged; fields PAYNUM, STYPE, SPXAR#, SPXNAM used |
| MENUCTL -- System Control | Read (single control record at startup) | Available (CTLSRC, staged) |
| INVDAT -- Current Date | Read (opened, read, closed at startup) | System current-date file; staged copy available |
| SPMIVHL1 -- Invoice View (logical file on SPMIVH) | Defined in the program's file section but never accessed | Stale definition carried over from a template; the logical file definition is staged (SPMIVHL1.lf), the base file SPMIVH is not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SPM077CL with the IBM i user profile, school user type, minimum level 1, and program name 'SPM077' |
| Access level | Hardcoded as 1 in SPM077CL; requires a source change to modify |
| Failure behaviour | If the authority check does not return 'OK', the controller ends the program silently with no message |
| Record locking | Not applicable -- the module performs no writes |
| No confirmation prompts | Not applicable -- no deletions or updates in this module |
| Downstream authority | SPM078 (next screen) is called from within an already-authenticated session; its own checks: Unable to determine from source code (SPM078 not staged) |

---

## 10. Error Messages

All error messages are stored in a compile-time message table in SPM077 (5 entries,
60 characters each). Only messages 01 and 02 are referenced by the staged source.

| ID | Message Text (verbatim) | When Shown | Screen Location |
|---|---|---|---|
| 01 | "Payer Number cannot be blank !" | Payer number is zero on Enter, Cmd07, or after a Cmd02 search that returned nothing | SCRN1 row 20, highlighted red; payer number field marked |
| 02 | "Payer Number not exist, please check !" | Payer number (with type code '0') not found in the Payer Account table | SCRN1 row 20, highlighted red; payer name cleared; payer number field marked |
| 03 | "Payer has no Booking to View, please check !" | Not referenced anywhere in the staged SPM077 source | -- (stale template message; the twin program SPM073 contains a commented-out block that uses this message for an outstanding-invoice check) |
| 04 | "This is not Organization Customer, please check !" | Not referenced anywhere in the staged SPM077 source | -- (stale message; the organization-customer check, if any, would be in SPM078: Unable to determine from source code) |
| 05 | "This customer has record in StudioBooking, key in by Payer!" | Not referenced anywhere in the staged SPM077 source | -- (stale message relating to studio booking records) |

> **Note:** Messages 03, 04 and 05 are carried over from the family template (see SPM073,
> the near-identical sibling module). Their wording is preserved verbatim as it appears in
> the source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Downstream screen source not staged | SPM078 (the booking and billing screen) is not staged. What the user actually enters, what is billed, and what records are written after Cmd07 Accept cannot be documented from this module. | BR-007, BR-008 |
| Payer search program not staged | SPM064 (Cmd02 payer search) is not staged. The search criteria and results layout are unknown; only its interface (returns a payer number) is provable. | BR-006 |
| Payer Account file definition not staged | SPMPAX's full field list, key structure and library are unknown; only the four fields used by SPM077 are documented. | BR-004, BR-005 |
| Unused message 04 suggests a missing check | "This is not Organization Customer, please check !" is defined but never raised by SPM077. If the organization-customer validation lives in SPM078, it is not verifiable from staged source. | BR-004 |
| Copy/paste residue in the source | The RPG header comment says "AdHoc Studio Booking Billing" (the studio variant, not organization); the display file references the INVMST file without using it; an invoice-view file (SPMIVHL1) is defined but never accessed; a date conversion is performed whose result is never used; the system date record is read at startup and never used. These leftovers are harmless at runtime but complicate maintenance and migration. | -- |
| Return-from-next-screen exit path appears unreachable | After SPM078 returns, the program can only exit if a return flag was set; that flag is only ever set when the user presses Cmd01 on this screen, which exits directly. The exit branch after the next screen therefore appears to be dead code in the staged source. | BR-008 |
| Undefined error transfer for the search call | If the SPM064 search call fails, the program is written to transfer to a label that is not defined in the staged source. Behaviour in that situation: Unable to determine from source code. | V-003 |
| Minimum access level hardcoded | Level 1 is fixed in the controller; changing it requires a code change and recompile. | BR-002 |
| Shared date utilities | Date display depends on DAT508/DAT507 (and their sub-utilities). If they are absent from a target environment, the screen date/time will not display. | BR-011 |

---

## 12. Considerations for Modernisation

1. **Consolidate the family entry screens.** SPM077 is a near-identical twin of SPM073
   (View Organization Booking Detail) and its siblings in the SPM0xx booking family. A
   single shared "select and validate payer" component would remove the duplicated code
   and the divergent stale messages.

2. **Remove the copy/paste residue.** Delete the unused invoice-view file definition,
   the unused INVMST display-file reference, the unused date conversion, the unused
   system-date read, and the unused error messages 03-05 (or wire them to real checks).

3. **Fix the header description.** The RPG header comment reads "AdHoc Studio Booking
   Billing" but the module is the organization variant; correct the comment so future
   maintainers are not misled.

4. **Make the access level configurable.** The minimum level (1) is hardcoded in the
   controller; it should be a security configuration parameter.

5. **Replace shared date utilities with built-in date handling.** Modern IBM i handles
   date formats natively, removing the DAT508/DAT507/DATCHG/DAT505 dependency chain.

6. **Define explicit error handling for the payer search call.** The failed-search error
   transfer currently points at an undefined label; replace with an explicit, tested
   error path.

7. **Review the return handling from the booking screen.** The exit branch after SPM078
   appears unreachable; either the next screen should return a real flag or the branch
   should be removed, and the reinitialise behaviour (clear payer fields) should be the
   documented path.

8. **Verify the organization-customer rule end-to-end.** Message 04 implies a business
   rule (only organization customers may use this entry) that cannot be confirmed from
   this module's source; confirm where and how it is enforced with the business owners.

---

*End of SPM077 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: 01_SOURCE_FILE\SPM077CL_AdHoc_Organization_Booking_Billing\ (SPM077.RPG, SPM077CL.CLP, SPM077FM.DSPF)*
*Document standard: Business View v2 | December 2026*
