# Business Rules Wiki: Course Product IU Maintenance

**Module:** Course Product IU Maintenance
**Primary Program:** SGM672 (CL: SGM672CL)
**Menu Option S No:** 41
**Green-screen title:** `Course Product IU Maintenance` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised Education (EDU) users to create and maintain Course Product Internal Use (IU) records. An IU defines a set of physical items (SKUs) required for a specific course unit over a defined date range. The maintenance screen supports entry of a new Course IU Number (via system-generated sequence), retrieval of an existing IU record by number, and update of IU header attributes. It also provides navigation to the Course IU Search screen (SGM674) to look up an existing IU number.

---

## 2. Access Control

- Authentication is performed by the **GETUSR** utility.
- Required user group: **EDU** (Education users).
- Minimum access level: **C**.
- If the user does not meet the minimum level, the session terminates without displaying the maintenance screen.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Course Product IU Maintenance`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Course IU Number | Input/Output | 9-digit numeric IU identifier. Left blank to create a new IU; enter an existing number to retrieve. |
| IU Description | Output | 40-character description of the IU (displayed after retrieval). |
| System Date | Output | Current system date shown at top-right. |

Command keys available:
- **Cmd 01** = Return (exit without saving)
- **Cmd 03** = Course IU Search (navigate to SGM674 search screen)
- **Cmd 07** = Accept (save / confirm record)
- **Cmd 09** = New Course IU# (generate a new IU number)

---

## 4. Business Rules

### BR-SGM672-001: New IU Creation
When the user presses Cmd 09, the system generates a new Course IU number using an internal sequence counter. The new number is displayed in the Course IU Number field for subsequent data entry.

### BR-SGM672-002: Existing IU Retrieval
When the user enters a Course IU Number and presses Enter, the system looks up the IU header record. If found, the IU Description is displayed. If not found, an error is shown.

### BR-SGM672-003: IU Header Fields
An IU header record contains at minimum: IU Number, Course Unit code, IU Description, SKU Option (A = all / O = one), Expense Code, Expense Store, Start Date, End Date, and Status.

### BR-SGM672-004: Date Validation
The IU Start Date and End Date are validated for correct format. Invalid dates produce an inline error message.

### BR-SGM672-005: Status Codes
IU Status values are looked up from the SIUSTS table. Only valid status codes are accepted. The status description is displayed alongside the code.

### BR-SGM672-006: SKU Option
The SKU Option field determines whether the IU applies to all SKUs in the course (A) or only one specific SKU (O). The option description is looked up from the SIUSOP table.

### BR-SGM672-007: Accept (Cmd 07)
On Cmd 07, all header fields are validated. If valid, the IU header record is written or updated in the Course IU Header file (SGMIUH). A confirmation message is displayed on success.

### BR-SGM672-008: Course IU Search Navigation
Pressing Cmd 03 suspends the maintenance screen and launches the Course IU Search module (SGM674), allowing the user to look up and return an IU number.

### BR-SGM672-009: User Identity
The IBM i user profile is retrieved via the program status data structure (USERID field) and used to stamp the Created By and Updated By fields on the IU header record.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU master record being created or maintained |
| Course Unit Master | Looked up to validate and display the course unit description |
| User Profile (Education) | Provides the creating/updating user identity |
| IU Status Table | Provides status code descriptions |
| SKU Option Table | Provides SKU option (A/O) descriptions |
| Expense Code Table | Validates the expense code |
| Store Table | Looks up the store name for the expense store |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| GETUSR | Authentication utility | Available (CTLSRC) |
| SGM674 | Course IU Search | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |
| TBLSTU | Expense code table file | Available (SCSRC) |
| TBLSTR | Store table file | Available (SCSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 04/04/2012 | TAYLH | Created SGM672 and SGM672CL |
