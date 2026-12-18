# LIC/SAT Teacher Token Pay Rate Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LIC/SAT Teacher Token
Pay Rate Enquiry module (SFC815CL/SFC815) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | LIC/SAT Teacher Token Pay Rate Enq |
| Primary Program | SFC815 |
| Controller | SFC815CL (pass-through; no authority check) |
| Menu | Music School Administration -- Teacher Token Pay (LIC/SAT) (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |
| Primary Users | Payroll administration users, Finance users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC815CL.CLP, SFC815.RPG, SFC815FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Reviewing Rate Records | US-001, US-002 | Browsing rate records and viewing one record in detail |
| Epic 2: Controlling the Search | US-003 | Defaulting and validating the start effective date |
| Epic 3: Navigation | US-004 | Exiting the enquiry |

---

## How to Access This Module

The menu calls SFC815CL, which calls SFC815 directly with no authority check. Access is
governed by the calling menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Token Pay (LIC/SAT) | (option number not confirmed from source) | SFC815CL |

---

## Epic 1: Reviewing Rate Records

---

### US-001 | Browse LIC/SAT Token Pay Rate Records from a Chosen Effective Date

**As a** Payroll Administration user,
**I want to** list all LIC/SAT teacher token pay rate records starting from an effective
date I choose,
**so that** I can check which token incentive rate applies and from when.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens with no date supplied by the caller, then the Start at
  Effective Date field is pre-filled with the effective date of the first rate record
  whose end date is open (zero) or still current (on/after today); if none exists, with
  the last record scanned's effective date.
- Given I enter a valid date and press Enter, then the list is cleared and reloaded with
  every rate record from that date onward, 15 rows per page.
- Given a listed record, then the row shows: effective date and end date (DD/MM/YYYY;
  an open-ended record shows a zero end date), description, working hours From and To,
  and the token percentage.
- Given no records exist from the entered date onward, then the subfile shows no rows
  and no error is raised.
- Given I use the Roll keys, then I page through the loaded rows.

**Business Rules Covered:** BR-003 (default date), BR-004 (date validation), BR-005
(listing from date to end of file), BR-006 (row content)

#### User Interface

**Screen:** LIC/SAT Tchr Token Incentive Pay Rate Enq (title row 2, program name
'SFC815' at row 2 col 2, system date/time top right). Entry field "Start at Effective
Date" at row 3, col 28. Column headings rows 5-6: Sel / Effective Date / End Date /
Description / Hrs From / Hrs To / Token %. Detail rows at row 7 (15 per page, subfile
size 16). Footer row 24: 'Cmd 01 = Return' and 'Sel: I-Enq'.

---

### US-002 | View the Full Detail of One Rate Record

**As a** Payroll Administration user,
**I want to** open a detail screen for a listed rate record,
**so that** I can see its complete validity period, hours band, rate, and who last
updated it.

**Priority:** P1 -- Should Have | **Confidence:** Medium (name lookup quirk BR-008;
detail exit unproven BR-010)

#### Acceptance Criteria

- Given I type 'I' in the Sel column of a listed row and press Enter, then the detail
  screen (SFC815-2, "Lic/Sat Tchr Token Incentive Rate-Enq") opens showing:
  description, effective date, end date, working hours From and To, token %, and the
  last-updated audit block.
- Given the detail screen is open, then it shows the last updated by (user number and
  name), last updated date (DD/MM/YYYY) and time (HH:MM:SS). NOTE: as written, the name
  is moved when the School User lookup fails (BR-008); confirm on the live system.
- Given I close the detail screen and return, then the selection marker on the list row
  is cleared and the list is redisplays. NOTE: the staged source contains no visible
  exit-key test around the detail screen loop; normal exit behaviour is Unable to
  determine from source code (BR-010).
- Given I type any character other than 'I' in the Sel column, then it is silently
  cleared when I press Enter (no detail opens, no message).

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-010

#### User Interface

**Screen:** SFC815-2 detail (SCRN4): Description row 8, Effective Date row 4, End Date
row 6, Working Hrs From row 10, Working Hrs To row 12, Token % row 14, Last Updated By
row 17, Last Updated Date/Time row 18.

---

## Epic 2: Controlling the Search

---

### US-003 | Validate the Entered Effective Date Before Listing

**As a** Payroll Administration user,
**I want to** be told when the date I type is not a real calendar date or outside the
allowed year range,
**so that** I do not get a misleading empty or wrong list.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a date that is not a valid calendar date (checked by the shared date
  checker SGM525), then "Invalid date entered." is shown in red at row 22 and the entry
  field is highlighted; the list is not reloaded.
- Given the date fails the year-range check (shared utility DAT506), then DAT506's
  message is shown in the same error line and the field is highlighted; the list is not
  reloaded.
- Given I leave the date field blank, then no validation runs and the current default
  date remains in effect.

**Business Rules Covered:** BR-004

#### User Interface

**Screen:** SCRN1. Error line at row 22, col 10 (red). Entry field highlighted
reverse-video/protected when indicator 21 is set.

---

## Epic 3: Navigation

---

### US-004 | Exit the Enquiry at Any Time

**As a** Payroll Administration user,
**I want to** leave the enquiry with the Return key,
**so that** I can get back to the menu quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) on the main screen, then the program ends and I return to
  the calling menu.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-009 (read-only), BR-001 (no in-module security)

#### User Interface

**Screen:** 'Cmd 01 = Return' at row 24, col 2; function key CF01 declared on SCRN1.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Rate file layout unknown | The SFCTPX file definition is not staged; field meanings are inferred from names and labels. | US-001, US-002 |
| Name lookup reversed | The detail screen's last-updated-by name shows on lookup failure as written. | US-002 |
| Detail screen exit unproven | No visible exit-key test around the detail loop. | US-002 |
| No authorisation gate | No School User check in controller or program. | US-004 |
| Dead selection mode | The 'M' mode (pick a row and return its date/hours) is unreachable via SFC815CL. | US-001 |

---

## Considerations for Modernisation

1. **Add a standard authorisation wrapper** (SGM580) as used by sibling modules.
2. **Fix the last-updated name lookup** (show name only on successful match).
3. **Add explicit detail-screen exit handling** (F12/F3 or a Cmd key).
4. **Remove or properly expose the dead 'M' selection mode.**
5. **Use native date handling** instead of the shared date utilities.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815FM.DSPF*