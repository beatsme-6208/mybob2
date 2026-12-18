# Fixed Pay Teacher Incentive Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Fixed Pay Teacher
Incentive Enquiry module (STC873CL / STC873) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Fixed Pay Teacher Incentive Enq |
| Primary Program | STC873 |
| Controller | STC873CL |
| Menu | Music School Administration -- Fixed Pay / Teacher Incentive (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |
| Primary Users | Payroll administrators, finance reviewers, auditors |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC873CL.CLP, STC873.RPG, STC873FM.DSPF (staged; RPG staging truncated) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the enquiry (menu route) |
| Epic 2: Browsing the Month | US-002, US-003 | Loading, paging and reading the month's rows |
| Epic 3: Drill-Down | US-005 | Per-teacher detail hand-off (STC874) |
| Epic 4: Related Enquiries | US-004 | By-teacher enquiry hand-off (STC875) |

---

## How to Access This Module

| Route | Menu / Caller | Called Program | Notes |
|---|---|---|---|
| Menu enquiry | Music School Administration -- Fixed Pay / Teacher Incentive (option not confirmed) | STC873CL -> STC873 | Payment month defaults to the highest month in the file |

There is no authentication in the controller; access depends on menu visibility and IBM i
object authority.

---

## Epic 1: Access

### US-001 | Open the Incentive Enquiry

**As a** payroll administrator,
**I want to** open the incentive enquiry from the menu,
**so that** I can review what was paid to teachers for a month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, then the controller (STC873CL) calls the enquiry program
  with a 999999 payment month sentinel. No security check runs in the controller; the menu
  and IBM i object authority are the only gates.
- Given no month is supplied, then the program positions the incentive file at the
  HIGHEST payment month present and loads that month's rows.
- Given the incentive file is empty, then the month stays zero and the listing opens
  empty.
- Given the listing opens, then rows show Sel, Teacher number, name, Incentive Month, LA
  Hrs From/To, Fixed Pay, Commission Pay, Computed Pay and Payable-Paid.

**Business Rules Covered:** BR-001, BR-002, BR-009

---

## Epic 2: Browsing the Month

### US-002 | Browse All Incentive Payments for One Month

**As a** payroll administrator,
**I want to** list every incentive payment for a month,
**so that** I can see the whole picture before approving a pay run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Payment Month (YYYY/MM) and press Enter, then the month is validated
  (valid calendar date; within the allowed year range). Invalid input shows "Payment
  month must be in YYYYMM format." or the range message.
- Given a valid month (or blank/zero re-triggering the highest-month default), then the
  subfile reloads with the month's incentive rows, 13 per page.
- Given more rows than one page, then roll keys (03/04) reposition the file and reload the
  page.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

**Screen:** Fixed Pay Teacher Incentive Enquiry (SCRN1, green-screen title 'STC873').
'Payment Month' input (row 4, col 28, 'YYYY/MM' edit). Two-line column headers (rows 6-7):
'Teacher Number / Name / Month / Month / LA Hrs / Hrs / Fixed / Commission / Computed /
Payable-Paid' with the '<-- Incentive -->' grouping hint. Error line on the SCRN3 overlay
(row 21, red). Command line: 'Cmd 01 = Return', 'Cmd 02 = Enq Detail By Tchr',
'Sel: I - View Details', 'Roll Keys to Page'.

---

### US-003 | Understand the Payable-Paid Figure

**As a** finance reviewer,
**I want to** trust the Payable-Paid column,
**so that** I can see what each teacher is actually payable after manual adjustments.

**Priority:** P0 -- Must Have | **Confidence:** Medium (computation is confirmed; the
adjustment source screen is not documented in this module)

#### Acceptance Criteria

- Given a row, then its Payable-Paid is computed live as the sum of the Payment Detail
  lines with payment code 'M' (manual) that belong to the row's Batch#/Seq#.
- Given no manual detail lines exist for the row's batch/seq, then Payable-Paid shows
  0.00 -- by design, not an error.
- Given the amounts were adjusted after the listing loaded, then reopening or re-rolling
  shows the fresh totals (no snapshot is kept).

**Business Rules Covered:** BR-006

---

## Epic 3: Drill-Down

### US-005 | View a Teacher's Incentive Detail for the Month

**As a** payroll administrator,
**I want to** open the detail screen for one teacher from a listing row,
**so that** I can inspect that teacher's incentive breakdown.

**Priority:** P1 -- Should Have | **Confidence:** Low (hand-off confirmed; target program
STC874 is NOT staged -- behaviour Unable to determine from source code)

#### Acceptance Criteria

- Given I type 'I' in the Sel column of a row and press Enter, then the program calls
  STC874 with the row's Teacher Number, Payment Month and Incentive Month.
- Given I type any other non-blank character, then it is silently cleared from the row.
- Given STC874 is unavailable, then the call fails at runtime (IBM i program-not-found);
  STC874's own screens and rules are not documented here.

**Business Rules Covered:** BR-007

---

## Epic 4: Related Enquiries

### US-004 | Hand Off to the By-Teacher Enquiry

**As a** payroll administrator,
**I want to** jump to the by-teacher incentive enquiry for the month I am viewing,
**so that** I can switch from the month view to the teacher view without re-typing.

**Priority:** P2 -- Nice to Have | **Confidence:** High (hand-off confirmed; target is
module S405, staged)

#### Acceptance Criteria

- Given I press Cmd02, then the program calls STC875 with the constant teacher number
  99999 and the current month values.
- Given STC875 treats 99999 as "no teacher given", then the by-teacher screen opens in
  browse-all-teachers mode for that month (its teacher field stays editable).

**Business Rules Covered:** BR-008

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Staged source truncated | The staged RPG ends after the first error-table entry; later logic/messages may exist in the live member. | All |
| STC874 not staged | The per-teacher detail screen (Sel 'I') cannot be specified. | US-005 |
| Physical file layouts not staged | STCFID/STCPRD/STCFIDL2 fields inferred from usage. | US-003 |
| No authentication | No security check in the controller or the program. | US-001 |

---

## Considerations for Modernisation

1. **Recover the full source member and file DDLs** before migration.
2. **Document or recover STC874** so the Sel 'I' path is fully specified.
3. **Add an authentication gate** in the controller.
4. **Replace the 99999/999999 sentinels** with an explicit interface contract.
5. **Consider caching Payable-Paid** if the live manual-adjustment summation becomes slow.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873FM.DSPF*