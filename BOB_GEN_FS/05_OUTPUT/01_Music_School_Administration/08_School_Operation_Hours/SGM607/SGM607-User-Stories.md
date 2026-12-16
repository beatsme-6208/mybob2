# School Operation Hours Maintenance
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM607 -- School Operation Hours Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Document Overview
2. Epic Map
3. User Story Inventory
4. User Stories -- Epic 1: Access
5. User Stories -- Epic 2: Screen Navigation
6. User Stories -- Epic 3: Add and Edit Records
7. User Stories -- Epic 4: Delete Records

---

## 1. Document Overview

**Total Stories:** 7
**Total Epics:** 4
**Program:** SGM607 / SGM607CL
**Screens:** School Operation Hours (DDS record format: SCRN1 and SCRN2)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access | US-001 |
| E-02 | Screen Navigation | US-002, US-003 |
| E-03 | Add and Edit Records | US-004, US-005 |
| E-04 | Delete Records | US-006 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Access the School Operation Hours screen | E-01 | High |
| US-002 | Navigate using roll keys and return | E-02 | High |
| US-003 | Enter school number and start date | E-02 | High |
| US-004 | Add a new operation hour record | E-03 | High |
| US-005 | Edit an existing operation hour record | E-03 | High |
| US-006 | Delete an operation hour record | E-04 | Medium |
| US-007 | Print operation hour records | E-02 | Low |

---

## 4. User Stories -- Epic 1: Access

### US-001: Access the School Operation Hours screen

**As a** school administrator,
**I want** to open the School Operation Hours Maintenance screen from the menu,
**So that** I can view and manage the opening and closing hour schedules assigned to each school.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I have IBM i access to the menu option | I select School Operation Hours Maintenance | The screen opens with the navigation fields ready for input |

**User Interface:** The School Operation Hours Maintenance screen (green-screen title: 'School Operation Maintenance', DDS record format: SCRN1) is displayed.

**Business Rules:** BR-001

---

## 5. User Stories -- Epic 2: Screen Navigation

### US-002: Navigate using roll keys and return

**As a** school administrator,
**I want** to use Roll Up and Roll Down keys to browse through all school operation hour records, and press Cmd01 to exit,
**So that** I can review records without opening each one individually.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | Records exist in the system | I press Roll Up | The next school operation hour record is displayed |
| AC-002 | I am on the last record | I press Roll Up | The first record is displayed (wraps around) |
| AC-003 | Records exist | I press Roll Down | The previous record is displayed |
| AC-004 | I am on the first record | I press Roll Down | The last record is displayed (wraps around) |
| AC-005 | I am on the navigation screen | I press Cmd01 | The screen closes and I return to the menu |

**Business Rules:** BR-002, BR-004

---

### US-003: Enter school number and start date

**As a** school administrator,
**I want** to enter a school number and start date to open a specific operation hour record,
**So that** I can view or modify it.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I know the school number | I type it and press Cmd07 (after entering the start date) | The system validates the school number and proceeds |
| AC-002 | I do not know the school number | I press Cmd02 | A school search popup opens; I select a school and its number is populated |
| AC-003 | I leave the school number as zero | I press Cmd07 | Error -- "School code must be entered." |
| AC-004 | I enter a school number that does not exist | I press Cmd07 | Error -- "School code is not valid." |
| AC-005 | I leave the start date as zero | I press Cmd07 | Error -- "Start date must be entered." |
| AC-006 | I enter an invalid date such as 30/02/2024 | I press Cmd07 | Error -- "Start date is invalid." |

**Business Rules:** BR-003, BR-006, BR-007, BR-008, BR-009, BR-010

---

### US-007: Print operation hour records

**As a** school administrator,
**I want** to press Cmd05 to print the school operation hour records,
**So that** I have a printed copy for reference.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd05 | A print job is submitted in the background and I return to the navigation screen |

**Business Rules:** BR-005

---

## 6. User Stories -- Epic 3: Add and Edit Records

### US-004: Add a new operation hour record

**As a** school administrator,
**I want** to enter a school number and start date that do not yet have a record, then specify the opening and closing hour codes,
**So that** the school has an effective operation hour schedule recorded from that date.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | The school and start date do not exist in the system | I enter valid values and press Cmd07 on the navigation screen | The detail entry screen (DDS record format: SCRN2) opens with the opening/closing code fields ready for entry |
| AC-002 | The detail screen is open | I enter valid opening and closing hour codes and press Cmd07 | The record is saved; I return to the navigation screen |
| AC-003 | I leave the opening hour code blank | I press Cmd07 | Error -- "Opening hour code is not valid." |
| AC-004 | I enter an opening hour code that does not exist | I press Cmd07 | Error -- "Opening hour code is not valid." |
| AC-005 | I enter a valid end date earlier than the start date | I press Cmd07 | Error -- "End date must be >= start date." |
| AC-006 | I leave the end date blank | I press Cmd07 | The record is saved with no end date |
| AC-007 | I want to cancel | I press Cmd01 on the detail screen | The placeholder record is deleted; I return to the navigation screen |

**User Interface:** Opening and closing hour search popups are available on the detail screen (DDS record format: SCRN2).

**Business Rules:** BR-011, BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-018, BR-019, BR-020, BR-023

---

### US-005: Edit an existing operation hour record

**As a** school administrator,
**I want** to open an existing school operation hour record and change the opening/closing codes or end date,
**So that** I can keep the schedule information up to date.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | A record exists for the entered school and start date | I enter the school number and start date and press Cmd07 | The detail entry screen opens showing the current values |
| AC-002 | I update the opening or closing code | I press Cmd07 | The record is saved with the same validations as adding |
| AC-003 | The record is locked by another user | I try to open it | A warning is shown; I may cancel or retry |

**Business Rules:** BR-022, BR-023

---

## 7. User Stories -- Epic 4: Delete Records

### US-006: Delete an operation hour record

**As a** school administrator,
**I want** to press Cmd24 on an existing record to delete it permanently,
**So that** obsolete operation hour assignments are removed.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | An existing record is open on the detail screen (DDS record format: SCRN2) | I press Cmd24 | The record is permanently deleted and I return to the navigation screen |
| AC-002 | I am adding a new record | I look for Cmd24 | Cmd24 is not visible (hidden on new records) |

**Business Rules:** BR-021

---

*End of School Operation Hours Maintenance User Stories*
*Generated: December 2026*
