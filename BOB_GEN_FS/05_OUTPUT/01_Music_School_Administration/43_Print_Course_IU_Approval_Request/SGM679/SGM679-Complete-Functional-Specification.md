# Complete Functional Specification: Print Course IU Approval Request

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Print Course IU Approval Request - Complete Functional Specification |
| Module | Print Course IU Approval Request |
| Primary Program | SGM679 |
| CL Entry Point | SGM679CL |
| Sub-program | SGM675 (Course IU Detail Enquiry) |
| Batch Print Program | SGM678JQ |
| Menu Option S No | 43 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Print Course IU Approval Request module presents a list of Course Product IU records in a scrollable subfile. The user positions the list by Course Unit code, selects individual IU records (option X) or all records (Cmd 02), optionally views full IU details (option I via sub-program SGM675), and submits a batch print job for the Approval Request document via Cmd 07. The print job (SGM678JQ) is submitted to the job queue whose name is retrieved from system option 8228.

---

## Section 3: Scope

**In scope:**
- Display of Course IU records in a selection subfile
- Position-by-Course-Unit navigation
- Individual or bulk IU selection for printing
- Detail enquiry via SGM675
- Batch job submission for Approval Request printing

**Out of scope:**
- Maintenance of IU records (SGM672)
- Approval/Voiding of IU records (SGM676/SGM677)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| General School User | Access to select and print IU Approval Requests |

---

## Section 5: Entry Point and Work File Management

SGM679CL performs these steps before the interactive screen:
1. Calls MBRGET to obtain a unique work member name.
2. Calls ADDMBR to add that member to the WRKCUS work file.
3. Overrides the WRKCUS database file to use that member.
4. Calls SGM679 (RPG) passing a cancel code.
5. On Cmd 01 (cancel): calls ZAPMBR to delete the work member and exits.
6. On Cmd 07 (print): retrieves the job queue from option 8228 (MENU16), submits SGM678JQ, and displays the job confirmation via MSGJOBQ.

---

## Section 6: Screen Specifications

### Screen SCRN1 - IU Selection List
**Green-screen title:** `Print Course Product Approval Request` (DDS record format: SCRN1)

Subfile control screen. Displays up to 10 IU records per page.

Filter field: Start at Course Unit (8 characters) - positions the list.

Subfile columns:
- Selection field (X = select, I = view detail)
- IU Number (9-digit)
- Course Unit code (8 characters)
- IU Description (26 characters)
- Expense Code (2 characters)
- Expense Store (3-digit)
- Start Date
- End Date
- Status (1 character)

**Command Keys:**
- Cmd 01 = Clear and Exit
- Cmd 02 = Select All IU numbers
- Cmd 07 = Print

---

## Section 7: Process Flow

### 7.1 Select and Print
1. SGM679CL obtains a work member and displays the IU selection subfile via SGM679.
2. User optionally enters a Course Unit code to position the list.
3. User enters X next to desired IU records (or presses Cmd 02 to select all).
4. User presses Cmd 07.
5. SGM679CL retrieves the job queue name from MENU16 (option 8228).
6. SGM679CL submits SGM678JQ to the job queue with the work member as parameter.
7. MSGJOBQ displays job submission confirmation.

### 7.2 View IU Detail
1. User enters I next to an IU row.
2. SGM675 is called with the IU Number as a parameter.
3. Full IU details and SKU items are displayed.
4. User presses Cmd 01 to return to the selection screen.

### 7.3 Exit Without Printing
1. User presses Cmd 01.
2. SGM679 returns cancel code 'KA'.
3. SGM679CL calls ZAPMBR to delete the work member.
4. Session ends.

---

## Section 8: Business Rules

### BR-SGM679-001: Position by Course Unit
The user can enter a Course Unit code in the "Start at Course Unit" field to position the subfile at matching or nearest IU records.

### BR-SGM679-002: Select Individual IUs
Entering X next to an IU row marks it for inclusion in the print job.

### BR-SGM679-003: Select All IUs (Cmd 02)
Pressing Cmd 02 marks all displayed IU records for printing.

### BR-SGM679-004: View IU Detail (Option I)
Entering I next to an IU row launches SGM675 (Course Product IU Detail Enquiry) which displays the full header and SKU subfile.

### BR-SGM679-005: Print Submission (Cmd 07)
On Cmd 07, the job SGM678JQ is submitted to the job queue retrieved from system option 8228. A submission confirmation is displayed.

### BR-SGM679-006: Work File Management
Before the selection screen, a unique work member is obtained (MBRGET) and added to WRKCUS (ADDMBR). On Cmd 01 exit, the member is deleted (ZAPMBR).

### BR-SGM679-007: Job Queue Resolution
The print job queue name is retrieved from system option 8228 using MENU16 before job submission.

---

## Section 9: User Stories

### US-SGM679-001: Select and Print IU Approval Requests
**As a** School user, **I want to** select Course IU records and submit a print job for the Approval Request document, **so that** the printed form can be distributed for authorisation.

### US-SGM679-002: Select All IU Records at Once
**As a** School user, **I want to** press Cmd 02 to select all displayed IU records, **so that** I can include them all without individual selection.

### US-SGM679-003: Position List by Course Unit
**As a** School user, **I want to** enter a Course Unit code to position the subfile list, **so that** I can quickly navigate to relevant IU records.

### US-SGM679-004: View IU Detail Before Printing
**As a** School user, **I want to** enter I next to an IU row to view full IU details, **so that** I can verify contents before printing.

### US-SGM679-005: Exit Without Printing
**As a** School user, **I want to** press Cmd 01 to exit without submitting a print job, **so that** I can cancel if I change my mind.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | Source of IU records displayed in the subfile |
| Course IU Detail | Viewed via SGM675 for selected IU records |
| Work Selection File (WRKCUS) | Temporary user-specific member holding selected IU numbers |
| System Option Table | Provides the print job queue name (option 8228) |
| Inventory Master | Looked up by SGM675 for SKU descriptions |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| MBRGET | Work member generation | Not found |
| ADDMBR | Add member to work file | Not found |
| ZAPMBR | Delete work member on exit | Not found |
| MENU16 | Retrieve system option value | Available (SCSRC) |
| MSGJOBQ | Submit confirmation message | Available (CTLSRC) |
| SGM678JQ | Batch print program | Not found in staged source |
| SGM675 | Course IU Detail Enquiry sub-program | Available (SCSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| No IU records selected before Cmd 07 | System may show error or submit empty job |
| Job submission failure | MSGJOBQ displays appropriate message |
| IU number not found on detail view | Error shown by SGM675 |

---

## Section 13: Non-Functional Requirements

- Batch print job runs asynchronously in the background.
- Work member isolation ensures concurrent users do not interfere with each other's selections.
- Job queue name is configurable via system option 8228, not hard-coded.

---

## Section 14: Assumptions and Limitations

- MBRGET, ADDMBR, and ZAPMBR are runtime utilities whose source is not available in this repository.
- SGM678JQ (the batch print program) is not staged and is assumed to be available at runtime.
- No authentication check is present in the CL; access is controlled at the menu level.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SGM679CL | CL entry point; manages work member and batch submission | Available (SCSRC) |
| SGM679 | Main RPG selection program | Available (SCSRC) |
| SGM679FM | Display file (DSPF) | Available (SCSRC) |
| SGM675 | Course IU Detail Enquiry sub-program | Available (SCSRC) |
| SGM675FM | Display file for SGM675 | Available (SCSRC) |
| SGM678JQ | Batch print program for IU Approval Request | Not found |
| MBRGET | Work member generation utility | Not found |
| ADDMBR | Work file member add utility | Not found |
| ZAPMBR | Work file member delete utility | Not found |
| MENU16 | System option retrieval | Available (SCSRC) |
| MSGJOBQ | Job submission confirmation | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SGM679CL]) --> B[MBRGET - obtain work member name]
    B --> C[ADDMBR - add member to WRKCUS]
    C --> D[OVRDBF WRKCUS to work member]
    D --> E[Display SCRN1 - IU Selection subfile via SGM679]
    E --> F{User Action}
    F -- Cmd 01 --> G[ZAPMBR - delete work member]
    G --> Z([End])
    F -- Enter X on rows --> E
    F -- Cmd 02 --> H[Mark all rows as selected]
    H --> E
    F -- Option I --> I[Call SGM675 - IU Detail Enquiry]
    I --> E
    F -- Cmd 07 --> J[Retrieve job queue from MENU16 option 8228]
    J --> K[SBMJOB SGM678JQ with work member parameter]
    K --> L[MSGJOBQ - show submission confirmation]
    L --> M[DLTOVR - remove file overrides]
    M --> Z2([End])
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SGM679CL --> MBRGET
    SGM679CL --> ADDMBR
    SGM679CL --> SGM679
    SGM679CL --> MENU16
    SGM679CL --> SGM678JQ["SGM678JQ (Batch Print)"]
    SGM679CL --> MSGJOBQ
    SGM679CL --> ZAPMBR
    SGM679 --> SGM679FM
    SGM679 --> SGMIUH["SGMIUH (Course IU Header)"]
    SGM679 --> SGM675["SGM675 (IU Detail Enquiry)"]
    SGM675 --> SGM675FM
    SGM675 --> SGMIUD["SGMIUD (Course IU Detail)"]
    SGM675 --> INVMST["INVMST (Inventory Master)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SGM679CL
    SGM679CL --> MBRGET
    SGM679CL --> ADDMBR
    SGM679CL --> ZAPMBR
    SGM679CL --> SGM679
    SGM679 --> SGM675
    SGM679CL --> MENU16
    SGM679CL --> SGM678JQ["SGM678JQ (batch)"]
    SGM679CL --> MSGJOBQ
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    WORK_SELECTION_FILE {
        string Member_Name PK
        int IU_Number FK
    }
    SYSTEM_OPTION_TABLE {
        int Option_Number PK
        string Option_Value
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string Description
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER ||--o{ WORK_SELECTION_FILE : "selected into"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 08/04/2012 | TAYLH | Created SGM679 and SGM679CL |
| 04/04/2012 | TAYLH | SGM675: Added SKU option field (A/O) |
