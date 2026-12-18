# View/Print Individual Tchr Payroll
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the View/Print Individual
Tchr Payroll module (STC676CL/STC676) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | View/Print Individual Tchr Payroll |
| Primary Program | STC676 |
| Controller | STC676CL |
| Menu | Music School Administration -- Teacher Payroll (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll |
| Primary Users | School administration users, teacher payroll administrators |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC676CL.CLP, STC676.RPG, STC676FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-004 | Controlling who can open and use the module |
| Epic 2: Querying Teacher Payroll | US-002, US-003 | Locating a teacher and viewing their payroll for a period |
| Epic 3: Error Guidance | US-005 | Clear messages when the request cannot be processed |

---

## How to Access This Module

This module is accessed from the Teacher Payroll area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Payroll | (option number not confirmed from source) | STC676CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the module and what happens when access is verified
before the screen appears.

---

### US-001 | Secure Access to View/Print Individual Tchr Payroll

**As a** School Administration user,
**I want to** be sure that only authorised staff can open the View/Print Individual Tchr
Payroll module,
**so that** teacher payroll information is protected from unauthorised viewing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity against
  the list of registered School Users, then only users with a School User account and
  access level 1 or higher are allowed in. Everyone else is turned away before the screen
  is shown.
- Given an authorised user passes the access check, then the Teacher Payroll Enquiry screen
  (SCRN1) opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check. The check runs silently before any screen is
displayed. (green-screen title: 'Teacher Payroll Enquiry', DDS record format: SCRN1)

---

### US-004 | Payroll Data Is Protected by School and Franchise Authority

**As a** Teacher Payroll Administrator,
**I want to** ensure that a user can only view a teacher's payroll when the user's school
access covers the payroll records, or when the user holds franchise view authority,
**so that** payroll data of teachers outside the user's schools stays confidential.

**Priority:** P0 -- Must Have | **Confidence:** Medium (see Known Gaps)

#### Acceptance Criteria

- Given a user opens the module, when the system starts up, then the system determines
  whether the user holds "franchise view" authority from the user's school access level
  against the level required by the detail program, or from a Sales Team/Staff record of
  type 'C'.
- Given YMS class commission payroll records exist for the teacher in the period, then the
  system checks the user's school access for those records before allowing the view.
- Given no YMS records exist, then the system checks Licensee/Satellite payroll records
  with status 'P' and applies the franchise user link / franchise view authority rules.
- Given records exist but no authority is established and the user holds no franchise view
  authority, then the message "You are not authorised to view this teacher payroll." is
  shown and no detail view is opened.

**Business Rules Covered:** BR-002 (franchise view authority at startup), BR-007 (YMS
per-record authority), BR-008 (Licensee/Satellite fallback), BR-009 (no records / no
authority errors)

> **Traceability note:** two source-level anomalies are flagged in the Business Rules Wiki
> (unassigned school number in the per-record check; apparently inverted franchise-link
> test). The acceptance criteria above state the intended behaviour; verification against
> production is required.

---

## Epic 2: Querying Teacher Payroll

This epic covers how a user locates a teacher and views that teacher's payroll for a
chosen period.

---

### US-002 | Look Up a Teacher from the Teacher Search

**As a** School Administration user,
**I want to** open the shared teacher search from the enquiry screen instead of typing a
teacher number,
**so that** I can select the correct teacher without leaving the module.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (Search Teacher) on the enquiry screen, then the teacher search
  (STC501) opens with the current teacher number.
- Given I pick a teacher in the search, then the picked teacher number is kept and the
  enquiry screen is re-displayed with that number available for validation.
- Given I cancel the search, then the enquiry screen is re-displayed and the previously
  entered teacher number handling continues unchanged.

**Business Rules Covered:** BR-011 (teacher search fills the teacher number)

---

### US-003 | View One Teacher's Payroll for a Chosen Period

**As a** School Administration user,
**I want to** enter a teacher number and a From/To payroll period, then open the payroll
detail view,
**so that** I can review or print one teacher's payroll for that period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the entry screen (SCRN1) is open, then it shows: Teacher # (input), the resolved
  teacher name (output), From Payroll YYYYMM (input), To Payroll YYYYMM (input), the
  current date/time, and the action-key line (Cmd01 Return, Cmd03 Search Teacher, Cmd07
  Accept).
- Given I enter a valid teacher and period and press Cmd07 (Accept), when all validations
  and authority checks pass, then the detail view/print program STC677 is called with the
  teacher number and the two period months, and its output is presented to me.
- Given the validations pass but I press Enter instead of Cmd07, then the screen is
  re-displayed without opening the detail view (the merge of validation and dispatch is
  guarded by the Cmd07 key).
- Given STC677 returns, then the enquiry screen is re-displayed so I can query another
  teacher or period.
- Given I press Cmd01 (Return), then the module closes and I return to the menu.

**Business Rules Covered:** BR-010 (detail view by STC677 on Cmd07 only), BR-012 (module
is read-only)

> **Traceability note:** the content of the detail view itself is defined in STC677, which
> is not staged. Unable to determine from source code.

---

## Epic 3: Error Guidance

---

### US-005 | Clear Error Guidance When the Request Cannot Be Processed

**As a** School Administration user,
**I want** specific messages when my request is rejected,
**so that** I know exactly what to correct (teacher number, period, or my authority).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the teacher number is zero, then "Teacher Number must not be blank !" is shown.
- Given the teacher number does not exist, then "Teacher Not exist, please check !" is
  shown.
- Given the From month is zero, then "Payroll YYYYMM From must not be blank !" is shown; if
  the month value is not a valid calendar month, "From YYYYMM must be in YYYYMM format." is
  shown.
- Given the To month is zero, then "Payroll YYYYMM To must not be blank !" is shown; if the
  month value is not a valid calendar month, "To YYYYMM must be in YYYYMM format." is
  shown.
- Given the To month is earlier than the From month, then "Payroll YYYYMM To must not be
  earlier than YYYYMM From !" is shown.
- Given no payroll record exists for the teacher in the period, then "There is no payroll
  rec for this teacher." is shown.
- Given records exist but the user has no authority, then "You are not authorised to view
  this teacher payroll." is shown.
- Given any error is shown, then the screen is re-displayed with my previously entered
  values intact for correction.

**Business Rules Covered:** BR-003 through BR-006, BR-009 (error messages)

---

## Known Gaps and Business Risks

| Gap | Impact on these stories |
|---|---|
| STC677 (detail view/print) not staged | US-003 cannot be fully verified beyond the hand-off point; the actual payroll layout and print output are unknown. |
| School number never assigned in STC676 | US-004 acceptance criteria state intended behaviour; the per-record school check as written always receives a zero school number. |
| Apparently inverted franchise-link test in the Licensee branch | US-004 authority behaviour for Licensee/Satellite teachers needs production verification. |
| Payroll file definitions (STCLPRL3, SFLPRDL7, SFRUAL, MKTSLP) not staged | Data-level verification of the authority checks is not possible from staging. |

---

## Considerations for Modernisation

1. **Consolidate the two payroll-source scans** (YMS and Licensee/Satellite) behind one
   authority model with consistent semantics.
2. **Surface the authority decision to the user** (e.g. show which school check failed)
   instead of a single generic "not authorised" message.
3. **Replace the Cmd-key-only dispatch** with a conventional "Search" action that both
   validates and presents results, reducing the Enter-vs-Cmd07 distinction.
4. **Move authority thresholds into configuration** (minimum level, special level for the
   detail program) instead of hard-coded values.
5. **Standardise error message wording** across the payroll enquiry family.

---

*End of STC676 User Stories (Business View v2.0)*
*Traced to local staged source: STC676CL.CLP, STC676.RPG, STC676FM.DSPF*
*Document standard: Business View v2 | December 2026*