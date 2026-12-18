# Teacher Medical Reimbursement Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Medical
Reimbursement Enquiry module (STC818) from the perspective of the people who use it.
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
| Module | Teacher Medical Reimbursement Enq |
| Primary Program | STC818 (no CLP staged) |
| Menu | Music School Administration -- Teacher |
| Business Area | Music School Administration |
| Primary Users | Teacher/HR administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 2 epics. Each epic covers a distinct
business theme within the Teacher Medical Reimbursement Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Finding Entitlement Records | US-001, US-002, US-003 | Browsing, searching, and filtering the list |
| Epic 2: Inspecting and Protecting Records | US-004, US-005 | Detail view and school-based access restriction |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
**No CLP wrapper is staged for this module** -- STC818 is called directly by the menu (or a
job); authorisation is enforced by the calling menu and IBM i object authority, plus the
per-record school-base authority check. The module is read-only; it cannot change any
record.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option not confirmed from source) | STC818 |

---

## Epic 1: Finding Entitlement Records

This epic covers browsing the entitlement records, searching a specific teacher, and
filtering by entitlement status.

---

### US-001 | Browse Entitlement Records

**As a** Teacher/HR administration user,
**I want to** see a list of teacher medical reimbursement entitlement records from a chosen
process month onward,
**so that** I can review what was generated for each teacher and period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: the list is positioned at the latest process month on file, the
  status filter defaults to "Y", and the rows show the process month, teacher number,
  teacher name, entitlement status, entitlement start/end dates, average teaching hours,
  and the capping amount.
- Given I change the "From Process Yr/Mth" to a valid earlier month and resubmit: the list
  re-displays from that month onward.
- Given I enter an invalid month (not a real YYYYMM value): the system shows "Process
  Yr/Mth must be in YYYYMM format." and I stay on the list.
- Given the list is longer than one page: I can page forward with the roll key (13 rows
  per page).
- Given I press Return: the module closes. No data is changed.

**Business Rules Covered:** BR-002 (defaults), BR-003 (month validation), BR-006 (list
content and paging)

#### User Interface

**Screen:** Teacher Medical Reimbursement Enquiry (green-screen title at row 2, DDS record
format: SCRN1 with subfile SCRN2). The search area has "Start From Teacher#....:", "From
Process Yr/Mth....:" and "Sel Entitlement Status.: (Blank for all)". The footer prompts
are "Cmd 01 = Return", "Cmd 02 = Search Teacher", "Sel: I - View Details" and "Roll Keys
to Page". (green-screen program id 'STC818-1'.)

---

### US-002 | Search a Specific Teacher

**As a** Teacher/HR administration user,
**I want to** see the entitlement records of one teacher,
**so that** I can check that teacher's entitlement history without scanning the whole
list.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press "Cmd 02 = Search Teacher": the shared teacher search screen opens; I can
  find a teacher by name or number.
- Given I pick a teacher: the list re-displays showing only that teacher's entitlement
  records from the current process month, and the status filter is reset to all statuses
  (blank).
- Given I cancel the teacher search: nothing changes in the list.

**Business Rules Covered:** BR-004 (teacher search), BR-006 (positioning by teacher and
month)

#### User Interface

**Screen:** the teacher search is the shared STC501 screen (staged as a sub-program). On
return, SCRN1 re-displays positioned at the chosen teacher.

---

### US-003 | Filter by Entitlement Status

**As a** Teacher/HR administration user,
**I want to** show only records with a particular entitlement status (or all of them),
**so that** I can isolate the group of teachers I am dealing with.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a status character in "Sel Entitlement Status" and resubmit: only records
  with that status are listed.
- Given I leave the field blank: all statuses are listed.
- Given the field holds the "?" hint value: the system looks up the configured default
  status and applies it; if no default is configured, the field value is used as entered.

**Business Rules Covered:** BR-005 (status filter and default lookup)

#### User Interface

**Screen:** same SCRN1. The status field is one character at row 5 with the hint "(Blank
for all)" and a blue "?" marker beside it.

---

## Epic 2: Inspecting and Protecting Records

This epic covers opening the detail of a single entitlement record and the access
restriction that applies to rows.

---

### US-004 | View the Detail of a Record

**As a** Teacher/HR administration user,
**I want to** open the full detail of any entitlement record,
**so that** I can see the complete entitlement outcome for a teacher and period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a list row with "I" and resubmit: the detail screen opens showing the
  teacher number and name, the teacher's joined and quit dates, the entitlement status
  (code and text description), the entitlement from/to dates, the average teaching hours
  and the month range they cover, the teacher's school base (number and name) and course
  base (number and description), the capping amount, the previous capping amount, and the
  record's created date and time.
- Given a school base or course base number has no matching record: the corresponding name
  is shown blank, but the number is still shown.
- Given I press Return on the detail screen: I go back to the list with my "I" marker
  cleared.
- Given I enter any other character in the Select column: it is cleared without effect.

**Business Rules Covered:** BR-009 (name/description resolution), BR-010 (read-only),
BR-011 (only "I" has effect)

#### User Interface

**Screen:** detail screen (green-screen id 'STC818-2', DDS record format SCRN4). Labels:
"Teacher Number.....:", "Teacher Joined Date:", "Teacher Quit Date..:",
"Entitlement Status.:", "Entitlement From...: To", "Avg Teaching Hours.:" (with the from/to
months above it), "Teacher School Base:", "Teacher Course Base:", "Capping Amount.....:",
"Prev Capping Amount:", "Created Date/Time..:". Cmd 01 = Return.

---

### US-005 | Only See Schools I Am Authorised For

**As a** system administrator / school-based user,
**I want** entitlement rows for school bases I am not authorised to access to be excluded
from the list,
**so that** a user does not see entitlement data for schools outside their authority.

**Priority:** P0 -- Must Have (security control) | **Confidence:** High

#### Acceptance Criteria

- Given a listed record belongs to a school base the logged-in user has no authority for:
  that row is not shown in the list (no error is raised; the omission is silent).
- Given the user has authority for the school base: the row is shown normally.

**Business Rules Covered:** BR-007 (record-level school-base authority check)

#### User Interface

**Screen:** no visible difference on SCRN1 -- the row is simply absent. Business note:
users cannot tell how many rows were hidden (see Known Gaps).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP wrapper staged | The controller/menu entry for this module was not staged; the exact menu option and any pre-call logic are Unknown. | All stories |
| Silent row hiding | Rows outside the user's school-base authority are skipped without any indication; users may underestimate the number of records. | US-005 |
| No upper bound on process month | A future month is accepted; the list simply becomes shorter or empty. | US-001 |
| Table definitions not staged | The entitlement record files (STCMRE/STCMREL4) were not staged; field evidence is from program and screen usage. | US-001, US-004 |
| Inert "X" prompt | An "X - Select Rec" prompt is defined on the screen but is never enabled; "X" has no effect. | US-004 |
| Blank teacher name | A record whose teacher number is missing from the Teacher Master shows a blank name with no warning. | US-001 |

---

## Considerations for Modernisation

1. **Stage the controller** and document the menu entry and any pre-call logic.

2. **Surface hidden rows** with a count or a note when the authority check omits records.

3. **Add a not-in-future check** on the "from" process month.

4. **Stage the entitlement table definitions** (STCMRE/STCMREL4) for data migration.

5. **Remove or implement the inert "X" prompt.**

6. **Use native date types** for the numeric date fields.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC818_Teacher_Medical_Reimbursement_Enquiry\STC818FM.dspf*
