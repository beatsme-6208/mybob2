# Business Rules Wiki: Student Course Product IU Generation

**Module:** Student Course Product IU Generation
**Primary Program:** SST920 (CL: SST920CL)
**Menu Option S No:** 46
**Green-screen title:** `List Of Students Course Product IU` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to view and manage Student IU Batch records. For a given school store, it displays a list of existing student IU batches with their associated batch number, course unit code, expense code, IU number, creation date, student count, and processing status. The user can select an existing batch for further processing, or create a new batch by pressing Cmd 09. The selected batch reference is passed to the next step in the IU workflow (SST921CL / SST921).

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `List Of Students Course Product IU`, DDS record format: SCRN1)**

Subfile control screen displaying up to 12 student IU batch records per page.

| Field | Type | Description |
|---|---|---|
| Store | Input | 3-digit school store number to filter the list |
| Store Name | Output | Short name of the school store |

Subfile columns (SCRN2):
- Selection field (X = select batch)
- Batch Number (8-digit)
- Course Unit code (8 characters)
- Expense Code (2 characters)
- IU Number (9-digit)
- Creation Date
- Number of Students (5-digit count)
- Record Status (1 character)

Command keys:
- **Cmd 01** = Return
- **Cmd 02** = Search (filter/refresh list)
- **Cmd 06** = (function not documented in source)
- **Cmd 07** = Accept
- **Cmd 09** = Add New Batch
- **Roll keys** = Page through list

---

## 4. Business Rules

### BR-SST920-001: Filter by Store
The user enters a school store number to restrict the displayed batches to that store.

### BR-SST920-002: Batch Selection
The user enters X next to a batch row to select it. The selected batch number is passed to SST921CL for further processing.

### BR-SST920-003: Add New Batch (Cmd 09)
Pressing Cmd 09 allows the user to create a new student IU batch for the selected store. This invokes SST921CL.

### BR-SST920-004: Accept (Cmd 07)
Pressing Cmd 07 confirms the selected batch and passes the batch number and store reference to the next processing step via SST921CL.

### BR-SST920-005: Batch Status Display
Each batch displays its current processing status (e.g. open, submitted, processed). Protected rows (indicator 18) cannot be selected.

### BR-SST920-006: Student Count
The student count column reflects the number of students currently enrolled in the IU batch, used to gauge batch size before processing.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch records displayed in the subfile |
| School Store Table | Provides the store name for display |
| Course Unit Master | Looked up for course unit description |
| Course IU Header | The IU definition associated with the batch |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST921CL | Student IU Batch detail / new batch program | Available (SCSRC) |
| SST921 | Student IU batch detail RPG | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 11/04/2012 | TEECH | Created SST920 and SST920CL |
