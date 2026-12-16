# Reason Table Maintenance
## Business Rules Wiki

**Document Version:** 2.0 (Business View)
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM503 -- Reason Table Maintenance
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. Reason Code Partition Rules
5. Record Lifecycle
6. SIDVRS Synchronisation Rules
7. Delete Rules
8. Data Entities Used
9. Business Validation Rules
10. Error Messages
11. External Interfaces
12. Known Business Constraints

---

## 1. Overview

The Reason Table Maintenance screen allows school staff to maintain the shared reference codes used by multiple business processes -- including student adjustments, waivers, warnings, programme warnings, and invoice voids. The table is partitioned by field name, with each partition having its own numeric range and business rules.

**Screen title:** Reason Table Maintenance
**Green-screen title:** 'Reason Table Maintenance' (DDS record format: SCRN1 and SCRN2)

---

## 2. User Access and Security

### BR-001: School User Authentication Required

**Rule:** Only school users with access level 1 or higher may open the Reason Table Maintenance screen.

**Business Impact:**
- Pass: Screen opens.
- Fail: Screen does not open; user is returned to the menu.

**Related Stories:** US-001

---

### BR-002: Access Level Controls Maintenance Rights

**Rule:** Users whose access level is below the special level parameter are placed in read-only mode. They can view and search reason codes but cannot add, change, or delete any record.

**Business Impact:**
- Pass (sufficient level): Full maintenance access.
- Pass (below level): View-only; Cmd07 Accept and Cmd24 Delete are blocked.

**Related Stories:** US-001

---

## 3. Screen Navigation

### BR-003: Cmd01 Closes the Screen

**Rule:** Pressing Cmd01 on the navigation screen (DDS record format: SCRN1) closes the screen and returns to the menu.

**Business Impact:**
- Pass: Returns to menu.

**Related Stories:** US-002

---

### BR-004: Roll Keys Navigate the Reason Table

**Rule:** Roll Up and Roll Down keys scroll forward and backward through the reason table records.

**Business Impact:**
- Pass: Next or previous reason code record is displayed.

**Related Stories:** US-002

---

### BR-005: Cmd03 Opens Search Popup

**Rule:** Pressing Cmd03 opens a reason code search popup. Selecting a record returns the field name and reason code to the navigation screen.

**Business Impact:**
- Pass: Selected reason code is populated.
- Fail: If user exits without selecting, screen is unchanged.

**Related Stories:** US-002

---

### BR-006: Cmd05 Submits Batch Print

**Rule:** Pressing Cmd05 submits a background print job for the full reason table.

**Business Impact:**
- Pass: Print job is queued.

**Related Stories:** US-002

---

## 4. Reason Code Partition Rules

### BR-007: SIDVRS Partition Cannot Be Maintained Manually

**Rule:** A user may not enter 'SIDVRS' as the field name to add, modify, or delete reason codes manually. SIDVRS records are managed only by the automatic synchronisation process.

**Business Impact:**
- Pass: Normal field names are accepted.
- Fail: Error shown -- "Not allow to enter new reason code for SIDVRS"

**Related Stories:** US-003

---

### BR-008: SMTRSN Partition Range Is 1 to 49

**Rule:** When the field name is SMTRSN (music teacher reason codes), the reason code must be between 1 and 49 inclusive.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Error shown indicating the code is out of range.

**Related Stories:** US-003

---

### BR-009: SSAJRC Partition Range Is 50 to 99

**Rule:** When the field name is SSAJRC (student adjustment reason codes), the reason code must be between 50 and 99 inclusive.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Range error.

**Related Stories:** US-003

---

### BR-010: SWFRSN Partition Range Is 100 to 199

**Rule:** When the field name is SWFRSN (waiver reason codes), the reason code must be between 100 and 199 inclusive.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Range error.

**Related Stories:** US-003

---

### BR-011: SWARSN Partition Range Is 201 to 299

**Rule:** When the field name is SWARSN (warning reason codes), the reason code must be between 201 and 299 inclusive. Code 200 was removed from the permitted range in June 2007.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Range error.

**Related Stories:** US-003

---

### BR-012: SPGWRS Partition Range Is 401 to 599

**Rule:** When the field name is SPGWRS (programme warning reason codes), the reason code must be between 401 and 599 inclusive. Code 400 is reserved for data conversion and cannot be added or deleted.

**Business Impact:**
- Pass: Code is accepted.
- Fail: Range error.

**Related Stories:** US-003

---

## 5. Record Lifecycle

### BR-013: Placeholder Record Created Before Detail Screen

**Rule:** When a new field name and reason code combination is accepted on the navigation screen, a placeholder record is immediately created before the detail entry screen (DDS record format: SCRN2) is shown. If the user cancels on the detail screen, the placeholder is deleted.

**Business Impact:**
- Pass: Normal save -- placeholder is updated with description and flag.
- Cancel: Placeholder is deleted.

**Related Stories:** US-004

---

### BR-014: Description Is Mandatory

**Rule:** The description field on the detail screen must not be blank.

**Business Impact:**
- Pass: Record is saved.
- Fail: Error -- "Description must be entered."

**Related Stories:** US-004

---

### BR-015: Only One Default Per Field Name

**Rule:** At most one reason code per field name can have the default flag set to 'Y'. If a default already exists, a new record cannot be saved with 'Y' in the default flag.

**Business Impact:**
- Pass: Record is saved.
- Fail: Error -- "A Default Value for this reason already exists."

**Related Stories:** US-004

---

### BR-016: Protected Flag Cannot Be Changed

**Rule:** Reason codes with a 'P' (protected) flag in the system cannot be changed by any user. These are system-managed records.

**Business Impact:**
- Pass: Normal records are editable.
- Fail: Protected records are shown but cannot be modified.

**Related Stories:** US-004

---

### BR-017: Audit Trail on Every Save

**Rule:** Every reason table record creation and update records the date, time, and user.

**Business Impact:**
- Pass: Audit trail is maintained.

**Related Stories:** US-004

---

## 6. SIDVRS Synchronisation Rules

### BR-018: Saving a Source Partition Mirrors to SIDVRS

**Rule:** When a reason code is saved for SMTRSN, SSAJRC, SWFRSN, SWARSN, or SPGWRS, the same code and description are automatically mirrored to the SIDVRS partition.

**Detail:** If a SIDVRS record for that code already exists, it is updated. If not, a new SIDVRS record is created. This keeps invoice void reason codes aligned with the source partitions.

**Business Impact:**
- Pass: SIDVRS stays in sync automatically.

**Related Stories:** US-004

---

### BR-019: SIDVRS Records Cannot Be Created Manually (since June 2012)

**Rule:** Since June 2012, no new SIDVRS records may be added manually. They can only be created via the automatic synchronisation when saving a source partition record.

**Business Impact:**
- Pass: Sync creates SIDVRS records.
- Fail: Manual SIDVRS entry is blocked.

**Related Stories:** US-003

---

## 7. Delete Rules

### BR-020: Cmd24 Deletes a Reason Code

**Rule:** Pressing Cmd24 on the detail screen deletes the reason code. This is only available for existing records to users with sufficient access level. Note: since August 2022, the Cmd24 label is no longer shown on the screen, but the function key is still operational.

**Business Impact:**
- Pass: Record is deleted.
- Fail: N/A -- command is hidden from view but still functional.

**Related Stories:** US-005

---

### BR-021: Cannot Delete SPGWRS Code 400

**Rule:** Reason code 400 in the SPGWRS partition is reserved for data conversion and cannot be deleted.

**Business Impact:**
- Pass: Normal codes can be deleted.
- Fail: Error -- "Records exist for this Table Field, cannot delete."

**Related Stories:** US-005

---

## 8. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| Reason Table | Partitioned shared reference table: reason codes and descriptions per field name | Read, Write, Update, Delete |
| School User Access Level | Determines whether the current user has maintenance rights | Read |
| System Configuration | Provides school name and screen identifier | Read |

---

## 9. Business Validation Rules

| # | Input | Rule | Outcome on Fail |
|---|---|---|---|
| V-001 | Field Name = SIDVRS | Blocked | "Not allow to enter new reason code for SIDVRS" |
| V-002 | Reason Code (SMTRSN) | Must be 1-49 | Range error |
| V-003 | Reason Code (SSAJRC) | Must be 50-99 | Range error |
| V-004 | Reason Code (SWFRSN) | Must be 100-199 | Range error |
| V-005 | Reason Code (SWARSN) | Must be 201-299 | Range error |
| V-006 | Reason Code (SPGWRS) | Must be 401-599 | Range error |
| V-007 | Description | Must not be blank | "Description must be entered." |
| V-008 | Default Flag = Y | Only one per field name | "A Default Value for this reason already exists." |

---

## 10. Error Messages

| # | Message Text (Verbatim from Source) |
|---|---|
| 1 | Not allow to enter new reason code for SIDVRS |
| 2 | Description must be entered. |
| 3 | A Default Value for this reason already exists. |
| 4 | Records exist for this Table Field, cannot delete. |

---

## 11. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School User Authentication | At screen entry | Verifies user and returns access level |
| Reason Code Search Popup | Cmd03 | Interactive search to locate a reason code |
| Batch Print | Cmd05 | Background print of all reason table records |
| Record Lock Handler | When record is locked | Presents wait-or-cancel dialog |
| System Date Utilities | At startup | Retrieve current date in various formats |

---

## 12. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | Six fixed partitions only | The system supports six predefined field name partitions. New field names cannot be added without source code changes. |
| C-002 | Cmd24 label removed but function active | Since August 2022 the delete key label is hidden, but the function is still operational if the user knows the keystroke. This creates a discoverability risk. |
| C-003 | SIDVRS delete sync incomplete | Deleting a source partition record sets a sync indicator but does not automatically delete the corresponding SIDVRS record. SIDVRS may contain orphaned codes after source partition deletions. |

---

*End of Reason Table Maintenance Business Rules Wiki*
*Generated: December 2026*
