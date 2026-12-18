# Teacher Adjustment Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document presents the user stories for the Teacher Adjustment Listing module (STC546).
It is written in business language for business owners, product owners, and test teams.
No RPG field names, indicator numbers, or opcodes appear in this document.

---

## Metadata

| Property | Value |
|---|---|
| Module | Teacher Adjustment Listing |
| Primary Program | STC546 |
| Controller | STC546CL |
| Menu | Music School Administration |
| Business Area | Teacher Payroll -- Adjustment Reporting |
| Primary Users | School payroll administrators |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authenticate school user |
| Epic 2: Batch Selection | US-002, US-003 | Enter or search for adjustment batch |
| Epic 3: Print | US-004 | Print adjustment listing for the selected batch |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC546CL |

---

## Epic 1: Access and Security

---

### US-001 | Verify School User Authority

**As a** school administration system user,
**I want to** be authenticated as an authorised school user before the module loads,
**so that** only authorised staff can print teacher adjustment listings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits silently.
- Given my profile meets minimum level 1, the system displays SCRN1.

**Business Rules Covered:** BR-001

#### User Interface
No screen is presented for this check.

---

## Epic 2: Batch Selection

---

### US-002 | Enter Adjustment Batch Number

**As a** school payroll administrator,
**I want to** enter an adjustment batch number to review its details before printing,
**so that** I can confirm I am printing the correct batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I enter a Batch Number and press Enter, then the system looks up the batch header.
- Given the batch exists, then the screen displays: School Number and Short Name, Payroll Year/Month, Status Code and Description, Total Batch Amount, Adjustment Type (with label), Created By (user ID and name), Creation Date and Time, Approved By (user ID and name), Approval Date and Time.
- Given the batch does not exist, then an error "Adjustment Batch Not exist, please check !" is shown and the screen is cleared.
- Given the batch is found, then the Adjustment Type is displayed with a human-readable label.

**Business Rules Covered:** BR-002, BR-003

#### User Interface
SCRN1 (green-screen title: 'Teacher Adjustment Printing', DDS record format: SCRN1)
- Mode: Print Prompt
- Key input field: Adjustment Batch# (8-digit, editable, row 5)
- Display fields (all read-only after batch lookup): Store/School (3-digit + 8-char short name), Adjustment YYYYMM, Status + Description, Total Amount, Adjustment Type + label, Created By (ID + name), Created Date/Time, Approved By (ID + name), Approved Date/Time
- Error message area: row 20
- Action keys: Cmd 01 = Return, Cmd 02 = Search Batch, Cmd 07 = Accept Print

---

### US-003 | Search for Adjustment Batch

**As a** school payroll administrator,
**I want to** search for adjustment batches using a lookup screen,
**so that** I can find the correct batch without knowing the exact batch number.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I press Cmd 02 (Search Batch), then a batch selection screen (STC544) is opened with the current year/month and my user number.
- Given I select a batch from STC544, then the batch number is populated on SCRN1 and the batch header details are displayed.
- Given I cancel from STC544, then SCRN1 is redisplayed unchanged.

**Business Rules Covered:** BR-002

**Key Dependency:** STC544 (batch search program) is not staged. Its selection criteria and screen layout are unknown.

#### User Interface
SCRN1 -- Cmd 02 = Search Batch (row 22, white). Invokes STC544.

---

## Epic 3: Print

---

### US-004 | Print Adjustment Listing

**As a** school payroll administrator,
**I want to** print the Teacher Adjustment Listing for the selected batch by pressing Cmd 07,
**so that** I have a printed record of the adjustment details.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given a valid batch is displayed on SCRN1, when I press Cmd 07 (Accept Print), then the system calls the report program appropriate for the batch type.
- Given batch type is 1 (Class Relief Payout), then STC755 is called with printer override applied.
- Given batch type is 2 (Normal Adjustment), then STC547 is called with printer override applied.
- Given batch type is 3 (Exam Fee), then SXM664CL is submitted as a background batch job on the configured job queue.
- Given batch type is 4 (Fixed Pay Teacher Incentive), then STC547 and STC876CL are both called.
- Given batch type is 5 (Token Payment), then STC547 and STC890CL are both called.
- Given batch type is 6 (Student Medical Leave Relief), then SST220 and STC547 are both called.
- Given batch type is 7 (Teacher Exam Grade Incentive), then SXM715 and STC547 are both called.
- Given I press Cmd 01 (Return) at any time, then the module exits without printing.

**Business Rules Covered:** BR-004, BR-005, BR-006

**Key Dependency:** STC547, STC755, SXM664CL, STC876CL, STC890CL, SST220, SXM715 are all not staged.

#### User Interface
SCRN1 -- Cmd 07 = Accept Print (row 22, red). Report generation is performed by the controller after SCRN1 returns.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC544 not staged | Batch search lookup program not staged. | US-003 |
| All report programs not staged | STC547, STC755, SXM664CL, STC876CL, STC890CL, SST220, SXM715 not staged. Output formats unknown. | US-004 |
| No per-batch school authority | Any level-1 school user can print any batch. Business should consider whether cross-school printing should be restricted. | US-004 |
| Type 3 no submission feedback | MSGJOBQ is commented out in source. The user receives no confirmation that the batch job was submitted. | US-004 |

---

## Considerations for Modernisation

1. The 7-type routing logic in the CLP should be replaced by a configuration table, eliminating the need for a code change with each new adjustment type.
2. All report programs could be migrated to a single report service with a type parameter.
3. Only type 3 uses background submission; all others are interactive. Standardising on background generation would improve user experience.
4. The confirmation screen (STC546) adds an extra step. A modern UI could integrate batch selection and report generation in a single action.
5. MSGJOBQ (commented out for type 3) should be re-enabled or replaced with a proper job status notification.

---

*End of User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC546_Teacher_Adjustment_Listing\*
