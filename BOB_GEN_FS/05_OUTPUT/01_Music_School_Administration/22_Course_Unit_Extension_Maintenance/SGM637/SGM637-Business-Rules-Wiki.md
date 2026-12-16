# Course Unit Extension Maintenance
## Business Rules Wiki

**Primary Program:** SGM637  
**Menu Description:** Course Unit Extension Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose and Scope

Course Unit Extension Maintenance allows school staff to manage the extension records associated with each course unit. Extension records define the booking codes and SKU numbers (stock-keeping unit references) assigned to a course unit by month, along with a flag controlling enrollment report printing. This information supports booking and resource management functions downstream.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Course Unit Extension Maintenance | SCRN1 | Course unit short name entry |
| SCRN2 | Course Unit Extension Maintenance | SCRN2 | Extension record subfile control |
| SCRN3 | (subfile rows) | SCRN3 | Individual extension row: month, booking code, SKU |

**Available Actions on SCRN1:**
- Cmd01: Return to menu
- Cmd02: Search for a course unit extension by short name
- Cmd03: Search for a course unit
- Cmd07: Accept to open the extension subfile for the entered unit
- Roll keys: Navigate through course units

**Available Actions on the Extension Subfile (SCRN2):**
- Cmd01: Return to SCRN1
- Cmd02: Search for a booking code (opens code selection popup)
- Cmd03: Search for a SKU number (opens inventory item popup)
- Cmd07: Accept (validate and save all extension rows)

---

## 3. Access Control

| Item | Value |
|---|---|
| Authentication | None in controller |
| Access method | Relies on IBM i menu authority or calling program context |

This module does not enforce school user authentication. It is typically accessed after authentication has been completed via Course Unit Maintenance.

---

## 4. Business Rules

### BR-001: Course unit must exist before extension records can be managed

**Rule:** The course unit short name entered on the first screen must correspond to an existing course unit.

**Business Impact:**
- Pass: The extension subfile is opened for that unit.
- Fail: The error 'Course unit not found' is shown.

**Related Stories:** US-001

---

### BR-002: Month number is required when a booking code is supplied

**Rule:** If a booking code is entered in an extension row, the month number field must also be filled in. The month number must be between 1 and 40.

**Business Impact:**
- Pass: The row is accepted.
- Fail: 'Month number required when booking code is provided' or 'Month number cannot exceed 40' is shown.

**Related Stories:** US-002

---

### BR-003: Booking code is required when a month number is supplied

**Rule:** If a month number is entered, a booking code must also be provided.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Booking code required when month is provided' is shown.

**Related Stories:** US-002

---

### BR-004: Booking code must be a valid code

**Rule:** The booking code entered in each row must be a recognised code from the booking code reference table. Entering '?' in the booking code field opens an interactive selection popup showing all valid codes.

**Business Impact:**
- Pass: The booking code description is shown next to the code.
- Fail: 'Booking code invalid' is shown for that row.

**Related Stories:** US-002

---

### BR-005: SKU number must correspond to an existing inventory item

**Rule:** If a SKU number is entered, it must exist in the inventory master. A search popup is available via Cmd03 on the subfile screen.

**Business Impact:**
- Pass: The item description is shown next to the SKU.
- Fail: 'SKU number not found in inventory' is shown.

**Related Stories:** US-002

---

### BR-006: Duplicate booking codes for the same month and unit are not allowed

**Rule:** No two rows in the extension list may use the same combination of month number and booking code for the same course unit.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Duplicate booking code for this month and unit' is shown.

**Related Stories:** US-002

---

### BR-007: Saving replaces all existing extension records for the unit

**Rule:** When the user accepts the subfile, the system deletes all existing extension records for that course unit and re-writes the records currently shown in the subfile. This is a full-replace operation.

**Detail:** Empty rows (no month, no booking code) are skipped and not written.

**Business Impact:**
- Pass: The extension records are updated to match the subfile content.
- Fail: N/A (operation rolls back if validation fails before the delete step).

**Related Stories:** US-003

---

### BR-008: Called automatically after creating a new course unit

**Rule:** When Course Unit Maintenance creates a new course unit, Course Unit Extension Maintenance is automatically opened for that unit so the user can immediately set up extension records.

**Business Impact:**
- Pass: The extension subfile is shown for the newly created unit.
- Fail: N/A (the calling program controls this flow).

**Related Stories:** US-004

---

## 5. Process Flow

1. The user opens Course Unit Extension Maintenance from the menu (or is redirected from Course Unit Maintenance).
2. On the first screen, the user enters or searches for the course unit short name and presses Cmd07.
3. The extension subfile is shown with any existing extension rows pre-loaded.
4. The user adds, edits, or removes rows (month, booking code, SKU, report flag).
5. When ready, the user presses Cmd07 to accept. The system validates each row in sequence.
6. If all rows are valid, the existing extension records are deleted and the new rows are written.
7. The user is returned to the first screen.

---

## 6. Validation Summary

| Screen | Field | Condition | Error Shown |
|---|---|---|---|
| SCRN1 | Course unit name | Blank | Name required |
| SCRN1 | Course unit name | Not found | Unit not found |
| Subfile row | Month number | > 40 | Month number cannot exceed 40 |
| Subfile row | Month number | Missing when booking code present | Month required |
| Subfile row | Booking code | Missing when month present | Booking code required |
| Subfile row | Booking code | Not in reference table | Booking code invalid |
| Subfile row | SKU number | Not in inventory | SKU not found |
| Subfile row | Month + booking code | Duplicate combination | Duplicate not allowed |

---

## 7. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Course Unit Extension | Records the monthly booking codes and SKU numbers for a course unit | Course unit number, month, booking code, SKU, report flag |
| Course Unit | The parent course unit | Unit number, short name, description |
| Booking Code Reference | Valid booking codes from the reference table | Code, description |
| Inventory Item | Referenced by SKU number | SKU number, description, status |

---

## 8. Integration Points

| System | Interaction |
|---|---|
| Course Unit Maintenance | Automatically calls this module after a new course unit is created |
| Booking code reference table | Validates booking codes via interactive popup (TBLF03) |
| Inventory system | Validates SKU numbers; uses inventory search popup (INV002) |
| Course Unit Extension Enquiry | SGM638 provides read-only search of extension records |

---

## 9. Modernisation Notes

- The full-replace save pattern (delete all then re-insert) means a job crash between the delete and re-insert steps leaves no extension records. No transaction boundary or rollback is implemented.
- INV002 (inventory search) is a cross-system dependency whose source was not found in BIBASSRC. This represents a migration risk.
- The enrollment report flag (FORRPT) was added in January 2011 and is a single-character field with no validation - any character is accepted.
