# Exam Fee Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Fee Enquiry
module (SXM517CL/SXM517) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Fee Enquiry |
| Primary Program | SXM517 |
| Controller | SXM517CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, fee administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM517CL.CLP, SXM517.RPG, SXM517FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Looking Up Fees | US-002, US-004 | Listing fee records and filtering by grade status |
| Epic 3: Understanding the Fee | US-003 | Reading the GST-adjusted fee total |
| Epic 4: Navigating the Enquiry | US-005 | Paging, reloading, and exiting |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM517CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Fee Enquiry

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination fee enquiry,
**so that** fee structures are only visible to authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the fee enquiry screen opens with the
  status filter defaulted to 'A' (Active).
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user is authorised, then the whole fee table is visible: the internal user
  number is passed to the program but never used for filtering (documented risk BR-002).

**Business Rules Covered:** BR-001, BR-002, BR-004

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'Examination Fee Enquiry', DDS record formats
SCRN1/SCRN2/SCRN3.)

---

## Epic 2: Looking Up Fees

---

### US-002 | List Examination Fee Records for a Grade

**As a** Exam administration user,
**I want to** list the examination fee records starting from a grade code,
**so that** I can review the fees configured for that grade.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module with a blank grade code, then the listing starts at the
  beginning of the grade master.
- Given I enter a grade code and press Enter, then the code is resolved: when it exists,
  the numeric grade number is displayed beside the field and the fee listing is positioned
  at that code; when it does not exist, the resolved number is zeroed and the listing
  positions at the next existing code -- no error is raised.
- Given each listed fee row, then it shows: grade code, description, fee start date
  (day/month/year), fee end date (day/month/year), the GST-adjusted fee total, and the
  fee record status.
- Given the listing runs, then it reads the grade master forward to the end of file and
  loads every qualifying fee record in one pass (the 14-row page cap in the load loop is
  commented out in the source; the display still shows 14 rows per page).

**Business Rules Covered:** BR-006, BR-010, BR-012, BR-013

#### User Interface

**Screen:** Examination Fee Enquiry (SCRN1 control record plus SCRN2 subfile, 14 rows per
page). Fields: Exam Grade Code (row 3, col 21), Exam Grade Status (row 4, col 21, hint
"( A=Active, I=Inactive, Blank=All )"). Subfile columns (rows 6-7 headers): Grade,
Description, Date (start), Date (end), Fee (w.- GST), Status. Error line at row 22
(red).

---

### US-004 | Filter by Grade Status

**As a** Exam administration user,
**I want to** filter the fee listing by grade status -- Active, Inactive, or All,
**so that** I only see the fee records relevant to my question.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the status filter defaults to 'A' (Active).
- Given the filter is 'A', then only fee records that are NOT inactive and NOT expired
  (end date zero or today or later) are listed.
- Given the filter is 'I', then only fee records that ARE inactive are listed, plus
  fee records that carry a non-zero end date earlier than today (expired through date
  alone); fee records with no end date and no inactive status are never listed.
- Given the filter is blank, then every fee record from the positioning point is listed
  with no filtering.
- Given I key any other value, then "Please key in A=Active, I-Inactive or Blank only !"
  is shown, the field is highlighted, and the listing is not reloaded.

**Business Rules Covered:** BR-004, BR-005, BR-007, BR-008, BR-009

#### User Interface

The status field is a 1-character input at row 4, column 21, highlighted yellow when the
error indicator is on.

---

## Epic 3: Understanding the Fee

---

### US-003 | Read the GST-Adjusted Fee Total

**As a** Fee administration user,
**I want to** see each fee record's total the way the customer would be charged,
**so that** I can verify what the fee looks like with GST applied.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a fee record is listed, then the displayed total starts from the sum of the four
  fee components on the record (SXEEXM + SXEFAC + SXEMIS + SXEEXR).
- Given the record's GST flag is 'N' or blank, then the displayed total is the component
  sum PLUS the GST amount (component sum x the current GST rate, to 2 decimals).
- Given the record's GST flag is 'Y', then the fee already includes GST and the
  displayed total is the component sum unchanged.
- Given the record's GST flag is 'A', then the fee carries no GST (external-body
  collection such as ABRSM on behalf of SSO) and the displayed total is the component sum
  unchanged.
- Given the module started, then the GST rate was fetched once from the shared GST
  program using the company alpha value from the Options file (key 7503) and the current
  date/century from the Invoice Date Control file (record number 1); a missing Options record means
  the company value passed to the GST program is blank.
- Given the business meaning of each fee component beyond its field name: Unable to
  determine from source code (SGMEXF definition not staged).

**Business Rules Covered:** BR-003, BR-010, BR-011

#### User Interface

The fee total appears in the Fee column (row 8, col 69, yellow, 2-decimal edited). The
column header reads "(w.- GST)".

---

## Epic 4: Navigating the Enquiry

---

### US-005 | Page Through the Fee Listing and Exit

**As a** Exam administration user,
**I want to** reload the listing when I change the criteria, page forward through the
rows, and close the enquiry at any time,
**so that** I can work through the fee table at my own pace.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I change the grade code or the status filter and press Enter, then the status is
  validated and the listing is reloaded from the new positioning point.
- Given I press Roll-Up, then the module re-positions at the current grade code and loads
  again (because the load loop runs to end of file, the practical effect is a full
  reload).
- Given I press Cmd01 (Return) at any time, then the module closes. There is no
  selection, no detail view, and no value returned -- this is a pure enquiry.
- Given I look for a Sel column or an Accept key, then neither exists: the screen has no
  selection function at all.

**Business Rules Covered:** BR-013, BR-014, BR-015

#### User Interface

'Cmd 01 = Return' is shown at row 24, column 2; 'Roll Keys to Page' at row 24, column
63. The Roll-Up key is only active while subfile rows exist (indicator N55).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Fee file definition not staged | SGMEXF and SGMGRDL1 are not in staging. The meanings of the fee components and the full record layouts cannot be documented. | US-002, US-003 |
| No page cap in the load loop | The load loop reads to end of file in one pass; on a large fee table the screen is slow and loads far more rows than the display shows. | US-002, US-005 |
| Grade code is not validated | A mistyped code silently repositions the listing; users may review the wrong grade's fees without realising. | US-002 |
| User number unused | The module receives the internal user number but applies no filtering; all authorised users see the same data. | US-001 |
| GST rate context depends on OPTIONS/INVDAT | A missing OPTIONS key 7503 record means the GST program is called with a blank company value; GETGST's behaviour there is not visible from this module. | US-003 |
| Dead template code | The mainline reads the subfile rows but processes nothing; several variables are set but never used. | US-005 |

---

## Considerations for Modernisation

1. **Restore the page cap** so the listing loads one page per pass.
2. **Validate the grade code** and raise a message when it does not exist.
3. **Recover the SGMEXF/SGMGRDL1 definitions** and document the fee component meanings
   before migration.
4. **Show the GST flag on screen** so users can see whether a fee is inclusive,
   exclusive, or no-GST without reading the amount.
5. **Remove the dead code** (unused variables, the read-but-unprocessed subfile scan)
   when re-implementing.
6. **Replace shared date/GST utilities** (DAT508, DAT507, GETGST) with native handling
   or a documented service.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF*