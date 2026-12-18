# Class Relief Special Approval
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document presents the user stories for the Class Relief Special Approval module
(STC812). It is written in business language for business owners, product owners, and
test teams. No RPG field names, indicator numbers, or opcodes appear in this document.

This module has no CL controller -- it is called directly from the menu. No authentication
program is invoked programmatically.

---

## Metadata

| Property | Value |
|---|---|
| Module | Class Relief Special Approval |
| Primary Program | STC812 |
| Controller | None (called directly from menu) |
| Menu | Music School Administration |
| Business Area | Teacher Payroll -- Class Relief Special Approval |
| Primary Users | HR Department and EDU (Education) administrators |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Browse and Filter | US-001, US-002 | View class relief records requiring special approval |
| Epic 2: Detail View | US-003 | View full details of a specific relief record |
| Epic 3: Approval | US-004 | Approve selected records for payout |
| Epic 4: Navigation | US-005 | Return to menu |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC812 |

---

## Epic 1: Browse and Filter

---

### US-001 | Browse Class Relief Records Requiring Special Approval

**As an** HR/EDU administrator,
**I want to** see a list of class relief records that require special approval,
**so that** I can identify which reliefs need my authorisation before payout is released.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I open the module, when the system loads, then a subfile list is displayed showing all class relief records requiring special approval for my authorised schools.
- Given a record is in the list, then each row shows: School, Course Unit, Absence Type, Leave Application Date, Day, Name of Teacher on Leave (with fixed-pay flag and rate), Relief Date, Day, Name of Relief Teacher (with fixed-pay flag and rate).
- Given no records require approval, then the subfile is empty.
- Given system option 8310 is not configured, then the module exits immediately without displaying any records.
- Given a record's leave application date is older than the configured maximum days, then it is excluded from the list.
- Given a record's relief date falls after the current payroll period end, then it is excluded.
- Given a relief record is marked as not payable, then it is excluded.
- Given a record belongs to a school I am not authorised for, then it is excluded.
- Given the earliest eligible leave application date is shown on screen, then it matches today minus the OPTION 8310 days.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-005, BR-006, BR-007

#### User Interface
SCRN1 (green-screen title: 'Class Relief Special Approval', DDS record format: SCRN1 = subfile control)
SCRN2 (DDS record format: SCRN2 = subfile rows)
SCRN3 (DDS record format: SCRN3 = footer)
- Mode: Subfile Browse
- School filter field: row 4, 3-digit input (blank = all authorised schools)
- Earliest Leave Application Date for Approval: row 5 (read-only, calculated)
- Column headings: Sel, School#, Course Unit, Type, Leave Date, Day, Teacher Name/Fixed Pay/Rate, Relief Date, Day, Relief Teacher Name/Fixed Pay/Rate
- 12 rows visible per page; scroll keys available
- Action keys (SCRN3): Cmd 01 = Return, Cmd 02 = Search School, I = View Details, "X" + Cmd 07 = Accept

---

### US-002 | Filter Records by School

**As an** HR/EDU administrator,
**I want to** filter the approval list by a specific school number,
**so that** I can focus on records for schools I am responsible for.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I am viewing the list, when I enter a School Number and press Cmd 02 (Search School), then a school lookup screen is invoked (TBL009).
- Given I select a school from the lookup, then the list reloads filtered to that school only.
- Given I leave the school field blank, then all authorised schools' records are shown.

**Business Rules Covered:** BR-005

**Key Dependency:** TBL009 (school lookup) is not staged.

#### User Interface
SCRN1 -- School field (3-digit, row 4, cyan). Cmd 02 = Search School (row 23, white).

---

## Epic 2: Detail View

---

### US-003 | View Relief Record Details

**As an** HR/EDU administrator,
**I want to** view the full details of a specific class relief record before deciding to approve it,
**so that** I can make an informed approval decision.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter 'I' next to a record and press Enter, then program STC732 is called with the record identifiers.
- Given STC732 returns, then I am back at the subfile list.

**Business Rules Covered:** BR-006 (approval decision support)

**Key Dependency:** STC732 (record detail view) is not staged. Its screen layout and content are unknown.

#### User Interface
SCRN2 subfile row -- SEL column (1-character, column 2). Enter 'I' to invoke detail view.
SCRN3 footer: 'I = View Details' (row 22).

---

## Epic 3: Approval

---

### US-004 | Approve Selected Class Relief Records

**As an** HR/EDU administrator,
**I want to** select class relief records with 'X' and press Cmd 07 to approve them,
**so that** the approved records can proceed to payroll payout.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I mark one or more records with 'X' and press Cmd 07, then the system processes each selected record.
- Given a selected record has not already been approved, then the system stamps it with the current approval date, time, and my user number.
- Given I press Cmd 07 without selecting any records with 'X', then an error "Please select at least one record for payment process." is shown.
- Given a selected record requires EDU approval (error 02 condition), then an error "This rec require approval from EDU." is shown (specific trigger condition unable to determine from source code).
- Given approval is processed, then the list reloads to reflect the updated approvals.

**Business Rules Covered:** BR-007, BR-008

#### User Interface
SCRN2 subfile row -- enter 'X' in SEL column (1-character).
SCRN3 footer: '"X" + Cmd 07 = Accept Rec' (row 23, pink).

---

## Epic 4: Navigation

---

### US-005 | Return to Menu

**As an** HR/EDU administrator,
**I want to** exit the module at any time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I press F1 (Cmd 01 = Return), then the module exits.

#### User Interface
SCRN3 footer -- Cmd 01 = Return (row 22, white).

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication check | STC812 has no SGM580 call. Security relies entirely on the menu system. If users can invoke STC812 directly, all relief records visible to their QSYS profile may be accessible. | All |
| SGM527 not staged | Per-record school authority check not staged. Validation logic unknown. | US-001, US-002 |
| TBL009 not staged | School lookup program not staged. | US-002 |
| STC732 not staged | Detail view program not staged. Screen content unknown. | US-003 |
| SST508 not staged | Teacher name building utility not staged. | US-001 |
| ERR,2 trigger unknown | "This rec require approval from EDU." is defined but its trigger condition cannot be determined from staged source. Business should clarify the two-level (HRD+EDU) approval flow. | US-004 |
| ERR,1 trigger not found | "Please select by 'X' the records." defined but no code path found in staged source. | US-004 |
| Concurrent access risk | STCREX is opened as an update file. Concurrent approvals from multiple users may cause record lock conflicts. | US-004 |
| Payroll period end fallback | If SGMTRD is missing, the period end date defaults to YYYYMM31. This may exclude valid late-month records. | US-001 |

---

## Considerations for Modernisation

1. No authentication program is a security gap. Role-based access control should be enforced at the application layer.
2. The rate and fixed-pay approval eligibility rules (CHKTCT, CHKMTC) are complex RPG subroutines. These should be externalised as a named service.
3. The EDU approval workflow (two-level: HRD + EDU) is referenced in source comments but the full workflow is not visible. Business should document and implement a formal two-level approval process.
4. OPTION 8310 days-backward is a general-purpose system option. A named configuration value with descriptive documentation would improve maintainability.
5. The subfile 12-row pagination should be replaced by a web-based sortable, filterable approval list with inline action buttons.
6. The payroll period end date logic (SGMTRD + day-31 fallback) should use a robust date-last-of-month function.

---

*End of User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC812_Class_Relief_Special_Approval\*
