# Business Rules Wiki: Print Students IU Completion Listing

**Module:** Print Students IU Completion Listing
**Primary Program:** SST930 (CL: SST930CL)
**Menu Option S No:** 50
**Green-screen title:** `Print Students IU Completion Listing` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to print a Students IU Completion Listing report. The user specifies a school store, a teacher number, and optionally a Transaction Batch number. If a batch number is supplied, only records for that batch are printed; if left blank, all IU completion records for the specified teacher are printed. The report is submitted as a background batch job (SST931CL) via the standard print job queue (option 8228). The screen carries a warning reminding the user to process all student IU transactions before printing.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Print Students IU Completion Listing`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| School / Store# | Input | 3-digit school store number |
| Store Name | Output | 8-character store short name and 30-character full name |
| Teacher# | Input | 5-digit teacher number |
| Teacher Name | Output | 44-character teacher name (populated after lookup) |
| Transaction Batch# | Input | 8-digit IU Transaction Batch number (optional) |

**Note text (displayed on screen):**
> "Please be sure that you had processed all your Students IU transaction before printing. This will ensure all students records will be printed."

Command keys:
- **Cmd 01** = Return
- **Cmd 02** = Search Store
- **Cmd 03** = Search Teacher
- **Cmd 07** = Accept (submit batch print job)

Guidance text for Transaction Batch# field:
- Blank = Print all records for the teacher
- Non-blank = Print only records for the specified batch

---

## 4. Business Rules

### BR-SST930-001: School Store Input
The user enters a 3-digit school store number. The store name is displayed after a successful lookup (Cmd 02 or direct entry).

### BR-SST930-002: Search Store (Cmd 02)
Pressing Cmd 02 opens a store search screen. Selecting a store populates the store number and name.

### BR-SST930-003: Teacher Input
The user enters a 5-digit teacher number. The teacher name is displayed after a successful lookup (Cmd 03 or direct entry).

### BR-SST930-004: Search Teacher (Cmd 03)
Pressing Cmd 03 opens a teacher search screen. Selecting a teacher populates the teacher number and name.

### BR-SST930-005: Transaction Batch# - Optional
If the Transaction Batch# is left blank, the report prints all IU completion records for the specified teacher. If a batch number is entered, only records pertaining to that batch are printed.

### BR-SST930-006: Pre-Print Warning
The screen displays a warning reminding the user to ensure all student IU transactions have been processed before printing, to ensure all student records appear in the report.

### BR-SST930-007: Batch Job Submission (Cmd 07)
On Cmd 07, SST930CL retrieves the job queue name from system option 8228 (via MENU16) and submits SST931CL as a background job. The job parameters include institution number, school store number, teacher number, and IU batch number (all passed as character strings). A job submission confirmation is displayed via MSGJOBQ.

### BR-SST930-008: Job Queue Resolution
The print job queue name is retrieved from system option 8228 using MENU16 before submission.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| School Store Table | Provides store name for display and validation |
| Teacher Master | Provides teacher name for display and validation |
| Student IU Transaction (Batch) | The source records for the completion listing |
| System Option Table | Provides the print job queue name (option 8228) |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| MENU16 | Retrieve system option value | Available (SCSRC) |
| MSGJOBQ | Job submission confirmation | Available (CTLSRC) |
| SST931CL | Batch print program for IU completion listing | Available (SCSRC / staged) |
| SST931 | Batch RPG for completion listing | Available (SCSRC / staged) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 24/04/2012 | TEECH | Created SST930 and SST930CL |
