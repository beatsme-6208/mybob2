# Business Rules Wiki: Print Course IU Approval Request

**Module:** Print Course IU Approval Request
**Primary Program:** SGM679 (CL: SGM679CL)
**Menu Option S No:** 43
**Green-screen title:** `Print Course Product Approval Request` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows users to print an Approval Request document for one or more Course Product IU records. The user is presented with a list of IU records that can be searched by Course Unit code. Individual IU records can be selected (option X) or all can be selected at once (Cmd 02). IU details can be viewed before printing (option I). The selected IUs are submitted to a background print job (SGM678JQ) via the standard print job queue. The module also provides detail enquiry via the SGM675 sub-program.

---

## 2. Access Control

- No dedicated authentication call is present in SGM679CL.
- Access is controlled by menu-level security (the module is accessible from the menu without additional SGM580 or GETUSR call within the CL).
- Note: SGM679CL uses MBRGET and ADDMBR for temporary file member management and ZAPMBR to clean up on exit.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Print Course Product Approval Request`, DDS record format: SCRN1)**

The main selection screen displayed as a subfile of IU records.

| Field | Type | Description |
|---|---|---|
| Start at Course Unit | Input | 8-character course unit code to position the list |
| Selection field | Input | Enter X to select an IU for printing, or I to view details |
| IU Number | Output | 9-digit IU number |
| Course Unit | Output | Course unit code |
| IU Description | Output | 26-character description |
| Expense Code | Output | Expense code |
| Expense Store | Output | Store number |
| Start Date | Output | IU start date |
| End Date | Output | IU end date |
| Status | Output | Single-character IU status |

Command keys:
- **Cmd 01** = Clear and Exit
- **Cmd 02** = Select All IU numbers
- **Cmd 07** = Print (submit batch print job)

Selection options:
- **X** = Select IU for printing
- **I** = View full IU detail (via SGM675)

---

## 4. Business Rules

### BR-SGM679-001: Position by Course Unit
The user can enter a Course Unit code in the "Start at Course Unit" field to position the subfile list at the matching IU records.

### BR-SGM679-002: Select Individual IUs
Entering X next to an IU row marks it for inclusion in the print job.

### BR-SGM679-003: Select All IUs (Cmd 02)
Pressing Cmd 02 marks all displayed IU records for printing in a single operation.

### BR-SGM679-004: View IU Detail (Option I)
Entering I next to an IU row launches SGM675 (Course Product IU Detail Enquiry) to display the full IU details including SKU items without leaving the selection screen.

### BR-SGM679-005: Print Submission (Cmd 07)
When the user presses Cmd 07, the system submits the job SGM678JQ to the standard print job queue (retrieved from system option 8228 via MENU16). A submission confirmation message is displayed via MSGJOBQ.

### BR-SGM679-006: Work File Management
Before displaying the selection screen, SGM679CL calls MBRGET to obtain a unique member name, adds it to the WRKCUS file (ADDMBR), and overrides the database file to use that member. On exit without printing (Cmd 01), ZAPMBR is called to remove the work member. This ensures user-specific work data is isolated.

### BR-SGM679-007: Job Queue Resolution
The print job queue name is retrieved from system option value 8228 using MENU16. The name is used as the JOBQ parameter in the SBMJOB command.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The source of IU records displayed in the selection subfile |
| Work Customer File (WRKCUS) | Temporary work member for selected IU numbers |
| System Option Table | Provides the print job queue name (option 8228) |
| Course IU Detail (via SGM675) | Viewed on demand for selected IU records |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| MBRGET | Work member generation | Not found |
| ADDMBR | Add member to work file | Not found |
| ZAPMBR | Delete work member on exit | Not found |
| MENU16 | Retrieve system option value | Available (SCSRC) |
| MSGJOBQ | Submit confirmation message | Available (CTLSRC) |
| SGM678JQ | Batch print job for IU Approval Request | Not found in staged source |
| SGM675 | Course IU Detail Enquiry (sub-program) | Available (SCSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 08/04/2012 | TAYLH | Created SGM679 and SGM679CL |
| 04/04/2012 | TAYLH | SGM675: Added SKU option field (A/O) |
