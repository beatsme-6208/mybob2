# School Operation Hours Maintenance
## Business Rules Wiki

**Document Version:** 2.0 (Business View)
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM607 -- School Operation Hours Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. School and Date Entry Rules
5. Opening and Closing Hour Code Rules
6. End Date Rules
7. Record Lifecycle
8. Data Entities Used
9. Business Validation Rules
10. Error Messages
11. External Interfaces
12. Known Business Constraints

---

## 1. Overview

The School Operation Hours Maintenance screen allows staff to record which opening and closing hour schedules apply to a school for a given effective period. Each record links a school to an opening hour schedule code and a closing hour schedule code, effective from a start date, with an optional end date.

**Screen title:** School Operation Hours Maintenance
**Green-screen title:** 'School Operation Maintenance' (DDS record format: SCRN1 and SCRN2)

---

## 2. User Access and Security

### BR-001: No Application-Level Authentication

**Rule:** This screen does not require a separate login or access level check. Any IBM i user with access to the menu option may use the screen.

**Detail:** Unlike most other School Administration screens, there is no school user authentication check at the application level. Access is controlled purely by IBM i menu and job authority.

**Business Impact:**
- Pass: Screen opens for any authorised IBM i user.
- Fail: N/A at application level; IBM i job authority would prevent access if not set up correctly.

**Related Stories:** US-001

---

## 3. Screen Navigation

### BR-002: Cmd01 Closes the Screen

**Rule:** Pressing Cmd01 on the School Operation Hours screen (DDS record format: SCRN1) closes the screen and returns to the menu.

**Business Impact:**
- Pass: Returns to menu without any change.

**Related Stories:** US-002

---

### BR-003: Cmd02 Opens School Search Popup

**Rule:** Pressing Cmd02 opens a school search popup that allows the user to find and select a school by number.

**Business Impact:**
- Pass: Selected school number is populated in the entry field.
- Fail: If user exits without selecting, the screen is unchanged.

**Related Stories:** US-002

---

### BR-004: Roll Keys Navigate School Operation Records

**Rule:** The Roll Up and Roll Down keys scroll forward and backward through all school operation hour records. When the end of the list is reached on Roll Up, it wraps back to the first record. When the beginning is reached on Roll Down, it wraps to the last record.

**Business Impact:**
- Pass: Next or previous record is displayed.

**Related Stories:** US-002

---

### BR-005: Cmd05 Submits Batch Print

**Rule:** Pressing Cmd05 submits a background print job for the school operation hour records.

**Business Impact:**
- Pass: Print job is queued.

**Related Stories:** US-002

---

## 4. School and Date Entry Rules

### BR-006: School Number Is Mandatory

**Rule:** The school number field must not be zero before the detail entry screen is opened.

**Business Impact:**
- Pass: School validation proceeds.
- Fail: Error shown -- "School code must be entered."

**Related Stories:** US-003

---

### BR-007: School Number Must Exist in the System

**Rule:** The entered school number must correspond to a known school in the school reference table.

**Business Impact:**
- Pass: School is confirmed; date validation proceeds.
- Fail: Error shown -- "School code is not valid."

**Related Stories:** US-003

---

### BR-008: Start Date Is Mandatory

**Rule:** A start date must be entered in the format DD/MM/YYYY before the detail entry screen is opened.

**Business Impact:**
- Pass: Date format validation proceeds.
- Fail: Error shown -- "Start date must be entered."

**Related Stories:** US-003

---

### BR-009: Start Date Must Be a Valid Calendar Date

**Rule:** The start date must be a valid calendar date in DDMMYYYY format. For example, 31/02/2024 would be rejected as February never has 31 days.

**Business Impact:**
- Pass: Date range validation proceeds.
- Fail: Error shown -- "Start date is invalid."

**Related Stories:** US-003

---

### BR-010: Start Date Year Must Be Within System Range

**Rule:** The year component of the start date must fall within the system-permitted year range.

**Business Impact:**
- Pass: Date conversion proceeds.
- Fail: A system-generated error message is shown describing the year range restriction.

**Related Stories:** US-003

---

## 5. Opening and Closing Hour Code Rules

### BR-011: Opening Hour Code Must Not Be Blank

**Rule:** An opening hour schedule code must be entered on the detail entry screen (DDS record format: SCRN2) before the record can be saved.

**Business Impact:**
- Pass: Code is validated against the opening hour schedule catalogue.
- Fail: Error shown -- "Opening hour code is not valid."

**Related Stories:** US-004

---

### BR-012: Opening Hour Code Must Exist in the Catalogue

**Rule:** The opening hour code entered must correspond to an existing opening hour schedule in the system.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Error shown -- "Opening hour code is not valid."

**Related Stories:** US-004

---

### BR-013: Closing Hour Code Must Not Be Blank

**Rule:** A closing hour schedule code must be entered on the detail entry screen before the record can be saved.

**Business Impact:**
- Pass: Code is validated against the closing hour catalogue.
- Fail: Error shown -- "Closing hour code is not valid."

**Related Stories:** US-004

---

### BR-014: Closing Hour Code Must Exist in the Catalogue

**Rule:** The closing hour code entered must correspond to an existing closing hour schedule in the system.

**Business Impact:**
- Pass: Code is accepted and the record is ready to save.
- Fail: Error shown -- "Closing hour code is not valid."

**Related Stories:** US-004

---

## 6. End Date Rules

### BR-015: End Date Is Optional

**Rule:** The end date field on the detail entry screen may be left blank (zero). If left blank, the operation hour schedule is considered open-ended with no defined expiry.

**Business Impact:**
- Pass: Record is saved with no end date.
- Fail: N/A -- blank is a valid value.

**Related Stories:** US-004

---

### BR-016: End Date Must Be a Valid Calendar Date (If Provided)

**Rule:** If an end date is entered, it must be a valid calendar date in DDMMYYYY format.

**Business Impact:**
- Pass: Date range validation proceeds.
- Fail: Error shown -- "End date is invalid."

**Related Stories:** US-004

---

### BR-017: End Date Year Must Be Within System Range (If Provided)

**Rule:** If an end date is entered, its year component must fall within the system-permitted range.

**Business Impact:**
- Pass: Comparison to start date proceeds.
- Fail: A system-generated error message is shown.

**Related Stories:** US-004

---

### BR-018: End Date Must Be On or After Start Date

**Rule:** If an end date is provided, it must be on or after the start date of the same record.

**Business Impact:**
- Pass: Record is ready to save.
- Fail: Error shown -- "End date must be >= start date."

**Related Stories:** US-004

---

## 7. Record Lifecycle

### BR-019: Placeholder Record Created Before Detail Screen

**Rule:** When a new school and start date combination is accepted on the navigation screen, the system immediately creates a placeholder record before showing the detail entry screen. If the user cancels on the detail screen, the placeholder is deleted.

**Detail:** An abnormal job termination (such as a session disconnection) may leave a placeholder record in the system. This would need to be manually removed.

**Business Impact:**
- Pass: Normal save -- placeholder is updated with the opening/closing codes and end date.
- Cancel: Placeholder is deleted; no record remains.

**Related Stories:** US-003, US-004

---

### BR-020: Cmd01 on Detail Screen Deletes Placeholder (New Records)

**Rule:** When the user presses Cmd01 on the detail entry screen (DDS record format: SCRN2) while adding a new record, the placeholder record is deleted and the screen returns to the navigation screen with the fields reset.

**Business Impact:**
- Pass: Placeholder removed; navigation screen shown clean.

**Related Stories:** US-004

---

### BR-021: Cmd24 Deletes Existing Record (Existing Records Only)

**Rule:** Pressing Cmd24 on the detail entry screen permanently deletes the current school operation hour record. This command is only available for existing records; it is hidden when creating a new record.

**Business Impact:**
- Pass: Record is permanently deleted; navigation screen is shown.
- Fail: N/A -- command is hidden on new records.

**Related Stories:** US-005

---

### BR-022: Record Lock Handling

**Rule:** If another user is editing the same school operation hour record, the system shows a warning before displaying the detail entry screen. The user may choose to cancel or wait and retry.

**Business Impact:**
- Cancel: User returns to the navigation screen.
- Retry: System attempts to access the record again.

**Related Stories:** US-003

---

### BR-023: Audit Trail on Every Save

**Rule:** Every record creation and update records the date, time, and user number of the action.

**Business Impact:**
- Pass: Audit trail is maintained for all additions and updates.

**Related Stories:** US-004

---

## 8. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| School Operation Hour Master | Records effective opening and closing schedules per school per date | Read, Write, Update, Delete |
| Opening Hours Schedule | Catalogue of valid opening hour schedule codes | Read (validation) |
| Closing Hours Schedule | Catalogue of valid closing hour schedule codes | Read (validation) |
| School Reference | Catalogue of valid school codes | Read (validation) |
| System Configuration | Provides school name and screen identifier | Read |

---

## 9. Business Validation Rules

| # | Input | Rule | Outcome on Fail |
|---|---|---|---|
| V-001 | School Number | Must not be zero | "School code must be entered." |
| V-002 | School Number | Must exist in school reference | "School code is not valid." |
| V-003 | Start Date | Must not be zero | "Start date must be entered." |
| V-004 | Start Date | Must be a valid DDMMYYYY date | "Start date is invalid." |
| V-005 | Start Date | Year must be within system range | System error message |
| V-006 | Opening Hour Code | Must not be blank | "Opening hour code is not valid." |
| V-007 | Opening Hour Code | Must exist in catalogue | "Opening hour code is not valid." |
| V-008 | Closing Hour Code | Must not be blank | "Closing hour code is not valid." |
| V-009 | Closing Hour Code | Must exist in catalogue | "Closing hour code is not valid." |
| V-010 | End Date (if provided) | Must be a valid DDMMYYYY date | "End date is invalid." |
| V-011 | End Date (if provided) | Year must be within system range | System error message |
| V-012 | End Date (if provided) | Must be >= start date | "End date must be >= start date." |

---

## 10. Error Messages

| # | Message Text (Verbatim from Source) |
|---|---|
| 1 | School code must be entered. |
| 2 | School code is not valid. |
| 3 | Start date must be entered. |
| 4 | Start date is invalid. |
| 5 | Opening hour code is not valid. |
| 6 | Closing hour code is not valid. |
| 7 | End date is invalid. |
| 8 | End date must be >= start date. |

---

## 11. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School Search Popup | Cmd02 on navigation screen | Interactive search to select a school number |
| Opening Hour Search Popup | Cmd02 on detail screen | Interactive search to select an opening hour schedule code |
| Closing Hour Search Popup | Cmd03 on detail screen | Interactive search to select a closing hour schedule code |
| Batch Print | Cmd05 | Background print of operation hour records |
| Date Format Validation | On date entry | Validates that the entered date is a real calendar date |
| Date Range Validation | On date entry | Validates that the year is within the system-permitted range |
| Date Conversion | On date acceptance | Converts DDMMYYYY input to internal storage format |
| Record Lock Handler | When record is locked | Presents wait-or-cancel dialog |

---

## 12. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | No authentication by school | Any authorised IBM i user can maintain operation hours for any school. There is no restriction by school number at the application level. |
| C-002 | Overlapping effective periods | The system does not prevent two records for the same school with overlapping effective date ranges. It is the user's responsibility to maintain non-overlapping periods. |
| C-003 | Placeholder record orphan risk | An abnormal session disconnection during the create flow may leave a placeholder record. Manual cleanup is required. |

---

*End of School Operation Hours Maintenance Business Rules Wiki*
*Generated: December 2026*
