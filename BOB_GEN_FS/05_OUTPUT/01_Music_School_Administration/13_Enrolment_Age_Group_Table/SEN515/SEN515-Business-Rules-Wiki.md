# Enrolment Age Group Table Maintenance
## Business Rules Wiki

**Document Version:** 1.0 (Business View)
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SEN515 -- Enrolment Age Group Table Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. Age Group Code Rules
5. Age Group Detail Entry Rules
6. Delete Rules
7. Data Entities Used
8. Business Validation Rules
9. Error Messages
10. External Interfaces
11. Known Business Constraints
12. Modernisation Notes

---

## 1. Overview

The Enrolment Age Group Table Maintenance screen allows school staff to maintain the age groups used during student enrolment. Each age group has a system-assigned code, a description, a short name, and a lower and upper age limit.

**Screen title:** Enrolment Age Group Table Maintenance
**Green-screen title:** 'Maintain Enrolment Age Group Table' (DDS record format: SCRN1 and SCRN2)

---

## 2. User Access and Security

### BR-001: School User Authentication Required

**Rule:** Only school users with access level 1 or higher may open the Enrolment Age Group Table Maintenance screen.

**Business Impact:**
- Pass: Screen opens.
- Fail: Screen does not open; user is returned to the menu.

**Related Stories:** US-001

---

## 3. Screen Navigation

### BR-002: Cmd01 Returns to Menu

**Rule:** Pressing Cmd01 on the navigation screen (DDS record format: SCRN1) closes the screen and returns to the menu.

**Business Impact:**
- Pass: Returns to menu without any change.

**Related Stories:** US-002

---

### BR-003: Roll Keys Browse Enrolment Age Groups

**Rule:** The Roll Up and Roll Down keys navigate forward and backward through the enrolment age group list. Roll Up at the last record wraps to the first record. Roll Down at the first record wraps to the last.

**Business Impact:**
- Pass: Next or previous age group is displayed.

**Related Stories:** US-002

---

### BR-004: Cmd03 Opens Age Group Search Popup

**Rule:** Pressing Cmd03 opens an age group search popup. Selecting a record returns the age group code to the navigation screen.

**Business Impact:**
- Pass: Selected age group code is populated in the navigation field.
- Fail: If user exits without selecting, the screen is unchanged.

**Related Stories:** US-002

---

### BR-005: Cmd05 Submits Batch Print

**Rule:** Pressing Cmd05 submits a background print job for the full enrolment age group table.

**Business Impact:**
- Pass: Print job is queued.

**Related Stories:** US-003

---

## 4. Age Group Code Rules

### BR-006: Age Group Code Must Be Non-Zero Before Navigating to Detail

**Rule:** The age group code field must not be zero when pressing Cmd07 to open the detail screen.

**Business Impact:**
- Pass: Code is validated.
- Fail: Error shown -- "Age Group Number must not be zero !"

**Related Stories:** US-004

---

### BR-007: Age Group Code Must Exist for Edit

**Rule:** The entered age group code must exist in the enrolment age group table when pressing Cmd07.

**Business Impact:**
- Pass: Detail screen opens with existing values.
- Fail: Error shown (note: the error message text is misleading -- see Section 9).

**Related Stories:** US-004

---

### BR-008: Age Group Code Is Auto-Assigned for New Records

**Rule:** When adding a new age group (Cmd09), the system automatically assigns the next available code as the current highest code plus one. If no records exist, the first code is 1.

**Detail:** The user cannot manually enter a new code.

**Business Impact:**
- Pass: New detail screen opens with auto-assigned code shown.

**Related Stories:** US-005

---

### BR-009: Age Group Code Is Immutable After Creation

**Rule:** Once created, the age group code cannot be changed through the screen. It is shown as read-only on the detail entry screen (DDS record format: SCRN2).

**Business Impact:**
- Pass: Code is display-only on the detail screen.

**Related Stories:** US-005

---

## 5. Age Group Detail Entry Rules

### BR-010: Description Is Mandatory

**Rule:** The age group description must not be blank when saving on the detail entry screen.

**Business Impact:**
- Pass: Validation continues.
- Fail: Error shown -- "Description must not be blank !"

**Related Stories:** US-005

---

### BR-011: Short Name Is Mandatory

**Rule:** The age group short name must not be blank.

**Business Impact:**
- Pass: Validation continues.
- Fail: Error shown -- "Age Group Short Name must not be blank !"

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

## 6. Delete Rules

### BR-015: Delete Function Is Disabled

**Rule:** The age group delete function is not available from any screen. The delete option was included in the original design but is currently disabled.

**Business Impact:**
- N/A: Deletion cannot be performed from the user interface.

**Related Stories:** N/A

---

## 7. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| Enrolment Age Group Table | Stores each enrolment age group's code, description, short name, and age range | Read, Write, Update |
| System Configuration | Provides school name and screen identifier for the screen header | Read |

---

## 8. Business Validation Rules

| # | Input | Rule | Outcome on Fail |
|---|---|---|---|
| V-001 | Age Group Code (navigation) | Must not be zero | "Age Group Number must not be zero !" |
| V-002 | Age Group Code (navigation) | Must exist in system | Error shown (see Section 9 for note on message text) |
| V-003 | Description | Must not be blank | "Description must not be blank !" |
| V-004 | Short Name | Must not be blank | "Age Group Short Name must not be blank !" |
| V-005 | Lower Age Limit | Must not be zero | "Age Group Lower Limit must not be zero !" |
| V-006 | Upper Age Limit | Must not be zero | "Age Group Upper Limit must not be zero !" |
| V-007 | Upper Age Limit vs Lower | Upper must be >= Lower | "Age Upper Limit must not be smaller than Lower Limit !" |

---

## 9. Error Messages

| # | Message Text (Verbatim from Source) | Note |
|---|---|---|
| 1 | Age Group Number must not be zero ! | Shown when age group code = 0 on navigation screen |
| 2 | Description must not be blank ! | NOTE: This same message is used for BOTH "code not found" on the navigation screen AND "description blank" on the detail screen. The not-found case displays a misleading message. |
| 3 | Age Group Short Name must not be blank ! | |
| 4 | Age Group Lower Limit must not be zero ! | |
| 5 | Age Group Upper Limit must not be zero ! | |
| 6 | Age Upper Limit must not be smaller than Lower Limit ! | |

---

## 10. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School User Authentication | At screen entry | Verifies user is an authorised school user |
| Age Group Search Popup | Cmd03 | Interactive search to locate an enrolment age group code |
| Batch Print | Cmd05 | Background print of all enrolment age group records |
| System Date Utility | At startup | Retrieves the current system date with century |

---

## 11. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | Age group codes cannot be deleted | Once created, records cannot be removed through the screen. Database administrator access is required for removal. |
| C-002 | No change history | The enrolment age group table does not store who created or last modified a record. There is no audit trail for changes. |
| C-003 | Error message ambiguity | When a code is not found in the system, the displayed error message reads "Description must not be blank !" which is misleading. The actual cause is that the code does not exist. |

---

## 12. Modernisation Notes

| # | Observation | Recommendation |
|---|---|---|
| M-001 | The controller program incorrectly identifies itself as 'SGM581' rather than 'SEN515' in authentication logs. | Correct &PRGNM to 'SEN515' in a future source correction. |
| M-002 | No audit fields exist on the enrolment age group table. | Add created/updated date, time, and user fields to match the pattern used by other age group tables. |
| M-003 | The delete function is commented out but the code is still present. | Either formally remove the delete code or reinstate and test it as a supported function. |

---

*End of Enrolment Age Group Table Maintenance Business Rules Wiki*
*Generated: December 2026*
