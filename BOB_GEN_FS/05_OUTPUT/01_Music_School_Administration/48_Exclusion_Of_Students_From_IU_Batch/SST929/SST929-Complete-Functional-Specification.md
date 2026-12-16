# Complete Functional Specification: Exclusion Of Students From IU Batch

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Exclusion Of Students From IU Batch - Complete Functional Specification |
| Module | Exclusion Of Students From IU Batch |
| Primary Program | SST929 |
| CL Entry Point | SST929CL |
| Exclusion Sub-program | SST928 |
| Menu Option S No | 48 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Exclusion Of Students From IU Batch module allows authorised School (SCH) users to remove students from an existing Student IU Batch. The user enters or searches for a batch number, reviews the batch header details, optionally views the student list (Cmd 03), and confirms the exclusion action via Cmd 07. The exclusion is performed by SST928, which removes the specified students from the batch record.

---

## Section 3: Scope

**In scope:**
- Retrieval and display of Student IU Batch header details
- Student list view before exclusion (Cmd 03)
- Student exclusion via SST928 (Cmd 07)

**Out of scope:**
- Printing check lists (SST926)
- Processing and stock cut (SST923)
- Creating new batches (SST920/SST921)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Exclude students from IU batches |

---

## Section 5: Entry Point and Authentication

Invoked via SST929CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

Qualifying users proceed to SST929. On return from SST929, if Cmd 07 was pressed (not KA), SST928 is called with institution number and transaction number.

---

## Section 6: Screen Specifications

### Screen SCRN1 - Student Exclusion Request
**Green-screen title:** `Exclusion Of Students From IU Batch` (DDS record format: SCRN1)

Input field: Student IU Batch (8-digit).

Output fields: Course IU#, IU Description, IU For Course, Expense Code, Course Store, Expense Store and name, Course IU Start/End dates, Number of Students, Batch Created By (ID and name), Created Date, Batch Status.

**Command Keys:**
- Cmd 01 = Return
- Cmd 02 = Search Student IU Batch
- Cmd 03 = View Student List
- Cmd 07 = Accept (confirm exclusion)

---

## Section 7: Process Flow

### 7.1 Exclude Students from a Batch
1. User enters a Student IU Batch number.
2. System retrieves and displays batch header details.
3. User optionally views student list (Cmd 03).
4. User presses Cmd 07 (Accept).
5. SST929CL calls SST928 with the institution number and transaction number.
6. SST928 removes the students from the batch.

---

## Section 8: Business Rules

### BR-SST929-001: Batch Lookup
Entering a Student IU Batch number retrieves all batch header details.

### BR-SST929-002: Search for Batch (Cmd 02)
Cmd 02 opens a search screen to find a batch number.

### BR-SST929-003: View Student List (Cmd 03)
Cmd 03 displays the students in the batch before exclusion.

### BR-SST929-004: Confirm Exclusion (Cmd 07)
On Cmd 07, SST929 returns and SST929CL calls SST928 to perform the exclusion.

### BR-SST929-005: Batch Status Constraint
Exclusion is only valid on batches in an appropriate pre-processing state.

---

## Section 9: User Stories

### US-SST929-001: Exclude Students from an IU Batch
**As a** School user, **I want to** confirm exclusion via Cmd 07 so SST928 removes students from the batch.

### US-SST929-002: Search for a Batch
**As a** School user, **I want to** press Cmd 02 to search for a batch number.

### US-SST929-003: View Student List Before Excluding
**As a** School user, **I want to** press Cmd 03 to view the student list before exclusion.

### US-SST929-004: Access Control Enforcement
**As a** system administrator, **I want to** restrict access to SCH users at minimum level 1.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch from which students are excluded |
| Student IU Detail | The student records removed by SST928 |
| Course IU Header | Provides IU description and date range |
| School Store Table | Provides store short name |
| Education User Profile | Provides batch creator name |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST928 | Perform student exclusion | Not staged (assumed available) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends |
| Batch not found | Error message displayed |
| Batch in invalid state for exclusion | System may show error |

---

## Section 13: Non-Functional Requirements

- Exclusion is performed by SST928 as a sub-call after the user confirms.
- Batch status must be in a valid pre-processing state to allow exclusion.

---

## Section 14: Assumptions and Limitations

- SST928 is not staged; it is assumed available at runtime.
- The specific exclusion logic (which students are removed) is determined by SST928.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SST929CL | CL entry point; calls SGM580, SST929, then SST928 | Available (SCSRC) |
| SST929 | Main RPG exclusion request program | Available (SCSRC) |
| SST929FM | Display file (DSPF) | Available (SCSRC) |
| SST928 | Student exclusion program | Not staged |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SST929CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - Exclusion Request via SST929]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 02 --> F[Search for batch number]
    F --> D
    E -- Cmd 03 --> G[View student list]
    G --> D
    E -- Enter batch number --> H[Retrieve and display batch details]
    H --> D
    E -- Cmd 07 --> I[SST929 returns with IU Trx# and institution#]
    I --> J[Call SST928 to exclude students from batch]
    J --> Z2
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SST929CL --> SGM580
    SST929CL --> SST929
    SST929 --> SST929FM
    SST929 --> SSTIUH["SSTIUH (Student IU Batch Header)"]
    SST929CL --> SST928["SST928 (Exclusion program)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SST929CL
    SST929CL --> SGM580
    SST929CL --> SST929
    SST929CL --> SST928["SST928 (exclusion)"]
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENT_IU_BATCH_HEADER {
        int Batch_Number PK
        int IU_Number FK
        int Course_Store FK
        date Created_Date
        int Created_By FK
        int Student_Count
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
        date Start_Date
        date End_Date
    }
    STUDENT_IU_DETAIL {
        int Batch_Number FK
        int Student_Number FK
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }

    STUDENT_IU_BATCH_HEADER }o--|| COURSE_IU_HEADER : "based on"
    STUDENT_IU_BATCH_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_BATCH_HEADER ||--o{ STUDENT_IU_DETAIL : "contains"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 12/04/2012 | TEECH | Created SST929 and SST929CL |
