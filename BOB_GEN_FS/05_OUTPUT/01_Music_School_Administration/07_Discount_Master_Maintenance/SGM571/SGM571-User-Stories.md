# Discount Details Maintenance
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM571 -- Discount Details Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Document Overview
2. Epic Map
3. User Story Inventory
4. User Stories -- Epic 1: Access and Security
5. User Stories -- Epic 2: Screen Navigation
6. User Stories -- Epic 3: Browse Discount Bands
7. User Stories -- Epic 4: Add and Edit Discount Bands
8. User Stories -- Epic 5: Delete Discount Bands

---

## 1. Document Overview

**Total Stories:** 8
**Total Epics:** 5
**Program:** SGM571 / SGM571CL
**Screens:** Discount Details Maintenance (DDS record format: SCRN1 and SCRN2)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access and Security | US-001 |
| E-02 | Screen Navigation | US-002 |
| E-03 | Browse Discount Bands | US-003 |
| E-04 | Add and Edit Discount Bands | US-004 |
| E-05 | Delete Discount Bands | US-005 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Authenticate before accessing screen | E-01 | High |
| US-002 | Navigate to a discount code | E-02 | High |
| US-003 | Browse existing discount bands | E-03 | High |
| US-004 | Add a new discount band | E-04 | High |
| US-005 | Edit an existing discount band | E-04 | High |
| US-006 | Delete a discount band | E-05 | Medium |
| US-007 | Print discount bands report | E-02 | Low |
| US-008 | Search for a band using the popup | E-03 | Medium |

---

## 4. User Stories -- Epic 1: Access and Security

### US-001: Authenticate before accessing screen

**As a** school staff member,
**I want** the system to verify my identity before allowing me to access the Discount Details Maintenance screen,
**So that** only authorised school users can view or change discount band data.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am a registered school user with access level 1 or higher | I open the Discount Details Maintenance from the menu | The screen opens |
| AC-002 | I am not a registered school user | I attempt to open the screen from the menu | The screen does not open and I am returned to the menu |
| AC-003 | The Discount Details screen is opened automatically after I save a new discount code header | The cascade opens | The screen opens immediately without a separate authentication step |

**User Interface:** The Discount Details Maintenance screen (green-screen title: 'Discount Details Maintenance', DDS record format: SCRN1) is displayed after successful authentication.

**Business Rules:** BR-001, BR-002

---

## 5. User Stories -- Epic 2: Screen Navigation

### US-002: Navigate to a discount code

**As a** school staff member,
**I want** to enter or search for a discount code on the Discount Details Maintenance screen,
**So that** I can view and manage the discount bands for that code.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I know the discount code | I type it in the discount code field and press Cmd07 | The screen shows the discount description; I can browse its bands |
| AC-002 | I do not know the code | I press Cmd02 to open the search popup | A filtered list of discount codes is shown; I select one and the code is populated |
| AC-003 | I enter a code that does not exist | I press Cmd07 | An error message is shown: "Discount code is not valid." |
| AC-004 | I leave the discount code blank | I press Cmd07 | An error message is shown: "Discount code must be entered." |
| AC-005 | I am finished | I press Cmd01 | The screen closes and I return to the previous screen |

**User Interface:** Navigation field on the Discount Details Maintenance screen (DDS record format: SCRN1). Cmd02 opens the discount code search popup. The discount description appears in pink to the right.

**Business Rules:** BR-004, BR-005, BR-009, BR-010

---

### US-007: Print discount bands report

**As a** school staff member,
**I want** to press Cmd05 to print the discount bands for the current discount code,
**So that** I have a paper copy for review or distribution.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | A discount code is selected | I press Cmd05 | A print job is submitted in the background and the screen returns to the navigation screen |

**Business Rules:** BR-007

---

## 6. User Stories -- Epic 3: Browse Discount Bands

### US-003: Browse existing discount bands

**As a** school staff member,
**I want** to use the Roll Up and Roll Down keys to scroll through the bands for the current discount code,
**So that** I can view all configured discount bands without selecting them one by one.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | A discount code is selected | I press Roll Up | The next band for this discount code is displayed in the navigation screen |
| AC-002 | A discount code is selected | I press Roll Down | The previous band for this discount code is displayed |

**Business Rules:** BR-008

---

### US-008: Search for a band using the popup

**As a** school staff member,
**I want** to press Cmd03 to open a search popup showing all existing bands for the current discount code,
**So that** I can quickly jump to a specific band rather than scrolling.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | A discount code is selected | I press Cmd03 | The band search popup opens showing existing bands |
| AC-002 | I select a band from the popup | The popup closes | The screen positions on the selected band's Level From value |
| AC-003 | I exit the popup without selecting | The popup closes | The screen is unchanged |

**Business Rules:** BR-006

---

## 7. User Stories -- Epic 4: Add and Edit Discount Bands

### US-004: Add a new discount band

**As a** school staff member,
**I want** to press Cmd09 to add a new discount band for the current discount code,
**So that** the discount structure covers additional enrolment levels.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | A valid discount code is selected | I press Cmd09 | The system assigns a Level From automatically (last band's Level To + 1, or 0 if no bands exist) and opens the detail entry screen |
| AC-002 | The auto-assigned Level From would overlap an existing band | The system detects the overlap | An error is shown: "Level from will overlap with other record." The detail screen does not open |
| AC-003 | The detail entry screen (DDS record format: SCRN2) is open | I enter a Level To and Discount Rate and press Cmd07 | The band is validated and saved; I return to the navigation screen |
| AC-004 | I enter a Level To that falls within another existing band | I press Cmd07 | An error is shown: "Level to is overlapping with other record." |
| AC-005 | I enter a Level To lower than Level From | I press Cmd07 | An error is shown: "Discount Level to must be >= level from." |
| AC-006 | I leave Level To at zero | I press Cmd07 | An error is shown: "Discount level to must be entered." |
| AC-007 | I leave Discount Rate at zero | I press Cmd07 | An error is shown: "Discount rate must be entered." |
| AC-008 | I enter a Discount Rate above 100 | I press Cmd07 | An error is shown: "Discount rate must be >0 and <= 100." |
| AC-009 | The detail screen is open and I want to cancel | I press Cmd01 | The new band is discarded and I return to the navigation screen |

**User Interface:** Cmd09 is on the navigation screen (DDS record format: SCRN1). The detail entry screen (DDS record format: SCRN2) shows the Level From as read-only, with editable Level To and Discount Rate fields.

**Business Rules:** BR-011, BR-012, BR-013, BR-014, BR-017, BR-018, BR-019, BR-020, BR-021, BR-022

---

### US-005: Edit an existing discount band

**As a** school staff member,
**I want** to open an existing discount band and change its Level To or Discount Rate,
**So that** I can correct or update discount ranges without deleting and re-adding them.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | An existing band is shown on the navigation screen | I press Cmd07 | The detail entry screen opens showing the current Level From (read-only), Level To, and Discount Rate |
| AC-002 | I change the Level To or Discount Rate and press Cmd07 | The same validations as adding apply | Band is saved if validations pass; error messages shown if any validation fails |
| AC-003 | The band is in use by another user | I attempt to open it | A record-locked warning is shown; I may cancel or wait and retry |

**Business Rules:** BR-013, BR-016, BR-017, BR-018, BR-019, BR-021, BR-022

---

## 8. User Stories -- Epic 5: Delete Discount Bands

### US-006: Delete a discount band

**As a** school staff member,
**I want** to press Cmd24 on an existing band to delete it permanently,
**So that** I can remove obsolete or incorrect discount bands from the system.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | An existing discount band is open on the detail entry screen (DDS record format: SCRN2) | I press Cmd24 | The band is deleted and I return to the navigation screen |
| AC-002 | I am adding a new band (detail screen is open in add mode) | I look for Cmd24 | Cmd24 is not available (it is hidden on new record entry) |

**Business Rules:** BR-015

---

*End of Discount Details Maintenance User Stories*
*Generated: December 2026*
