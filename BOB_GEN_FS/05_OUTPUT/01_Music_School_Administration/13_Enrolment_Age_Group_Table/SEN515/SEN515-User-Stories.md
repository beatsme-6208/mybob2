# Enrolment Age Group Table Maintenance
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SEN515 -- Enrolment Age Group Table Maintenance
**Document Standard:** Business View v2

---

## 1. Document Overview

**Total Stories:** 7
**Total Epics:** 4
**Program:** SEN515 / SEN515CL
**Screens:** Enrolment Age Group Navigation (DDS record format: SCRN1), Enrolment Age Group Detail (DDS record format: SCRN2)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access | US-001 |
| E-02 | Navigation | US-002, US-003, US-004 |
| E-03 | Add Age Groups | US-005 |
| E-04 | Edit Age Groups | US-006, US-007 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Authenticate before accessing screen | E-01 | High |
| US-002 | Browse age groups and return to menu | E-02 | High |
| US-003 | Print enrolment age group table | E-02 | Low |
| US-004 | Search for an age group using the popup | E-02 | Medium |
| US-005 | Add a new enrolment age group | E-03 | High |
| US-006 | Navigate to and open an existing age group | E-04 | High |
| US-007 | Edit an existing enrolment age group | E-04 | High |

---

## 4. User Stories -- Epic 1: Access

### US-001: Authenticate before accessing screen

**As a** school staff member,
**I want** the system to verify my school user credentials before allowing access to the Enrolment Age Group Table Maintenance screen,
**So that** only authorised staff can view or change enrolment age group data.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am a registered school user with access level 1 or higher | I open the screen from the menu | The navigation screen opens |
| AC-002 | I am not a registered school user | I attempt to open the screen | The screen does not open and I am returned to the menu |

**User Interface:** Authentication happens automatically before the Enrolment Age Group Table Maintenance screen (green-screen title: 'Maintain Enrolment Age Group Table', DDS record format: SCRN1) is displayed.

**Business Rules:** BR-001

---

## 5. User Stories -- Epic 2: Navigation

### US-002: Browse age groups and return to menu

**As a** school staff member,
**I want** to use Roll Up and Roll Down to browse through all enrolment age groups, and press Cmd01 to exit,
**So that** I can review the list without opening each record.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | Records exist | I press Roll Up | The next age group is displayed |
| AC-002 | I am at the last record | I press Roll Up | The first record is displayed (wraps) |
| AC-003 | I press Roll Down | | The previous age group is displayed |
| AC-004 | I am at the first record | I press Roll Down | The last record is displayed (wraps) |
| AC-005 | I am on the navigation screen | I press Cmd01 | Screen closes and I return to the menu |

**Business Rules:** BR-002, BR-003

---

### US-003: Print enrolment age group table

**As a** school staff member,
**I want** to press Cmd05 to print the full list of enrolment age groups,
**So that** I have a printed reference of all configured codes and ranges.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd05 | A print job is submitted in the background; the screen returns immediately |

**Business Rules:** BR-005

---

### US-004: Search for an age group using the popup

**As a** school staff member,
**I want** to press Cmd03 to open a search popup,
**So that** I can find an enrolment age group without knowing its code.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd03 | The age group search popup opens |
| AC-002 | I select a record | The popup closes | The age group code is populated in the navigation field |
| AC-003 | I exit without selecting | The popup closes | The screen is unchanged |

**Business Rules:** BR-004

---

## 6. User Stories -- Epic 3: Add Age Groups

### US-005: Add a new enrolment age group

**As a** school staff member,
**I want** to press Cmd09 to add a new enrolment age group with a description, short name, and age range,
**So that** new student age categories are available for use in the enrolment process.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I press Cmd09 | The system assigns the next code | The detail entry screen (DDS record format: SCRN2) opens with the auto-assigned code and blank fields |
| AC-002 | I fill in all fields and press Cmd07 | All validations pass | The new record is saved; I return to the navigation screen |
| AC-003 | I leave description blank | I press Cmd07 | Error -- "Description must not be blank !" |
| AC-004 | I leave short name blank | I press Cmd07 | Error -- "Age Group Short Name must not be blank !" |
| AC-005 | I leave lower age limit as zero | I press Cmd07 | Error -- "Age Group Lower Limit must not be zero !" |
| AC-006 | I leave upper age limit as zero | I press Cmd07 | Error -- "Age Group Upper Limit must not be zero !" |
| AC-007 | I enter upper limit less than lower limit | I press Cmd07 | Error -- "Age Upper Limit must not be smaller than Lower Limit !" |
| AC-008 | I want to cancel | I press Cmd01 | I return to the navigation screen; no record is saved |

**User Interface:** The detail entry screen (DDS record format: SCRN2) shows the auto-assigned code as read-only.

**Business Rules:** BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-014

---

## 7. User Stories -- Epic 4: Edit Age Groups

### US-006: Navigate to and open an existing age group

**As a** school staff member,
**I want** to type an age group code and press Cmd07 to open it for editing,
**So that** I can quickly access a specific record.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I type a valid code | I press Cmd07 | The detail screen opens with the existing description, short name, and age limits |
| AC-002 | I type zero | I press Cmd07 | Error -- "Age Group Number must not be zero !" |
| AC-003 | I type a code that does not exist | I press Cmd07 | An error message is shown |

**Business Rules:** BR-006, BR-007

---

### US-007: Edit an existing enrolment age group

**As a** school staff member,
**I want** to open an existing enrolment age group and change its description, short name, or age range,
**So that** enrolment age group data stays accurate.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | The detail screen is open with existing values | I change any field and press Cmd07 | All validations apply; if passing, the record is updated and I return to the navigation screen |
| AC-002 | I try to change the age group code | | The code field is non-editable on the detail screen |

**Business Rules:** BR-009, BR-010, BR-011, BR-012, BR-013, BR-014

---

*End of Enrolment Age Group Table Maintenance User Stories*
*Generated: December 2026*
