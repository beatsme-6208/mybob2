# LIC/SAT Tchr Token Pay Gen Dt Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LIC/SAT Teacher Token
Pay Generate Date Enquiry module (SFC814, no CL controller) from the perspective of the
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
| Module | LIC/SAT Tchr Token Pay Gen Dt Enq |
| Primary Program | SFC814 |
| Controller | None -- no CLP wrapper (called directly from the menu/job) |
| Menu | Music School Administration -- Teacher Token Pay (LIC/SAT) (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |
| Primary Users | Payroll administration users, Finance users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC814.RPG, SFC814FM.DSPF (staged) |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Reviewing Generation Timing | US-001, US-002 | Browsing the token pay generation process dates and their update audit trail |
| Epic 2: Navigation | US-003 | Entering and leaving the enquiry |

---

## How to Access This Module

The menu calls SFC814 directly -- there is no controller and no in-module authority
check. Access is governed by the calling menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Token Pay (LIC/SAT) | (option number not confirmed from source) | SFC814 |

---

## Epic 1: Reviewing Generation Timing

This epic covers browsing the LIC/SAT teacher token pay generation process timing
records and their update audit information.

---

### US-001 | Browse Token Pay Generation Timing Records from a Chosen Month

**As a** Payroll Administration user,
**I want to** list all LIC/SAT teacher token pay generation process timing records
starting from a month I choose,
**so that** I can see when the token pay generation processes are scheduled to run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the "Start at Process Month" field is pre-filled with the
  current system month (6-digit year-month derived from the system date).
- Given I change the month and trigger a change (Enter with a modified field), then the
  list is cleared and reloaded with every timing record from that month onward, up to
  15 rows on screen at a time.
- Given records exist from the entered month onward, then each row shows: process month,
  process item day, start month, end month, number of months, update date (displayed as
  DD/MM/YYYY), update time, and the update-by name.
- Given no records exist from the entered month onward, then the subfile is displayed
  empty with no error message.
- Given I use the Roll keys, then I page through the loaded rows of the list.
- Given I leave the month field blank or enter an invalid value, then no validation
  message is produced (the module performs no validation); the list simply reflects the
  file positioning result.

**Business Rules Covered:** BR-002 (default current month), BR-003 (listing from entered
month to end of file), BR-004 (row content), BR-006 (paging), BR-008 (no validation)

#### User Interface

**Screen:** LIC/SAT Tchr Token Incentive Gen Dt Enq (green-screen title at row 2,
program name 'SFC814' at row 2 col 2, system date top right). Entry field "Start at
Process Month" at row 3. Column headings at rows 5-6. Detail rows at row 7 of the
subfile (15 per page, subfile size 16). Footer: 'Cmd 01 = Return' at row 24.

---

### US-002 | See When Each Generation Process Item Was Last Updated and By Whom

**As a** Payroll Administration user,
**I want to** see the update date, update time, and update-by user for each generation
timing record,
**so that** I can confirm when and by whom the token pay schedule was last changed.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the name lookup logic is
reversed as written -- see BR-005)

#### Acceptance Criteria

- Given a listed record, then its update date is shown in DD/MM/YYYY format and its
  update time in HH:MM:SS format.
- Given the update-by user number exists in the School User master, then the "By" column
  shows the user's name -- NOTE: as written in the source, the name is moved to the
  display field when the School User lookup does NOT find a match; on a successful match
  the field keeps its previous value. The effective on-screen behaviour must be
  confirmed on the live system (BR-005, flagged as a technical observation).

**Business Rules Covered:** BR-004, BR-005

#### User Interface

**Screen:** LIC/SAT Tchr Token Incentive Gen Dt Enq. Update date at row 7 col 39, time
at col 50, By name at col 59 of each detail row.

---

## Epic 2: Navigation

---

### US-003 | Exit the Enquiry at Any Time

**As a** Payroll Administration user,
**I want to** leave the enquiry with the Return key,
**so that** I can get back to the menu quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) on any screen pass, then the program ends and I return to
  the calling menu.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-007 (read-only), BR-001 (no in-module security)

#### User Interface

**Screen:** 'Cmd 01 = Return' label at row 24, col 2. The screen declares function key
CF01.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Timing file layout unknown | The SFCTPT file definition is not staged; field meanings are inferred from names and column labels. | US-001, US-002 |
| Update-by name logic reversed | The name lookup displays on lookup failure as written; the By column may be wrong. | US-002 |
| No input validation | Invalid months are accepted silently. | US-001 |
| No authorisation gate | No School User check inside the module. | US-003 |
| DAT508 not in staged inventory | The system-date utility is not staged; confirm availability in the target environment. | US-001 |

---

## Considerations for Modernisation

1. **Fix the update-by name lookup** so the name is shown only on a successful School
   User match.
2. **Validate the process month input** (6 digits, plausible range) before positioning
   the file.
3. **Add a standard authorisation wrapper** if the listing is sensitive.
4. **Use native date handling** instead of DAT507/DAT508.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814FM.DSPF*