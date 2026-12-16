# Business Rules Wiki: Student IU Transaction Enquiry

**Module:** Student IU Transaction Enquiry
**Primary Program:** SST937 (CL: SST937CL)
**Menu Option S No:** 51
**Green-screen title:** `Student IU Transaction Enquiry` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to view the IU (Internal Use) transaction history for a specific student. The user enters or searches for a student number, and the system displays a scrollable list of all IU transactions associated with that student. Each row shows the school store, transaction batch number, class number, course unit, teacher number, SKU item, and processing status. This is a read-only enquiry module — no changes can be made.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- Note: The CL passes `PRGNM='SST838'` (not `'SST937'`) to SGM580 — this is intentional, allowing access control to be shared with related module SST838.
- If the user does not qualify, the session ends without displaying the screen.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Student IU Transaction Enquiry`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Student Number | Input | 8-digit student number to search |
| Student Name | Output | Full student name (populated after lookup) |

Subfile columns (SCRN2):
- School (store short name, 8 characters)
- Transaction Batch Number (8-digit)
- Class Number (8-digit)
- Course Unit code (8 characters)
- Teacher Number (5-digit)
- SKU Number (6-digit)
- SKU Description (28 characters)
- Status (1 character, highlighted red)

Command keys:
- **Cmd 01** = Return
- **Cmd 02** = Refresh / change search field
- **Cmd 03** = Student Search (opens SST501 student lookup)
- **Cmd 05** = Print Listing
- **Cmd 09** = Add/Amend Record (available based on access level)
- **Roll keys** = Page through transactions

---

## 4. Business Rules

### BR-SST937-001: Student Number Entry
The user enters an 8-digit student number. The student name is retrieved and displayed alongside. If the student number is blank, the error "Student Number must not be blank !" is shown.

### BR-SST937-002: Student Not Found
If the entered student number does not exist in the Student Master, the error "Student not exist, please check !" is displayed and no transactions are loaded.

### BR-SST937-003: Student Search (Cmd 03)
Pressing Cmd 03 calls SST501 (Student Search). Selecting a student from the search screen populates the student number and name fields and reloads the transaction subfile.

### BR-SST937-004: Transaction List Display
The subfile loads all IU transaction detail records for the student, ordered by student number. For each transaction, the system looks up the school store short name (from the Store Table), the course unit short name (from the Course Unit Master), and the SKU description (from the Inventory Master).

### BR-SST937-005: Batch Header Lookup
For each IU transaction detail record, the system retrieves the corresponding IU batch header to obtain additional context (such as the batch status).

### BR-SST937-006: Default School Filter
On initial load, the user's default school store is retrieved from the School User Access Level table. Only transactions for the user's default school are initially shown.

### BR-SST937-007: Print Listing (Cmd 05)
Pressing Cmd 05 triggers a print of the current student's IU transaction listing. The print function is only available when results are displayed.

### BR-SST937-008: Add/Amend (Cmd 09)
Cmd 09 is conditionally available based on the user's access level (indicator 14 controls visibility). It allows creation or amendment of IU records for the displayed student.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Student Master | Provides student name for the entered number |
| IU Transaction Detail | The source records displayed in the subfile |
| IU Transaction Batch Header | Provides batch-level context for each detail row |
| School Store Table | Provides store short name for each transaction row |
| Course Unit Master | Provides course unit short name for each row |
| Inventory Master | Provides SKU description for each row |
| School User Access Level | Provides the user's default school store |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST501 | Student Search (Cmd 03) | Available (SCSRC) |
| DAT508 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 26/04/2012 | TEECH | Created SST937 and SST937CL |
