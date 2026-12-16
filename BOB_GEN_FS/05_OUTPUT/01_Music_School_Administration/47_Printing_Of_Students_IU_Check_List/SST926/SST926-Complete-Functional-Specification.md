# Complete Functional Specification: Printing Of Students IU Check List

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Printing Of Students IU Check List - Complete Functional Specification |
| Module | Printing Of Students IU Check List |
| Primary Program | SST926 |
| CL Entry Point | SST926CL |
| Print Sub-program | SST927 |
| Menu Option S No | 47 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Printing Of Students IU Check List module allows authorised School (SCH) users to print an IU Check List for a given Student IU Transaction record. After entering or searching for a transaction number, the user reviews all batch header information before pressing Cmd 07 to submit the print job via SST927. The module also provides a student list view (Cmd 03) for pre-print verification.

---

## Section 3: Scope

**In scope:**
- Retrieval and display of Student IU Transaction header details
- Student list view for the transaction (Cmd 03)
- Print job submission via SST927 (Cmd 07)

**Out of scope:**
- Modification of batch contents (SST929)
- Processing and stock cut (SST923)
- Completion listing (SST930)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Print IU check lists for student batches |

---

## Section 5: Entry Point and Authentication

Invoked via SST926CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

Qualifying users proceed to SST926. On return from SST926 with transaction number, SST927 is called if Cmd 07 was pressed (not KA).

---

## Section 6: Screen Specifications

### Screen SCRN1 - IU Check List Request
**Green-screen title:** `Printing Of Students IU Check List` (DDS record format: SCRN1)

Input field: Student IU Trx# (8-digit).

Output fields: Course IU#, IU Description, IU For Course, Expense Code, Course Store, Expense Store and name, Course IU Start/End dates, Number of Students, Batch Created By (ID and name), Created Date, Batch Status.

**Command Keys:**
- Cmd 01 = Return
- Cmd 02 = Search Student IU Trx#
- Cmd 03 = View Student List
- Cmd 07 = Accept Print

---

## Section 7: Process Flow

### 7.1 Print IU Check List
1. User enters a Student IU Transaction Number.
2. System retrieves and displays batch header details.
3. User optionally reviews student list (Cmd 03).
4. User presses Cmd 07 (Accept Print).
5. SST926CL calls SST927 with the transaction number.
6. SST927 produces the Student IU Check List report.

---

## Section 8: Business Rules

### BR-SST926-001: Transaction Lookup
Entering a Student IU Transaction Number retrieves all batch header details.

### BR-SST926-002: Search for Transaction (Cmd 02)
Cmd 02 opens a search screen to find a transaction number.

### BR-SST926-003: Accept Print (Cmd 07)
On Cmd 07, SST926 returns the transaction number to SST926CL which calls SST927.

### BR-SST926-004: View Student List (Cmd 03)
Cmd 03 displays the student list for verification before printing.

### BR-SST926-005: Batch Status Display
The batch status is displayed for the user's reference.

---

## Section 9: User Stories

### US-SST926-001: Print an IU Check List
**As a** School user, **I want to** enter a transaction number and print the IU check list, **so that** I have a printed record of enrolled students.

### US-SST926-002: Search for a Transaction
**As a** School user, **I want to** press Cmd 02 to search for a transaction number, **so that** I can find the correct transaction.

### US-SST926-003: View Student List Before Printing
**As a** School user, **I want to** press Cmd 03 to view the student list, **so that** I can verify it before printing.

### US-SST926-004: Access Control Enforcement
**As a** system administrator, **I want to** restrict access to SCH users at minimum level 1.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Student IU Transaction Header | The transaction record whose check list is printed |
| Course IU Header | Provides IU description and date range |
| School Store Table | Provides store short name |
| Education User Profile | Provides batch creator name |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST927 | Print IU Check List | Not staged (assumed available) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends |
| Transaction not found | Error message displayed |

---

## Section 13: Non-Functional Requirements

- Print job runs synchronously via SST927.
- Transaction number can be entered directly or via search.

---

## Section 14: Assumptions and Limitations

- SST927 is not staged; it is assumed available at runtime.
- The check list content and format are determined by SST927.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SST926CL | CL entry point; calls SGM580, SST926, then SST927 | Available (SCSRC) |
| SST926 | Main RPG check list request program | Available (SCSRC) |
| SST926FM | Display file (DSPF) | Available (SCSRC) |
| SST927 | Print IU Check List | Not staged |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SST926CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - IU Check List Request via SST926]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 02 --> F[Search for transaction number]
    F --> D
    E -- Cmd 03 --> G[View student list]
    G --> D
    E -- Enter transaction --> H[Retrieve and display batch details]
    H --> D
    E -- Cmd 07 --> I{Cancel code not KA}
    I -- Cmd 01 was pressed --> Z2
    I -- Cmd 07 --> J[Call SST927 with transaction number]
    J --> Z2
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SST926CL --> SGM580
    SST926CL --> SST926
    SST926 --> SST926FM
    SST926 --> SSTIUH["SSTIUH (Student IU Transaction Header)"]
    SST926CL --> SST927["SST927 (Print Check List)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SST926CL
    SST926CL --> SGM580
    SST926CL --> SST926
    SST926CL --> SST927["SST927 (print)"]
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENT_IU_TRANSACTION_HEADER {
        int Transaction_Number PK
        int IU_Number FK
        int Course_Store FK
        int Expense_Store FK
        date Created_Date
        int Created_By FK
        int Student_Count
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        date Start_Date
        date End_Date
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    STUDENT_IU_TRANSACTION_HEADER }o--|| COURSE_IU_HEADER : "based on"
    STUDENT_IU_TRANSACTION_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_TRANSACTION_HEADER }o--|| EDUCATION_USER : "created by"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 10/04/2012 | TEECH | Created SST926 and SST926CL |
