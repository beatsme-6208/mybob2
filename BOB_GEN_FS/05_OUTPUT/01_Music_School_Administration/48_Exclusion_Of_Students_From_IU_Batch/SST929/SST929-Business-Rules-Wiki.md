# Business Rules Wiki: Exclusion Of Students From IU Batch

**Module:** Exclusion Of Students From IU Batch
**Primary Program:** SST929 (CL: SST929CL)
**Menu Option S No:** 48
**Green-screen title:** `Exclusion Of Students From IU Batch` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to remove (exclude) students from an existing Student IU Batch. The user enters or searches for a Student IU Batch number. The screen displays full batch header details including the associated IU, course unit, expense code, store, batch creator, creation date, and batch status. The user confirms the exclusion action using Cmd 07 (Accept), which calls SST928 to perform the student removal.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Exclusion Of Students From IU Batch`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Student IU Batch | Input | 8-digit Student IU Batch number |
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
- **Cmd 02** = Search Student IU Batch (look up batch number)
- **Cmd 03** = View Student List
- **Cmd 07** = Accept (proceed with exclusion via SST928)

---

## 4. Business Rules

### BR-SST929-001: Batch Lookup
The user enters a Student IU Batch number. The system retrieves and displays all batch header details.

### BR-SST929-002: Search for Batch (Cmd 02)
Pressing Cmd 02 opens a search screen to look up an existing batch number.

### BR-SST929-003: View Student List (Cmd 03)
Pressing Cmd 03 displays the list of students in the batch for review before exclusion.

### BR-SST929-004: Confirm Exclusion (Cmd 07)
On Cmd 07, the system calls SST928 passing the institution number and transaction number to perform the student exclusion.

### BR-SST929-005: Batch Status Constraint
Exclusion should only be performed on batches in a valid pre-processing state. The batch status is displayed for the user's reference before confirming.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch record whose students are to be excluded |
| Course IU Header | Provides IU description and date range |
| Course Unit Master | Provides course unit description |
| School Store Table | Provides store short name |
| Education User Profile | Provides batch creator name |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST928 | Perform student exclusion from batch | Not staged (assumed available at runtime) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 12/04/2012 | TEECH | Created SST929 and SST929CL |
