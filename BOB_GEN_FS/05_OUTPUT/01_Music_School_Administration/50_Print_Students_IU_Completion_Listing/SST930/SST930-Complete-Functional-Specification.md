# Complete Functional Specification: Print Students IU Completion Listing

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Print Students IU Completion Listing - Complete Functional Specification |
| Module | Print Students IU Completion Listing |
| Primary Program | SST930 |
| CL Entry Point | SST930CL |
| Batch Print Program | SST931CL |
| Menu Option S No | 50 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Print Students IU Completion Listing module allows authorised School (SCH) users to produce a printed IU Completion Listing report for a specified school store and teacher. The user optionally restricts the report to a specific Transaction Batch number; leaving it blank prints all IU completion records for the teacher. A pre-print warning on the screen reminds the user to ensure all student IU transactions have been processed first. On Cmd 07, the report is submitted as a background job (SST931CL) using the job queue retrieved from system option 8228.

---

## Section 3: Scope

**In scope:**
- Entry of school store, teacher number, and optional transaction batch number
- Store and teacher search/lookup (Cmd 02 and Cmd 03)
- Batch job submission for the IU Completion Listing (SST931CL)

**Out of scope:**
- IU batch processing (SST923)
- IU check list printing (SST926)
- Batch creation or student management (SST920/SST929)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Print IU Completion Listings for teachers |

---

## Section 5: Entry Point and Authentication

Invoked via SST930CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

Qualifying users proceed to SST930. On return from SST930 with command key 'KG', SST930CL:
1. Retrieves the job queue from MENU16 (option 8228).
2. Submits SST931CL as a background job with parameters: institution number (char), school store (char), teacher number (char), IU batch number (char).
3. Displays job submission confirmation via MSGJOBQ.

---

## Section 6: Screen Specifications

### Screen SCRN1 - IU Completion Listing Request
**Green-screen title:** `Print Students IU Completion Listing` (DDS record format: SCRN1)

Input fields:
- School / Store# (3-digit, mandatory)
- Teacher# (5-digit, mandatory)
- Transaction Batch# (8-digit, optional)

Output fields:
- Store Name (8-character short name, 30-character full name)
- Teacher Name (44 characters)

**Note text (displayed in pink, highlighted):**
> "Please be sure that you had processed all your Students IU transaction before printing. This will ensure all students records will be printed."

Guidance on Transaction Batch#:
- Blank = Print all records for the teacher
- Non-blank = Print only records for the specified batch

**Command Keys:**
- Cmd 01 = Return
- Cmd 02 = Search Store
- Cmd 03 = Search Teacher
- Cmd 07 = Accept

---

## Section 7: Process Flow

### 7.1 Print IU Completion Listing
1. User enters school store number. Store name is displayed.
2. User enters teacher number. Teacher name is displayed.
3. User optionally enters a Transaction Batch number.
4. User reviews the warning and presses Cmd 07 (Accept).
5. SST930 returns command key 'KG' with the store, teacher, and batch parameters.
6. SST930CL retrieves the job queue from MENU16 (option 8228).
7. SST930CL submits SST931CL as a background job.
8. MSGJOBQ displays the job submission confirmation.

### 7.2 Search for Store
1. User presses Cmd 02.
2. Store search screen is displayed.
3. User selects a store; store number and name are populated.

### 7.3 Search for Teacher
1. User presses Cmd 03.
2. Teacher search screen is displayed.
3. User selects a teacher; teacher number and name are populated.

---

## Section 8: Business Rules

### BR-SST930-001: School Store Input
The user enters a 3-digit school store number. Store name is displayed after lookup.

### BR-SST930-002: Search Store (Cmd 02)
Cmd 02 opens a store search screen to find a store without knowing its number.

### BR-SST930-003: Teacher Input
The user enters a 5-digit teacher number. Teacher name is displayed after lookup.

### BR-SST930-004: Search Teacher (Cmd 03)
Cmd 03 opens a teacher search screen to find a teacher.

### BR-SST930-005: Transaction Batch# - Optional
If blank, all IU completion records for the teacher are printed. If non-blank, only records for the specified batch are printed.

### BR-SST930-006: Pre-Print Warning
The screen displays a warning reminding the user to process all student IU transactions before printing.

### BR-SST930-007: Batch Job Submission (Cmd 07)
On Cmd 07, SST931CL is submitted as a background job to the queue retrieved from option 8228.

### BR-SST930-008: Job Queue Resolution
The print job queue name is retrieved from system option 8228 using MENU16 before submission.

---

## Section 9: User Stories

### US-SST930-001: Print IU Completion Listing for a Teacher
**As a** School user, **I want to** enter store and teacher details and submit the print job, **so that** a completion listing is produced.

### US-SST930-002: Print for a Specific Transaction Batch
**As a** School user, **I want to** enter an optional batch number to restrict the listing, **so that** I can produce a targeted report.

### US-SST930-003: Search for a School Store
**As a** School user, **I want to** press Cmd 02 to search for a store, **so that** I can find the correct store.

### US-SST930-004: Search for a Teacher
**As a** School user, **I want to** press Cmd 03 to search for a teacher, **so that** I can find the correct teacher.

### US-SST930-005: Pre-Print Warning Acknowledgement
**As a** School user, **I want to** be reminded to process all transactions before printing, **so that** I produce a complete report.

### US-SST930-006: Access Control Enforcement
**As a** system administrator, **I want to** restrict printing to SCH users at minimum level 1.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| School Store Table | Provides and validates the school store |
| Teacher Master | Provides and validates the teacher |
| Student IU Transaction / Batch | Source records for the completion listing |
| System Option Table | Provides the print job queue name (option 8228) |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| MENU16 | Retrieve system option value | Available (SCSRC) |
| MSGJOBQ | Job submission confirmation | Available (CTLSRC) |
| SST931CL | Batch print CL for IU completion listing | Available (SCSRC / staged) |
| SST931 | Batch print RPG | Available (SCSRC / staged) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends |
| Store not found | Error message on screen |
| Teacher not found | Error message on screen |
| Job submission failure | MSGJOBQ displays appropriate message |

---

## Section 13: Non-Functional Requirements

- Batch print job runs asynchronously in the background (SST931CL).
- Job queue name is configurable via system option 8228, not hard-coded.
- Warning text is displayed prominently to prevent premature printing.

---

## Section 14: Assumptions and Limitations

- If the user prints before all transactions are processed, some student records may be missing from the report.
- SST931CL and SST931 are staged in this repository; additional report RPG programs (SST932, SST935) are also staged.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SST930CL | CL entry point; calls SGM580, SST930, then submits SST931CL | Available (SCSRC) |
| SST930 | Main RPG print request program | Available (SCSRC) |
| SST930FM | Display file (DSPF) | Available (SCSRC) |
| SST931CL | Batch print CL for completion listing | Available (SCSRC) |
| SST931 | Batch print RPG | Available (SCSRC) |
| SST932 | Additional batch print RPG | Available (SCSRC) |
| SST932RP | Print file for SST932 | Available (SCSRC) |
| SST935 | Additional batch print RPG | Available (SCSRC) |
| SST935RP | Print file for SST935 | Available (SCSRC) |
| SGM580 | School user authentication | Available (SCSRC) |
| MENU16 | System option retrieval | Available (SCSRC) |
| MSGJOBQ | Job submission confirmation | Available (CTLSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SST930CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - Completion Listing Request via SST930]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 02 --> F[Search Store]
    F --> D
    E -- Cmd 03 --> G[Search Teacher]
    G --> D
    E -- Enter store / teacher / optional batch --> D
    E -- Cmd 07 --> H{Command key KG returned}
    H -- No KG --> Z2
    H -- KG --> I[Retrieve job queue from MENU16 option 8228]
    I --> J[SBMJOB SST931CL with store, teacher, batch parameters]
    J --> K[MSGJOBQ - show submission confirmation]
    K --> Z2
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SST930CL --> SGM580
    SST930CL --> SST930
    SST930 --> SST930FM
    SST930 --> TBLSTR["TBLSTR (Store Table)"]
    SST930 --> STCMST["STCMST (Teacher Master)"]
    SST930 --> SSTIUH["SSTIUH (Student IU Transaction)"]
    SST930CL --> MENU16
    SST930CL --> SST931CL["SST931CL (Batch Print)"]
    SST931CL --> SST931
    SST931 --> SST932
    SST931 --> SST935
    SST930CL --> MSGJOBQ
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SST930CL
    SST930CL --> SGM580
    SST930CL --> SST930
    SST930CL --> MENU16
    SST930CL --> SST931CL["SST931CL (batch)"]
    SST931CL --> SST931
    SST931 --> SST932
    SST931 --> SST935
    SST930CL --> MSGJOBQ
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    TEACHER_MASTER {
        int Teacher_Number PK
        string Teacher_Name
    }
    STUDENT_IU_TRANSACTION {
        int Transaction_Number PK
        int IU_Batch_Number FK
        int School_Store FK
        int Teacher_Number FK
        string Status
    }
    STUDENT_IU_BATCH {
        int Batch_Number PK
        int IU_Number FK
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
    }
    SYSTEM_OPTION_TABLE {
        int Option_Number PK
        string Option_Value
    }

    STUDENT_IU_TRANSACTION }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_TRANSACTION }o--|| TEACHER_MASTER : "associated with"
    STUDENT_IU_TRANSACTION }o--|| STUDENT_IU_BATCH : "part of"
    STUDENT_IU_BATCH }o--|| COURSE_IU_HEADER : "based on"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 24/04/2012 | TEECH | Created SST930 and SST930CL |
