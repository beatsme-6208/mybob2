# Reason Table Maintenance
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM503 -- Reason Table Maintenance
**Document Standard:** Business View v2

---

## 1. Document Overview

**Total Stories:** 7
**Total Epics:** 4
**Program:** SGM503 / SGM503CL
**Screens:** Reason Table Navigation (DDS record format: SCRN1), Reason Table Detail (DDS record format: SCRN2)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access and Security | US-001 |
| E-02 | Navigation and Search | US-002, US-003 |
| E-03 | Add and Edit Reason Codes | US-004, US-005 |
| E-04 | Delete Reason Codes | US-006, US-007 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Authenticate and check access level | E-01 | High |
| US-002 | Navigate and search reason codes | E-02 | High |
| US-003 | Print the reason table | E-02 | Low |
| US-004 | Add a new reason code | E-03 | High |
| US-005 | Edit an existing reason code | E-03 | High |
| US-006 | Delete a reason code | E-04 | Medium |
| US-007 | View reason table in read-only mode | E-01 | Medium |

---

## 4. User Stories -- Epic 1: Access and Security

### US-001: Authenticate and check access level

**As a** school staff member,
**I want** the system to verify my school credentials and determine my access level before showing the Reason Table Maintenance screen,
**So that** only authorised staff can maintain reason codes.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am a school user with access level 1 or higher | I open the screen from the menu | The screen opens |
| AC-002 | I am not a registered school user | I attempt to open the screen | The screen does not open and I am returned to the menu |

**Business Rules:** BR-001

---

### US-007: View reason table in read-only mode

**As a** school staff member with limited access,
**I want** to view the reason table without being able to change any records,
**So that** I can look up reason codes for reference without risk of accidental changes.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | My access level is below the special level parameter | I open the screen | The screen opens in read-only mode |
| AC-002 | I am in read-only mode | I press Cmd07 on the detail screen | Nothing happens; the Accept command is blocked |
| AC-003 | I am in read-only mode | I look for Cmd24 | The Delete command is not available |

**Business Rules:** BR-002

---

## 5. User Stories -- Epic 2: Navigation and Search

### US-002: Navigate and search reason codes

**As a** school staff member,
**I want** to use Roll Up/Down keys to browse through reason codes and Cmd03 to search, and Cmd01 to exit,
**So that** I can find any reason code quickly.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | Records exist | I press Roll Up | The next reason code record is displayed |
| AC-002 | Records exist | I press Roll Down | The previous reason code record is displayed |
| AC-003 | I press Cmd03 | | The reason code search popup opens; I can find and select a record |
| AC-004 | I press Cmd01 | | The screen closes and I return to the menu |

**Business Rules:** BR-003, BR-004, BR-005

---

### US-003: Print the reason table

**As a** school staff member,
**I want** to press Cmd05 to print the full reason table,
**So that** I have a printed reference of all reason codes, their descriptions, and flags.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the navigation screen | I press Cmd05 | A print job is submitted in the background; screen returns immediately |

**Business Rules:** BR-006

---

## 6. User Stories -- Epic 3: Add and Edit Reason Codes

### US-004: Add a new reason code

**As a** school staff member with maintenance access,
**I want** to enter a field name and reason code on the navigation screen and press Cmd07 to open the detail screen and enter a description,
**So that** new reason codes are available for use by business processes.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I enter a valid field name and reason code and press Cmd07 | The combination does not exist | The detail screen opens with blank fields; I enter a description and press Cmd07 to save |
| AC-002 | I enter SIDVRS as the field name | I press Cmd07 | Error -- "Not allow to enter new reason code for SIDVRS" |
| AC-003 | I enter a reason code outside the partition range | I press Cmd07 | A range error is shown |
| AC-004 | I leave the description blank on the detail screen | I press Cmd07 | Error -- "Description must be entered." |
| AC-005 | I set the default flag to Y and a default already exists for this field name | I press Cmd07 | Error -- "A Default Value for this reason already exists." |
| AC-006 | I save a code for SMTRSN, SSAJRC, SWFRSN, SWARSN, or SPGWRS | Record is saved | The same code and description are automatically mirrored to the SIDVRS partition |
| AC-007 | I want to cancel | I press Cmd01 on the detail screen | The placeholder is deleted; I return to the navigation screen |

**User Interface:** Navigation screen (DDS record format: SCRN1) for field name and code entry. Detail entry screen (DDS record format: SCRN2) for description and default flag.

**Business Rules:** BR-007 to BR-015, BR-018

---

### US-005: Edit an existing reason code

**As a** school staff member with maintenance access,
**I want** to open an existing reason code and change its description or default flag,
**So that** reason code descriptions stay accurate.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I navigate to or enter an existing field name and code | I press Cmd07 | The detail screen opens with the current description and flag |
| AC-002 | I update the description and press Cmd07 | Validation passes | Record is saved; SIDVRS is updated if applicable |
| AC-003 | The record has a 'P' (protected) flag | I open it | The description is shown but I cannot edit it |
| AC-004 | The record is locked by another user | I try to open it | A warning is shown; I may cancel or retry |

**Business Rules:** BR-013, BR-015, BR-016, BR-017, BR-018

---

## 7. User Stories -- Epic 4: Delete Reason Codes

### US-006: Delete a reason code

**As a** school staff member with maintenance access,
**I want** to delete an existing reason code from the detail screen,
**So that** obsolete or incorrect codes are removed.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | An existing reason code is on the detail screen | I press Cmd24 | The record is deleted; I return to the navigation screen |
| AC-002 | I try to delete SPGWRS code 400 | I press Cmd24 | Error -- "Records exist for this Table Field, cannot delete." |
| AC-003 | I am in read-only mode | I look for Cmd24 | The command is not available |

**Note on Cmd24:** Since August 2022, the Cmd24 label is no longer displayed on the detail screen, but the function key is still operational. Users who know the key combination can still delete records.

**Business Rules:** BR-020, BR-021

---

*End of Reason Table Maintenance User Stories*
*Generated: December 2026*
