# Age Group Table Maintenance
## Business Rules Wiki

**Document Version:** 2.0 (Business View)
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM581 -- Age Group Table Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. Age Group Code Rules
5. Age Group Detail Entry Rules
6. Delete Rules
7. Batch Print Rules
8. Data Entities Used
9. Business Validation Rules
10. Error Messages
11. External Interfaces
12. Known Business Constraints

---

## 1. Overview

The Age Group Table Maintenance screen allows school staff to maintain a reference table of student age groups. Each age group has a system-assigned code, a description, a short name, and a lower and upper age limit. These codes are used by other modules in the system to categorise students and validate course enrolment eligibility.

**Screen title:** Age Group Table Maintenance
**Green-screen title:** 'SEN515-1' (DDS record format: SCRN1 of SGM581FM)
**Detail screen title:** 'SEN515-2' (DDS record format: SCRN1 of SGM597FM)

---

## 2. User Access and Security

### BR-001: School User Authentication Required

**Rule:** Only authorised school users with access level 1 or higher may open the Age Group Table Maintenance screen.

**Business Impact:**
- Pass: Age Group Maintenance screen opens.
- Fail: Screen does not open; user is returned to the menu.

**Related Stories:** US-001

---

## 3. Screen Navigation

### BR-002: Cmd01 Returns to Menu

**Rule:** Pressing Cmd01 on the navigation screen (DDS record format: SCRN1 of SGM581FM) closes the screen and returns the user to the menu.

**Business Impact:**
- Pass: Returns to menu without any change.

**Related Stories:** US-002

---

### BR-003: Roll Keys Browse Age Groups

**Rule:** The Roll Up and Roll Down keys navigate forward and backward through the age group list. Roll Up at the last record wraps to the first record. Roll Down at the first record wraps to the last.

**Business Impact:**
- Pass: Next or previous age group is displayed in the navigation screen.

**Related Stories:** US-002

---

### BR-004: Cmd03 Opens Age Group Search Popup

**Rule:** Pressing Cmd03 opens an interactive age group search popup. Selecting a record returns the age group code to the navigation screen.

**Business Impact:**
- Pass: Selected age group code is populated in the navigation field.
- Fail: If user exits without selecting, the screen is unchanged.

**Related Stories:** US-002

---

### BR-005: Cmd05 Submits Batch Print

**Rule:** Pressing Cmd05 submits a background print job for the full age group table.

**Business Impact:**
- Pass: Print job is queued.

**Related Stories:** US-003

---

## 4. Age Group Code Rules

### BR-006: Age Group Code Must Be Non-Zero Before Navigating to Detail

**Rule:** The age group code field must not be zero when pressing Cmd07 to open the detail screen.

**Business Impact:**
- Pass: Code is validated against the age group table.
- Fail: Error shown -- "Age Group Code cannot be zero !"

**Related Stories:** US-004

---

### BR-007: Age Group Code Must Exist for Edit

**Rule:** When pressing Cmd07 (edit), the entered age group code must exist in the system.

**Business Impact:**
- Pass: Detail screen opens with existing values loaded.
- Fail: Error shown -- "Age Group Code not exist, please check !"

**Related Stories:** US-004

---

### BR-008: Age Group Code Is Auto-Assigned for New Records

**Rule:** When adding a new age group (Cmd09), the system automatically assigns the next available code. The new code is set to the current highest code plus one. If no age groups exist, the code starts at 1.

**Detail:** The user cannot manually specify a new age group code. The system manages code assignment.

**Business Impact:**
- Pass: New age group opens on the detail screen with the auto-assigned code shown.

**Related Stories:** US-005

---

### BR-009: Age Group Code Is Immutable After Creation

**Rule:** Once an age group record is created, its code cannot be changed through any screen. The code field is shown as read-only on the detail screen.

**Business Impact:**
- Pass: Code is displayed for reference only; cannot be edited.

**Related Stories:** US-005

---

## 5. Age Group Detail Entry Rules

### BR-010: Description Is Mandatory

**Rule:** The age group description must not be blank when saving on the detail screen (DDS record format: SCRN1 of SGM597FM).

**Business Impact:**
- Pass: Validation continues.
- Fail: Error shown -- "Description must not be blank !"

**Related Stories:** US-005

---

### BR-011: Short Name Is Mandatory

**Rule:** The age group short name must not be blank.

**Business Impact:**
- Pass: Validation continues.
- Fail: Error shown -- "Age Group Short name must not be blank !"

**Related Stories:** US-005

---

### BR-012: Lower Age Limit Is Mandatory

**Rule:** The lower age limit must not be zero.

**Business Impact:**
- Pass: Upper limit validation proceeds.
- Fail: Error shown -- "Age Group Lower Limit must not be zero !"

**Related Stories:** US-005

---

### BR-013: Upper Age Limit Is Mandatory

**Rule:** The upper age limit must not be zero.

**Business Impact:**
- Pass: Comparison to lower limit proceeds.
- Fail: Error shown -- "Age Group Upper Limit must not be zero !"

**Related Stories:** US-005

---

### BR-014: Upper Age Limit Must Not Be Less Than Lower Age Limit

**Rule:** The upper age limit must be greater than or equal to the lower age limit.

**Business Impact:**
- Pass: Age group range is valid; record is ready to save.
- Fail: Error shown -- "Age Upper Limit must not be smaller than Lower Limit !"

**Related Stories:** US-005

---

### BR-015: Audit Trail Maintained on Every Save

**Rule:** Every age group record stores the creation date, time, and user, as well as the last update date, time, and user. These are populated automatically on every save.

**Business Impact:**
- Pass: Audit trail is complete for all additions and updates.

**Related Stories:** US-005

---

## 6. Delete Rules

### BR-016: Delete Function Has Been Permanently Removed

**Rule:** Age group records cannot be deleted through any screen. The delete function was present in the original system but was permanently removed in April 2007. No Cmd24 delete option is available.

**Business Impact:**
- N/A: Deletion is not possible from the UI. Any record removal requires direct database intervention.

**Related Stories:** N/A

---

## 7. Batch Print Rules

### BR-017: Batch Report Is Always Background

**Rule:** The age group report is always submitted as a background job. It is never run interactively. The screen returns immediately after submission.

**Business Impact:**
- Pass: Report job is queued; screen returns to navigation.

**Related Stories:** US-003

---

### BR-018: Report Prints 15 Lines Per Page

**Rule:** The age group report prints a maximum of 15 detail lines per page before printing a new page header.

**Business Impact:**
- Pass: Report is correctly paginated.

**Related Stories:** US-003

---

## 8. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| Age Group Table | Stores each age group's code, description, short name, and age range | Read, Write, Update |
| School User Master | Provides the user's name for audit display | Read |
| System Configuration | Provides school name and screen identifier | Read |

---

## 9. Business Validation Rules

| # | Input | Rule | Outcome on Fail |
|---|---|---|---|
| V-001 | Age Group Code (navigation) | Must not be zero | "Age Group Code cannot be zero !" |
| V-002 | Age Group Code (navigation) | Must exist in system | "Age Group Code not exist, please check !" |
| V-003 | Description | Must not be blank | "Description must not be blank !" |
| V-004 | Short Name | Must not be blank | "Age Group Short name must not be blank !" |
| V-005 | Lower Age Limit | Must not be zero | "Age Group Lower Limit must not be zero !" |
| V-006 | Upper Age Limit | Must not be zero | "Age Group Upper Limit must not be zero !" |
| V-007 | Upper Age Limit vs Lower | Upper must be >= Lower | "Age Upper Limit must not be smaller than Lower Limit !" |

---

## 10. Error Messages

| # | Message Text (Verbatim from Source) |
|---|---|
| 1 | Age Group Code cannot be zero ! |
| 2 | Age Group Code not exist, please check ! (navigation) |
| 3 | Description must not be blank ! (detail) |
| 4 | Age Group Short name must not be blank ! |
| 5 | Age Group Lower Limit must not be zero ! |
| 6 | Age Group Upper Limit must not be zero ! |
| 7 | Age Upper Limit must not be smaller than Lower Limit ! |

---

## 11. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School User Authentication | At screen entry | Verifies user is an authorised school user |
| Age Group Search Popup | Cmd03 | Interactive search to locate an age group code |
| Batch Print | Cmd05 | Background print of all age group records |
| Age Group Detail Maintenance | Cmd07 or Cmd09 | Opens the detail entry screen for editing or adding |
| Date Utilities | On save | Retrieve current date and convert between display and storage formats |

---

## 12. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | Age group codes cannot be deleted | Once created, an incorrect age group code remains in the system permanently. If cleanup is required, it must be done by a database administrator. |
| C-002 | Age group codes auto-assign sequentially | Gaps in the code sequence (caused by deleted records if deletion were ever re-enabled) cannot be filled manually. |
| C-003 | Age groups referenced externally | Age group codes are used by the KIOSK Course Schedule Upload module for age validation. Changes to age group ranges may affect course enrolment eligibility calculations in other modules. |

---

*End of Age Group Table Maintenance Business Rules Wiki*
*Generated: December 2026*
