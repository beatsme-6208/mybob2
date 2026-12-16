# Discount Details Maintenance
## Business Rules Wiki

**Document Version:** 2.0 (Business View)
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM571 -- Discount Details Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. Discount Code Entry Rules
5. Band Management Rules
6. Overlap Validation
7. Data Entities Used
8. Business Validation Rules
9. Error Messages
10. External Interfaces
11. Known Business Constraints
12. Modernisation Notes

---

## 1. Overview

The Discount Details Maintenance screen allows school staff to manage the individual discount bands for a selected discount code. Each band defines a numeric range (Level From to Level To) and a discount percentage rate. The system enforces that bands within the same discount code never overlap in their numeric ranges.

This screen is reached either directly from the menu (for maintaining existing discount codes) or automatically as a cascade step after a new discount code header is saved in the Discount Master Maintenance screen.

**Screen title:** Discount Details Maintenance
**Green-screen title:** 'Discount Details Maintenance' (DDS record format: SCRN1 and SCRN2)

---

## 2. User Access and Security

### BR-001: School User Authentication Required (Standalone Entry)

**Rule:** When accessed directly from the menu, the system verifies the user against the school user master before displaying the screen. Only school users with access level 1 or higher may proceed.

**Business Impact:**
- Pass: Discount Details Maintenance screen opens.
- Fail: Screen does not open; user is returned to the menu.

**Related Stories:** US-001

---

### BR-002: Authentication Bypassed on Cascade Entry

**Rule:** When the Discount Details Maintenance screen is opened automatically after saving a new discount code header (cascade from Discount Master Maintenance), authentication is not repeated. The user was already authenticated by the parent screen.

**Business Impact:**
- Pass: Discount Details Maintenance opens immediately with the new discount code pre-populated.
- Fail: N/A.

**Related Stories:** US-001

---

### BR-003: User Type Restricts Visible Discount Codes

**Rule:** The discount code search popup only shows discount codes that belong to the user's registered type (Education, HRD, or both). Users cannot see or maintain discount codes outside their authorised group.

**Business Impact:**
- Pass: Search popup returns only relevant discount codes.
- Fail: N/A -- codes outside the user's group are hidden.

**Related Stories:** US-002

---

## 3. Screen Navigation

### BR-004: Cmd01 Returns to Caller

**Rule:** Pressing Cmd01 on the Discount Details Maintenance screen (DDS record format: SCRN1) returns to the previous screen (either the menu or the Discount Master Maintenance screen).

**Business Impact:**
- Pass: User is returned to caller without any data change.

**Related Stories:** US-002

---

### BR-005: Cmd02 Opens Discount Code Search

**Rule:** Pressing Cmd02 opens a discount code search popup, filtered by the user's type, allowing the user to locate and select a discount code.

**Business Impact:**
- Pass: Selected discount code is populated in the navigation field; discount description is shown.
- Fail: If user exits without selecting, the screen is unchanged.

**Related Stories:** US-002

---

### BR-006: Cmd03 Opens Band Search Popup

**Rule:** Pressing Cmd03 opens a discount band search popup that shows existing bands for the current discount code. Selecting a band positions the screen on that band's Level From.

**Business Impact:**
- Pass: Screen positions on the selected band.
- Fail: If user exits without selecting, the screen is unchanged.

**Related Stories:** US-003

---

### BR-007: Cmd05 Submits Batch Print

**Rule:** Pressing Cmd05 submits a background print job for the discount code currently on screen.

**Business Impact:**
- Pass: Print job is queued.
- Fail: N/A.

**Related Stories:** US-002

---

### BR-008: Roll Keys Browse Bands

**Rule:** The Roll Up and Roll Down keys browse the existing discount bands for the current discount code.

**Business Impact:**
- Pass: Next or previous band is displayed.

**Related Stories:** US-003

---

## 4. Discount Code Entry Rules

### BR-009: Discount Code Is Mandatory

**Rule:** A discount code must be entered before proceeding to band details.

**Business Impact:**
- Pass: System validates the discount code and loads its description.
- Fail: Error shown -- "Discount code must be entered."

**Related Stories:** US-002

---

### BR-010: Discount Code Must Exist

**Rule:** The entered discount code must correspond to an existing discount code header in the system.

**Business Impact:**
- Pass: Discount description and details are loaded.
- Fail: Error shown -- "Discount code is not valid."

**Related Stories:** US-002

---

## 5. Band Management Rules

### BR-011: Level From Is Auto-Assigned When Adding

**Rule:** When the user presses Cmd09 to add a new discount band, the system automatically assigns the Level From value. It is set to the last existing band's Level To value plus one. If no bands exist yet, Level From is set to zero.

**Detail:** The user does not type the Level From value. It is computed by the system to ensure bands are added in sequence.

**Business Impact:**
- Pass: New band is started with the correct Level From; screen shows the detail entry form.

**Related Stories:** US-004

---

### BR-012: Level From = 0 Is Permitted

**Rule:** A Level From value of zero is a valid band start. This was introduced as a business rule amendment in September 2010.

**Business Impact:**
- Pass: Bands starting at zero are accepted and saved.
- Fail: N/A -- this is a permitted value.

**Related Stories:** US-004

---

### BR-013: Level From Cannot Be Changed After Creation

**Rule:** Once a discount band is created, its Level From value cannot be modified. It is displayed as read-only information on the detail screen (DDS record format: SCRN2).

**Detail:** To change the Level From of an existing band, the band must be deleted and re-added.

**Business Impact:**
- Pass: Level From is protected and shown for reference only.
- Fail: N/A -- the field is non-editable.

**Related Stories:** US-004

---

### BR-014: Tentative Record Written Before Detail Screen

**Rule:** When a new band is confirmed on the navigation screen, the system immediately creates a placeholder record before showing the detail entry form. If the user cancels on the detail screen, the system removes this placeholder.

**Detail:** An abnormal job termination (session disconnection) may leave a placeholder record in the discount band table that must be manually cleaned up.

**Business Impact:**
- Pass: Normal save -- placeholder is updated with the entered Level To and Rate.
- Cancel: Placeholder is deleted; band is not saved.

**Related Stories:** US-004

---

### BR-015: Cmd24 Deletes a Single Band

**Rule:** Pressing Cmd24 on the detail entry screen (DDS record format: SCRN2) deletes the current discount band permanently. This command is only available for existing bands; it is hidden when adding a new band.

**Business Impact:**
- Pass: The selected band is removed from the discount code.
- Fail: N/A -- command is hidden on new records.

**Related Stories:** US-005

---

### BR-016: Audit Stamp on Every Save

**Rule:** Every band save records the date, time, and user who made the change.

**Business Impact:**
- Pass: Audit trail maintained for all band additions and updates.

**Related Stories:** US-004

---

## 6. Overlap Validation

### BR-017: Level To Must Be Entered

**Rule:** The Level To field on the detail entry screen (DDS record format: SCRN2) must not be zero.

**Business Impact:**
- Pass: Validation continues.
- Fail: Error -- "Discount level to must be entered."

**Related Stories:** US-004

---

### BR-018: Level To Must Be Greater Than or Equal to Level From

**Rule:** The Level To value must be greater than or equal to the Level From value.

**Business Impact:**
- Pass: Range is valid.
- Fail: Error -- "Discount Level to must be >= level from."

**Related Stories:** US-004

---

### BR-019: Level To Must Not Overlap Another Band

**Rule:** The Level To value must not fall within the range of any other existing band for the same discount code.

**Detail:** The system checks all other bands. If any existing band covers the Level To value, the save is rejected. This ensures bands are contiguous and non-overlapping.

**Business Impact:**
- Pass: Band is saved.
- Fail: Error -- "Level to is overlapping with other record."

**Related Stories:** US-004

---

### BR-020: Level From Must Not Overlap Another Band (New Bands)

**Rule:** The auto-assigned Level From value for a new band must not fall within the range of any existing band.

**Detail:** This check runs automatically when the user confirms the navigation screen to add a new band. If an overlap is detected, the add operation is rejected before the detail entry screen is shown.

**Business Impact:**
- Pass: Detail entry screen is shown.
- Fail: Error -- "Level from will overlap with other record."

**Related Stories:** US-004

---

### BR-021: Discount Rate Is Mandatory

**Rule:** The Discount Rate field must not be zero.

**Business Impact:**
- Pass: Rate validation continues.
- Fail: Error -- "Discount rate must be entered."

**Related Stories:** US-004

---

### BR-022: Discount Rate Must Be Between 0 and 100

**Rule:** The Discount Rate must be greater than zero and less than or equal to 100 percent.

**Business Impact:**
- Pass: Band is accepted for saving.
- Fail: Error -- "Discount rate must be >0 and <= 100."

**Related Stories:** US-004

---

## 7. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| Discount Code Header | Holds the discount code, description, short name, student type, and user group | Read |
| Discount Band Detail | Holds each band's Level From, Level To, and Discount Rate | Read, Write, Update, Delete |
| School User Master | Provides the user's name for audit display | Read |
| System Configuration | Provides the school name and screen identifier for the header | Read |

---

## 8. Business Validation Rules

| # | Input | Rule | Outcome on Fail |
|---|---|---|---|
| V-001 | Discount Code | Must not be zero | "Discount code must be entered." |
| V-002 | Discount Code | Must exist in the system | "Discount code is not valid." |
| V-003 | Level From (auto-assigned, new) | Must not fall within another band | "Level from will overlap with other record." |
| V-004 | Level To | Must not be zero | "Discount level to must be entered." |
| V-005 | Level To | Must be >= Level From | "Discount Level to must be >= level from." |
| V-006 | Level To | Must not overlap another band | "Level to is overlapping with other record." |
| V-007 | Discount Rate | Must not be zero | "Discount rate must be entered." |
| V-008 | Discount Rate | Must be > 0 and <= 100 | "Discount rate must be >0 and <= 100." |

---

## 9. Error Messages

| # | Message Text (Verbatim from Source) |
|---|---|
| 1 | Discount code must be entered. |
| 2 | Discount code is not valid. |
| 3 | Discount level to must be entered. |
| 4 | Discount Level to must be >= level from. |
| 5 | Level to is overlapping with other record. |
| 6 | Level from will overlap with other record. |
| 7 | Discount rate must be entered. |
| 8 | Discount rate must be >0 and <= 100. |

---

## 10. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School User Authentication | At screen entry (standalone path only) | Verifies user is an authorised school user |
| Discount Code Search Popup | Cmd02 | Interactive search to select a discount code |
| Discount Band Search Popup | Cmd03 | Interactive search to locate an existing band |
| Batch Print | Cmd05 | Submits a background print job for the discount code |
| Record Lock Handler | When a band is locked by another user | Presents wait-or-cancel dialog |
| Table Value Lookup | When loading the detail entry screen | Resolves student type and user group codes to descriptions |

---

## 11. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | Level From is immutable | Once a band is created, its start value cannot be changed without deleting and re-adding the band. |
| C-002 | Bands must be contiguous | The system auto-assigns Level From as the previous band's Level To + 1, enforcing sequential banding. |
| C-003 | Batch print depends on additional infrastructure | The print function requires background job services. If these are unavailable, Cmd05 will not work. |
| C-004 | No TBLF03 interactive lookup | Unlike the Discount Master Maintenance header screen, the detail screen shows the student type and user group as read-only display. No interactive lookup is available. |

---

## 12. Modernisation Notes

| # | Observation | Recommendation |
|---|---|---|
| M-001 | Band overlap validation is a two-pass sequential scan. | A modernised version could use a single SQL range query to check overlaps more efficiently and handle concurrency correctly. |
| M-002 | Level From is part of the composite primary key, making it immutable. | A surrogate key design in a modernised version would allow Level From to be changed. |
| M-003 | The tentative write pattern creates orphan risk on job crash. | A modernised implementation using SQL transactions (COMMIT/ROLLBACK) would eliminate orphan records. |
| M-004 | Level From = 0 is allowed since 2010 but was originally > 0 only. | Document this as a live business rule; do not reintroduce the > 0 check in any migration. |

---

*End of Discount Details Maintenance Business Rules Wiki*
*Generated: December 2026*
