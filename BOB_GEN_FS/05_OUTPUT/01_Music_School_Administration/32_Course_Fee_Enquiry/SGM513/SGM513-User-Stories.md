# User Stories: Course Fee Enquiry

**Module:** SGM513 - Course Fee Enquiry
**Menu Description:** Course Fee Enquiry
**Business Domain:** Music School Administration - Course Fees
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## Epic Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authenticate and open the screen |
| Epic 2: Finding and Browsing Records | US-002, US-003, US-004, US-008 | Search, filter expired fees, page through results |
| Epic 3: Understanding Fee Calculations | US-004, US-005 | Fee totals with GST and special billing |
| Epic 4: Drill-Down and Search Tools | US-006, US-007 | View fee detail and search for a unit |
| Epic 5: Exit | US-009 | Leaving the screen |

---

## How to Access This Module

This screen is available as option 32 on the School Course Administration menu. A valid school user login is required to open it.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 32 | SGM513CL |

---

## Epic 1: Access and Security

---

### US-001: Authenticate and Open the Course Fee Enquiry

**As a** school administrator,
**I want to** log in with my school user account and open the Course Fee Enquiry screen,
**So that** I can view the current fee schedule for course units at my school.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** I select option 32 from the School Course Administration menu,
  **When** the system verifies my school user credentials,
  **Then** the Course Fee Enquiry screen (green-screen title: 'Search For Course Unit Fee') opens and shows the current fee list.

- **Given** my school user credentials are invalid or my access level is below the minimum required,
  **When** I attempt to open option 32,
  **Then** the programme exits immediately without showing any screen.

#### Business Rules Covered
BR-001

#### Notes for Business Owners
Only users registered as school users with at least the minimum access level can open this screen. If a user reports being unable to open it, verify their school user registration and access level in the system.

#### User Interface
Screen: Course Fee Enquiry (green-screen title: 'Search For Course Unit Fee'), mode: Enquiry
Fields visible after login: Date, company name, Course Unit Code search field, unit description, results list

---

## Epic 2: Finding and Browsing Records

---

### US-002: Search by Course Unit Code

**As a** school administrator,
**I want to** type a Course Unit Code in the search field to jump to that unit's fees,
**So that** I can quickly find the fees for a specific course unit without scrolling through the full list.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** I type a Course Unit Code in the "Start at Course Unit" field and press Enter,
  **Then** the results list repositions to begin at the first fee record for that unit code or the nearest code after it, and the matching Unit Description and Unit Number are shown in the header.

- **Given** the entered code does not exactly match any unit,
  **Then** the list positions at the next unit code in alphabetical order.

#### Business Rules Covered
BR-002, BR-003

#### User Interface
Screen: Course Fee Enquiry (green-screen title: 'Search For Course Unit Fee'), mode: Enquiry
Search field: Course Unit Code (8-character, underlined)
Unit description area: read-only, pink, 35 characters

---

### US-003: See Only Current Fees - No Expired Records

**As a** school administrator,
**I want to** see only fee records that are currently in effect,
**So that** I am not confused by old or superseded fee schedules.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** some fee records in the system have an end date earlier than today,
  **When** the fee list is displayed,
  **Then** those expired fee records are not shown. Only current and open-ended records appear.

- **Given** a fee record has no end date set,
  **When** the fee list is displayed,
  **Then** that record is always shown as it is considered permanently current.

#### Business Rules Covered
BR-004

#### Notes for Business Owners
Historical fee schedules are hidden by this screen. If you need to review past fees, a separate historical fee report is required. Contact the system administrator if this is needed.

---

### US-008: Page Through Fee Results

**As a** school administrator,
**I want to** scroll through the fee list when there are more than 15 rows per page,
**So that** I can view all current fees for all units and schools.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** there are more current fee records than fit on one page (15 rows),
  **When** I press the Roll Up key,
  **Then** the next page of records is loaded.

- **Given** I am on the last page,
  **When** I press Roll Up,
  **Then** no additional records are shown.

#### Business Rules Covered
BR-010

#### User Interface
Screen: Course Fee Enquiry (green-screen title: 'Search For Course Unit Fee'), mode: Enquiry
Command bar: Cmd 01 = Return, X = View Detail, Cmd 03 = Search Course Unit, Roll Keys to Page

---

## Epic 3: Understanding Fee Calculations

---

### US-004: Understand the Total Period Fee Including GST

**As a** school administrator,
**I want to** see the total fee a student would pay for a full fee term, including GST,
**So that** I can answer student or parent fee queries accurately.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** a fee record is displayed in the list,
  **When** I look at the Total Period Fee column,
  **Then** I see the monthly fee inclusive of GST multiplied by the number of fee-term months for that course.

- **Given** the GST rate changes in the system,
  **When** I open the fee enquiry,
  **Then** the displayed totals reflect the current GST rate.

#### Business Rules Covered
BR-005, BR-006

#### Notes for Business Owners
The Total Period Fee is the total amount for the billing period (not per lesson). It is calculated at runtime each time the screen is opened, based on the current GST rate. The monthly fee shown separately is the pre-GST base monthly fee.

#### User Interface
Screen: Course Fee Enquiry (green-screen title: 'Search For Course Unit Fee'), mode: Enquiry
Results list columns: Unit Code (red), Unit Description, School Number (pink), School Short Name (blue), Monthly Fee (white), Peak/Off-Peak Indicator, Fee Term Months (red), Monthly Fee with GST, Total Period Fee, Fee Start Date (turquoise)

---

### US-005: Understand Special Billing Fee Term Override

**As a** school administrator,
**I want to** know when a course unit is on a special billing arrangement that changes the fee term months,
**So that** I understand why the displayed Total Period Fee may differ from what I would expect based on the standard course fee term.

**Priority:** P1 | **Confidence:** Medium

#### Acceptance Criteria

- **Given** a course unit has a special billing arrangement registered in the system,
  **When** I look at that unit's fees in the list,
  **Then** the Fee Term Months value used in the Total Period Fee calculation reflects the special billing override, not the standard course fee term.

- **Given** a course unit has no special billing arrangement,
  **When** I look at that unit's fees,
  **Then** the Fee Term Months value comes from the standard fee term for the course.

#### Business Rules Covered
BR-007

#### Notes for Business Owners
Special billing overrides were introduced in June 2025. If a user notices that the total period fee for a unit looks different from other similar units, it is worth checking whether a special billing arrangement exists for that unit.

---

## Epic 4: Drill-Down and Search Tools

---

### US-006: Drill Into Fee Detail for a Specific Record

**As a** school administrator,
**I want to** select a fee record from the list to view its full details,
**So that** I can see all the fee components, effective dates, and other attributes that are not shown in the summary list.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** I can see a fee record in the results list,
  **When** I type X in the selection field for that row and press Enter,
  **Then** the fee detail screen opens showing the full detail for that record.

- **Given** I type any character other than X in the selection field,
  **When** I press Enter,
  **Then** an error message "Please select by 'X' only !" is shown and the entry is cleared.

- **Given** I return from the fee detail screen,
  **When** I am back on the Course Fee Enquiry screen,
  **Then** the fee list is refreshed.

#### Business Rules Covered
BR-008

#### User Interface
Screen: Course Fee Enquiry (green-screen title: 'Search For Course Unit Fee'), mode: Enquiry
Selection field: 1-character input; highlighted in reverse image if error

---

### US-007: Search for a Course Unit Using the Lookup Screen

**As a** school administrator,
**I want to** press a search key to browse all course units and pick one,
**So that** I can find the right unit to view fees for even if I do not know its exact code.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** I press Cmd 03 (Search Course Unit),
  **When** the Course Unit search screen appears,
  **Then** I can browse course units and select one.

- **Given** I select a unit from the search screen and return,
  **When** I am back on the Course Fee Enquiry screen,
  **Then** the selected unit's code is pre-filled in the search field, the unit description is shown, and the fee list is reloaded starting from that unit.

- **Given** I press Cmd 01 to cancel on the search screen without selecting,
  **When** I return to the Course Fee Enquiry screen,
  **Then** the previous state is preserved unchanged.

#### Business Rules Covered
BR-009

---

## Epic 5: Exit

---

### US-009: Exit the Course Fee Enquiry

**As a** school administrator,
**I want to** close the Course Fee Enquiry screen,
**So that** I can return to the menu.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** the Course Fee Enquiry is open,
  **When** I press Cmd 01 (Return),
  **Then** the screen closes and I return to the calling menu. No data is changed.

#### Business Rules Covered
BR-011

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Expired fees not visible | Historical fee schedules are completely hidden. Business users cannot review past fees from this screen. | US-003 |
| Special billing confusion | The June 2025 special billing override can produce unexpected Total Period Fee values. Users who are unaware of special billing may misinterpret the displayed totals. | US-005 |
| GST rate accuracy | Total Period Fee is only as accurate as the GST rate maintained in the system options. An incorrectly configured rate will produce wrong totals. | US-004 |
| SGM656 dependency | Drilling into fee detail depends on SGM656 being available and functional. If that programme is unavailable, the X selection will fail. | US-006 |

---

## Considerations for Modernisation

1. Add a toggle to show/hide expired fee records, giving users access to fee history without a separate report.
2. Expose a REST API for current fee retrieval so student portals and third-party tools can access fee data directly.
3. Display GST-exclusive and GST-inclusive amounts in separate columns to improve transparency.
4. Build a unified fee calculation engine that handles standard and special billing consistently, replacing the runtime conditional logic.
5. Consider showing the number of fee components that make up the base fee (e.g. "4 components") with a hover/drill detail, so users know the fee is a composite sum.

---

*User stories derived from source analysis of SGM513, SGM513CL, SGM513FM (OPM RPG, IBM i). This programme is an enquiry; no data is created or modified.*
