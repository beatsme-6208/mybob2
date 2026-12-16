# Business Rules Wiki: Printing Of Students IU Check List

**Module:** Printing Of Students IU Check List
**Primary Program:** SST926 (CL: SST926CL)
**Menu Option S No:** 47
**Green-screen title:** `Printing Of Students IU Check List` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to print an IU Check List for a specific Student IU Transaction record. The user enters a Student IU Transaction Number directly or searches for it using Cmd 02. The screen displays detailed information about the transaction including IU details, course store, expense code, batch creator, creation date, and batch status. The user confirms the print request using Cmd 07 (Accept Print), which calls SST927 to perform the check list printing. The user can also view the student list for the transaction using Cmd 03.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Printing Of Students IU Check List`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Student IU Trx# | Input | 8-digit Student IU Transaction number |
| Course IU# | Output | 9-digit Course IU number |
| IU Description | Output | 40-character description |
| IU For Course | Output | 8-character course unit code |
| Expense Code | Output | 2-character expense code |
| Course Store | Output | 3-digit store number and short name |
| Expense Store | Output | 3-digit store number and store name |
| Course IU Start/End | Output | Date range for the IU |
| No. Of Students | Output | Total student count in the batch |
| Batch Created By | Output | User ID and name of the batch creator |
| Created Date | Output | Date the batch was created |
| Batch Status | Output | Status code and description |

Command keys:
- **Cmd 01** = Return
- **Cmd 02** = Search Student IU Trx# (look up transaction)
- **Cmd 03** = View Student List
- **Cmd 07** = Accept Print (submit print job via SST927)

---

## 4. Business Rules

### BR-SST926-001: Transaction Lookup
The user enters a Student IU Transaction Number. The system retrieves and displays all associated batch header details including IU information, store, expense code, batch creator, and status.

### BR-SST926-002: Search for Transaction (Cmd 02)
Pressing Cmd 02 opens a search screen to look up an existing Student IU Transaction Number without having to know it in advance.

### BR-SST926-003: Accept Print (Cmd 07)
On Cmd 07, the system calls SST927 passing the transaction number. SST927 produces the Student IU Check List report.

### BR-SST926-004: View Student List (Cmd 03)
Pressing Cmd 03 displays the list of students associated with the transaction for review before printing.

### BR-SST926-005: Batch Status Validation
Only transactions in an appropriate status (e.g. not already processed or completed) should be eligible for check list printing. The batch status is displayed for the user's reference.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Student IU Transaction Header | The transaction record whose details are displayed |
| Course IU Header | Provides IU description and date range |
| Course Unit Master | Provides course unit description |
| School Store Table | Provides store short name |
| Expense Store Table | Provides expense store name |
| Education User Profile | Provides batch creator name |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST927 | Print IU Check List (called on Cmd 07) | Not staged (assumed available at runtime) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 10/04/2012 | TEECH | Created SST926 and SST926CL |
