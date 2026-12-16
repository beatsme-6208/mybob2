# Business Rules Wiki: Process Student Course Product IU

**Module:** Process Student Course Product IU
**Primary Program:** SST923 (CL: SST923CL)
**Menu Option S No:** 49
**Green-screen title:** `Process Student Course Product IU` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to trigger the processing of a Student IU Batch. The user enters or searches for a Student IU Batch number and reviews full batch details before confirming processing. The screen carries a prominent warning that confirming this process will cut stock and cannot be reversed. On confirmation (Cmd 07), the system calls SST917 to print the processed detail listing and DEL554CL to perform stock deduction. The module also allows the user to view the student records in the batch (Cmd 04) and view the course IU SKU items (Cmd 05) before confirming.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Process Student Course Product IU`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Student IU Batch# | Input | 8-digit Student IU Batch number |
| School Store# | Output | 3-digit store number and store name |
| Course Unit Code | Output | 8-character course unit and description |
| Course IU Number | Output | 9-digit IU number and description |
| Special Instruction | Output | 80-character special instructions for the IU |
| Expense Code | Output | 2-character expense code and expense store |
| Course IU Start/End | Output | Date range for the IU |
| Batch Created Date | Output | Date and time the batch was created |
| Created By | Output | User ID and name of batch creator |

**Warning message (displayed on screen):**
> "Please be noted that by CONFIRM this process, the stock will be cut and no reversal will be allowed. Do check your students records carefully prior this process."

Command keys:
- **Cmd 01** = Return
- **Cmd 02** = Search Student IU Batch
- **Cmd 04** = View Student Records
- **Cmd 05** = View Course IU SKU items
- **Cmd 07** = Confirm IU Process (irreversible)

---

## 4. Business Rules

### BR-SST923-001: Batch Lookup
The user enters a Student IU Batch number. The system retrieves and displays all batch details including the linked IU, course unit, expense information, and batch creator.

### BR-SST923-002: Search for Batch (Cmd 02)
Pressing Cmd 02 opens a search screen to look up an existing batch number.

### BR-SST923-003: View Student Records (Cmd 04)
Pressing Cmd 04 displays the list of students in the batch for a final review before processing.

### BR-SST923-004: View Course IU SKU Items (Cmd 05)
Pressing Cmd 05 displays the SKU items defined in the Course IU for the user to verify what will be issued.

### BR-SST923-005: Confirm IU Process (Cmd 07)
On Cmd 07, the system marks the batch as processed (command key 'KG'). SST923CL then:
1. Calls SST917 to print the processed detail listing.
2. Calls DEL554CL to perform stock deduction (cut stock) for the IU items.

### BR-SST923-006: Irreversibility Warning
The screen prominently displays a warning that processing is irreversible. This is a business-critical safeguard.

### BR-SST923-007: Stock Cut
On confirmation, actual inventory stock is reduced by the quantities defined in the Course IU SKU items for each enrolled student. This is performed by DEL554CL.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch being processed |
| Course IU Header | Provides IU details and SKU items |
| Course IU Detail | SKU items to be issued (stock cut) |
| Inventory Stock | Reduced on processing via DEL554CL |
| School Store Table | Provides store name |
| Education User Profile | Provides batch creator name |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST917 | Print processed IU detail listing | Not staged (assumed available at runtime) |
| DEL554CL | Stock deduction CL program | Not staged (assumed available at runtime) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 16/04/2012 | TEECH | Created SST923 and SST923CL |
