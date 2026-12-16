# Age Group Table Maintenance
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM581 -- Age Group Table Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Document Overview
2. Epic Map
3. User Story Inventory
4. User Stories -- Epic 1: Access and Security
5. User Stories -- Epic 2: Screen Navigation
6. User Stories -- Epic 3: Browse Age Groups
7. User Stories -- Epic 4: Add Age Groups
8. User Stories -- Epic 5: Edit Age Groups

---

## 1. Document Overview

**Total Stories:** 7
**Total Epics:** 5
**Programs:** SGM581 / SGM581CL / SGM597
**Screens:** Age Group Navigation (DDS record format: SCRN1 of SGM581FM), Age Group Detail (DDS record format: SCRN1 of SGM597FM)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access and Security | US-001 |
| E-02 | Screen Navigation | US-002, US-003 |
| E-03 | Browse Age Groups | US-004 |
| E-04 | Add Age Groups | US-005 |
| E-05 | Edit Age Groups | US-006, US-007 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Authenticate before accessing screen | E-01 | High |
| US-002 | Navigate using roll keys and return | E-02 | High |
| US-003 | Print age group table | E-02 | Low |
| US-004 | Browse and locate an age group by code | E-03 | High |
| US-005 | Add a new age group | E-04 | High |
| US-006 | Edit an existing age group | E-05 | High |
| US-007 | Search for an age group using the popup | E-03 | Medium |

---

## 4. User Stories -- Epic 1: Access and Security

### US-001: Authenticate before accessing screen

**As a** school staff member,
**I want** the system to verify my school user credentials before showing the Age Group Table Maintenance screen,
**So that** only authorised staff can view or change age group data.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am a registered school user with access level 1 or higher | I open the Age Group Table Maintenance from the menu | The navigation screen opens |
| AC-002 | I am not registered as a school user | I attempt to open the screen | The screen does not open and I am returned to the menu |

**User Interface:** Authentication is handled automatically before the Age Group Table Maintenance navigation screen (green-screen title: 'SEN515-1', DDS record format: SCRN1 of SGM581FM) is displayed.

**Business Rules:** BR-001

---

## 5. User Stories -- Epic 2: Screen Navigation

### US-002: Navigate using roll keys and return

**As a** school staff member,
**I want** to use Roll Up and Roll Down keys to scroll through age groups, and press Cmd01 to exit,
**So that** I can quickly browse the full list without selecting each record individually.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | Age groups exist in the system | I press Roll Up | The next age group is displayed in the navigation screen |
| AC-002 | I am on the last age group | I press Roll Up | The first age group is displayed (wraps around) |
| AC-003 | I press Roll Down | | The previous age group is displayed |
| AC-004 | I am on the first age group | I press Roll Down | The last age group is displayed (wraps around) |
| AC-005 | I am on the navigation screen | I press Cmd01 | The screen closes and I return to the menu |

**Business Rules:** BR-002, BR-003

---

### US-003: Print age group table

**As a** school staff member,
**I want** to press Cmd05 to print a report of all age groups,
**So that** I have a printed reference of all configured age group codes and their ranges.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd05 | A print job is submitted in the background; the screen returns to the navigation screen immediately |

**Business Rules:** BR-005, BR-017, BR-018

---

## 6. User Stories -- Epic 3: Browse Age Groups

### US-004: Browse and locate an age group by code

**As a** school staff member,
**I want** to type an age group code in the navigation field and press Cmd07 to view its details,
**So that** I can quickly access a specific age group without scrolling.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I know the age group code | I type it and press Cmd07 | The detail screen opens with the age group's information |
| AC-002 | I type zero | I press Cmd07 | Error -- "Age Group Code cannot be zero !" |
| AC-003 | I type a code that does not exist | I press Cmd07 | Error -- "Age Group Code not exist, please check !" |

**Business Rules:** BR-006, BR-007

---

### US-007: Search for an age group using the popup

**As a** school staff member,
**I want** to press Cmd03 to open an age group search popup,
**So that** I can find an age group by browsing the list rather than knowing the code.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd03 | The age group search popup opens |
| AC-002 | I select an age group from the popup | The popup closes | The selected age group code is populated in the navigation field |
| AC-003 | I exit the popup without selecting | The popup closes | The navigation screen is unchanged |

**Business Rules:** BR-004

---

## 7. User Stories -- Epic 4: Add Age Groups

### US-005: Add a new age group

**As a** school staff member,
**I want** to press Cmd09 to add a new age group with a description, short name, and age range,
**So that** new student age categories can be supported by the system.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I press Cmd09 on the navigation screen | The system assigns a new code automatically | The detail screen opens with the auto-assigned code shown and all other fields blank |
| AC-002 | I enter a description, short name, lower and upper age limits, and press Cmd07 | All validations pass | The new age group is saved; I return to the navigation screen |
| AC-003 | I leave description blank | I press Cmd07 | Error -- "Description must not be blank !" |
| AC-004 | I leave short name blank | I press Cmd07 | Error -- "Age Group Short name must not be blank !" |
| AC-005 | I leave lower age limit as zero | I press Cmd07 | Error -- "Age Group Lower Limit must not be zero !" |
| AC-006 | I leave upper age limit as zero | I press Cmd07 | Error -- "Age Group Upper Limit must not be zero !" |
| AC-007 | I enter an upper limit less than the lower limit | I press Cmd07 | Error -- "Age Upper Limit must not be smaller than Lower Limit !" |
| AC-008 | I want to cancel | I press Cmd01 | The new age group is not saved; I return to the navigation screen |

**User Interface:** The Age Group Detail screen (green-screen title: 'SEN515-2', DDS record format: SCRN1 of SGM597FM) shows the auto-assigned code as read-only with editable Description, Short Name, Lower Age Limit, and Upper Age Limit fields.

**Business Rules:** BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015

---

## 8. User Stories -- Epic 5: Edit Age Groups

### US-006: Edit an existing age group

**As a** school staff member,
**I want** to open an existing age group and update its description, short name, or age range,
**So that** age group information stays accurate over time.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I navigate to or type a valid age group code and press Cmd07 | The detail screen opens | The current description, short name, and age range are displayed for editing |
| AC-002 | I update any field and press Cmd07 | All validations pass | The changes are saved; I return to the navigation screen |
| AC-003 | I try to change the age group code on the detail screen | | The code field is non-editable (shown as output only) |

**Business Rules:** BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015

---

*End of Age Group Table Maintenance User Stories*
*Generated: December 2026*
