# Studio Charges Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Studio Charges
Enquiry module (SRM509CL/SRM509, with companion SRM510) from the perspective of the
people who use it. Stories are written in plain business language, grouped by theme, so
that business stakeholders, product owners, and testers can review them without needing
to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio Charges Enquiry |
| S Number | S567 |
| Primary Program | SRM509 |
| Controller | SRM509CL |
| Companion Program | SRM510 (charge detail enquiry) |
| Menu | Music School Administration -- Studio (option number not confirmed from source) |
| Business Area | Music School Administration -- Studio / Room Booking |
| Primary Users | School administration users, studio/room booking users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SRM509CL.clp, SRM509.rpg, SRM509FM.dspf, SRM510.rpg, SRM510FM.dspf, SGMSRH.pf, SGMSRD.pf, SGMSRDL1.lf (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001, US-007 | How the module is reached, protected, and left |
| Epic 2: Browsing Charges | US-002, US-003, US-006 | Listing, status filtering, paging |
| Epic 3: Using a Charge | US-004, US-005 | Selecting a charge number; drilling into booking details |

---

## How to Access This Module

This module is accessed from the Music School Administration menu (Studio area). The
controller runs a school-user authority check (SGM580, program name 'SRM509') before the
screen opens; users who do not pass the check never see the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Studio | (option number not confirmed from source) | SRM509CL |

---

## Epic 1: Access

---

### US-001 | Open the Studio Charge Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Studio Charges Enquiry from the menu,
**so that** I can look up studio booking charges and their rates.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user profile
  and calls the shared authority check with user type 'SCH', minimum level 1, and
  program name 'SRM509'.
- Given the authority check does not return 'OK', then the program ends and the screen
  does not open.
- Given the authority check returns 'OK', then the charge listing opens at the first
  charge number with the status filter defaulting to Active.

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

Green-screen title: 'Search For Studio Charge Number'. DDS record formats SCRN1
(control), SCRN2 (subfile), SCRN3 (overlay with the error line at row 22).

---

### US-007 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry (or the detail screen) at any time,
**so that** I can return to the menu or to the charge listing.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 on the charge listing, then the enquiry ends and control returns
  to the menu (no charge number is returned to the controller).
- Given I press Cmd01 on the detail screen, then the detail screen closes and the charge
  listing is redisplayed.

**Business Rules Covered:** BR-012

#### User Interface

'Cmd 01 = End' is shown at row 24 of both screens.

---

## Epic 2: Browsing Charges

---

### US-002 | Browse Studio Booking Charges From a Starting Charge Number

**As a** school administration user,
**I want to** list studio booking charges starting from a charge number,
**so that** I can review the charges available for studio booking.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing starts at the first charge number (the
  controller passes zero) and shows: charge number, student indicator, group/individual
  indicator, purpose, instrument department short name, instrument model description,
  minimum booking hours, description, and charge status.
- Given I enter a starting charge number and press Enter, then the listing re-positions
  at that number and reloads from there.
- Given a charge has a blank student indicator (an organisation charge), then it is
  never listed.
- Given a charge's department or instrument model cannot be resolved, then the
  corresponding description fields are left blank (no error).

**Business Rules Covered:** BR-002, BR-004, BR-006

#### User Interface

**Screen:** Search For Studio Charge Number (SCRN1/SCRN2). "Start at Charge Number.:"
at row 4; the header description of the starting charge is shown beside it.

---

### US-003 | Filter the Listing by Charge Status

**As a** school administration user,
**I want to** see only Active, only Inactive, or All charge records,
**so that** I find charges that are currently usable (or have expired).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the status field blank, then all (non-organisation) charges are listed
  without checking their booking periods.
- Given I enter 'A', then a charge is listed only if at least one of its booking detail
  rows covers today (start date on or before today, end date on or after today or
  open-ended).
- Given I enter 'I', then a charge is listed only if at least one of its booking detail
  rows does NOT cover today.
- Given I enter any other value and press Enter, then the message "Status must be A, I
  or Blank." appears in red at row 22 and the listing is not reloaded.

**Business Rules Covered:** BR-003, BR-005

#### User Interface

'Sel All/Active/Inactive rec:' at row 5 with the hint '(A-Active rec, I-Inactive rec,
Blank-All)'.

---

### US-006 | Page Through the Listings

**As a** school administration user,
**I want to** page forward through the charge listing and the detail listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the charge listing, then further charge rows are
  loaded from the current position.
- Given I press the Roll-Up key on the detail screen, then the next page (up to 12
  rows) of booking detail rows is loaded.
- Given I want to page backward, then no roll-down key exists on either screen (I must
  reload from a starting number).

**Business Rules Covered:** BR-011

#### User Interface

'Roll Keys to Page' is shown at row 24 of both screens.

---

## Epic 3: Using a Charge

---

### US-004 | Select a Charge Number for a Calling Program

**As a** school administration user working inside another studio program,
**I want to** pick a charge number from this listing,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given I key 'X' in the Sel column of a charge row and press Enter, then that charge
  number is returned to the caller and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row's charge
  number is returned.
- Given the module was opened from the menu, then the returned value is not used by the
  menu controller (the screen simply closes).

**Business Rules Covered:** BR-007

#### User Interface

'X - Select Code' is shown at row 24, column 41.

---

### US-005 | Drill Into a Charge's Booking Detail Rows

**As a** school administration user,
**I want to** open the detail screen for a charge,
**so that** I can see which stores book the charge, at what hourly rate, and for which
date ranges.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key 'I' in the Sel column of a charge row whose student indicator is not
  blank and press Enter, then the detail screen ("Search For Charge Number Information")
  opens for that charge, listing the store number, hour indicator, start date, end
  date, and hourly booking rate for each booking row, plus the minimum booking hours
  from the charge header.
- Given I key 'I' on a charge whose student indicator is blank, then no detail screen
  opens (the current code has no drill-down path for such charges).
- Given the detail screen opens, then its status field defaults to 'A'; 'A' lists rows
  whose end date is open-ended or on/after today, 'I' lists only rows with a past end
  date, and blank lists all rows.
- Given I change the status field on the detail screen and press Enter, then the detail
  rows reload with the new filter.
- Given I press Cmd01 on the detail screen, then I return to the charge listing with my
  earlier scroll position restored (the mark I used is cleared).

**Business Rules Covered:** BR-008, BR-009, BR-012

#### User Interface

'I-Enquiry Details' is shown at row 24, column 19 of the charge listing. Detail screen
columns: Sel, Charge Number, Stu Typ, Grp/Ind, Usage, Dept, Model Code, Min Hr, School
Num, Hr Ind, Start Date, End Date, Hourly Rate.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No drill-down for non-studio charges | 'I' does nothing for charges with a blank student indicator; the older alternative path is commented out of the source. | US-005 |
| Status semantics differ between screens | The header screen filters charges by "has a detail row covering/not covering today"; the detail screen filters rows by end date vs today. | US-003, US-005 |
| Unbounded first page on the header listing | The page-size loop is commented out; the first load reads until end of file. | US-002, US-006 |
| School parameter not used in row filtering | Any authorised school user sees all non-organisation charges. | US-002 |
| Detail rows cannot be selected from the enquiry path | Row selection only works for maintenance-program callers. | US-005 |

---

## Considerations for Modernisation

1. **Reinstate bounded paging** on the header listing.
2. **Unify or document the two status semantics** (charge level vs row level).
3. **Decide the drill-down behaviour for non-studio charges** (currently a no-op).
4. **Recover the INVDPT definition** and replace TBLF04/DATE10/DAT507 with native
   equivalents.
5. **Consider per-school scoping** of the visible charges.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local reads of 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509FM.dspf and SRM510FM.dspf*
