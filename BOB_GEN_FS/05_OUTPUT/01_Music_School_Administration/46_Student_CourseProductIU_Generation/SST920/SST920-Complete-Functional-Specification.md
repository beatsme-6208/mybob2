# Complete Functional Specification: Student Course Product IU Generation

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Student Course Product IU Generation - Complete Functional Specification |
| Module | Student Course Product IU Generation |
| Primary Program | SST920 |
| CL Entry Point | SST920CL |
| Sub-program CL | SST921CL |
| Menu Option S No | 46 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Student Course Product IU Generation module allows authorised School (SCH) users to view and manage Student IU Batch records. For a given school store, it displays a subfile of existing batches showing batch number, course unit, expense code, IU number, creation date, student count, and status. Users can select a batch for further processing via SST921CL, or create a new batch using Cmd 09.

---

## Section 3: Scope

**In scope:**
- Display of student IU batches for a school store
- Batch selection for further processing (SST921CL)
- New batch creation (SST921CL)

**Out of scope:**
- Printing of IU check lists (SST926)
- Exclusion of students from batches (SST929)
- Processing and stock cut of batches (SST923)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | View, select, and create student IU batches |

---

## Section 5: Entry Point and Authentication

Invoked via SST920CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

Qualifying users proceed to SST920 with parameters: Institution Number, School Number, and Command Key.

---

## Section 6: Screen Specifications

### Screen SCRN1 / SCRN2 - Student IU Batch List
**Green-screen title:** `List Of Students Course Product IU` (DDS record format: SCRN1 / SCRN2)

Displays up to 12 student IU batch records per page.

Filter field: Store (3-digit school store number).

Subfile columns:
- Selection field (X = select)
- Batch Number (8-digit)
- Course Unit code (8 characters)
- Expense Code (2 characters)
- IU Number (9-digit)
- Creation Date
- Student Count (5-digit)
- Record Status (1 character)

**Command Keys:**
- Cmd 01 = Return
- Cmd 02 = Search (refresh with store filter)
- Cmd 07 = Accept (proceed with selected batch)
- Cmd 09 = Add New Batch
- Roll keys = Page through list

---

## Section 7: Process Flow

### 7.1 View and Select a Batch
1. User enters a store number and presses Cmd 02 (Search).
2. The batch subfile refreshes to show batches for that store.
3. User enters X next to a batch row.
4. User presses Cmd 07 (Accept).
5. The batch number is passed to SST921CL which opens the batch detail screen.

### 7.2 Create a New Batch
1. User presses Cmd 09.
2. SST921CL is called to create a new student IU batch.
3. After creation, the user is returned to the list showing the new batch.

---

## Section 8: Business Rules

### BR-SST920-001: Filter by Store
The user enters a school store number to restrict the displayed batches to that store.

### BR-SST920-002: Batch Selection
The user enters X next to a batch row to select it. The batch number is passed to SST921CL.

### BR-SST920-003: Add New Batch (Cmd 09)
Pressing Cmd 09 invokes SST921CL to create a new student IU batch.

### BR-SST920-004: Accept (Cmd 07)
Pressing Cmd 07 confirms the selected batch and passes the batch number and store to SST921CL.

### BR-SST920-005: Batch Status Display
Each batch shows its processing status. Protected rows (locked by processing state) cannot be selected.

### BR-SST920-006: Student Count
The student count column reflects the number of students enrolled in the batch.

---

## Section 9: User Stories

### US-SST920-001: View Student IU Batches for a Store
**As a** School user, **I want to** view student IU batches for a store, **so that** I can see all batches pending or in progress.

### US-SST920-002: Select a Batch for Processing
**As a** School user, **I want to** select a batch with X and press Cmd 07, **so that** I can proceed to the next stage of IU processing.

### US-SST920-003: Create a New Student IU Batch
**As a** School user, **I want to** press Cmd 09 to create a new batch, **so that** I can initiate IU generation for a new group of students.

### US-SST920-004: Access Control Enforcement
**As a** system administrator, **I want to** restrict access to SCH users at minimum level 1, **so that** IU batch management is controlled.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch records displayed in the subfile |
| School Store Table | Provides the store name for display |
| Course Unit Master | Looked up for course unit description |
| Course IU Header | The IU definition associated with the batch |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST921CL | Student IU batch detail / new batch CL | Available (SCSRC) |
| SST921 | Student IU batch RPG | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends; no screen displayed |
| Store not found | Error shown on screen |
| Protected batch row selected | Selection ignored |

---

## Section 13: Non-Functional Requirements

- Subfile loads batches efficiently for the selected store.
- New batch creation is handled by SST921CL without leaving the module flow.

---

## Section 14: Assumptions and Limitations

- Student IU batches are created before students are individually enrolled.
- This module is the entry point for the full IU batch workflow (SST920 -> SST926 / SST929 / SST923 -> SST930).

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SST920CL | CL entry point; calls SGM580 then SST920 | Available (SCSRC) |
| SST920 | Main RPG batch list program | Available (SCSRC) |
| SST920FM | Display file (DSPF) | Available (SCSRC) |
| SST921CL | New batch / batch detail CL | Available (SCSRC) |
| SST921 | Batch detail RPG | Available (SCSRC) |
| SST921FM | Display file for SST921 | Available (SCSRC) |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SST920CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - Student IU Batch List via SST920]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 02 or change store --> F[Reload subfile for store]
    F --> D
    E -- Roll keys --> D
    E -- Cmd 09 --> G[Call SST921CL - Create New Batch]
    G --> D
    E -- X on row then Cmd 07 --> H[Pass batch number to SST921CL]
    H --> I[SST921CL - Batch detail processing]
    I --> D
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SST920CL --> SGM580
    SST920CL --> SST920
    SST920 --> SST920FM
    SST920 --> SSTIUH["SSTIUH (Student IU Batch Header)"]
    SST920 --> TBLSTR["TBLSTR (Store Table)"]
    SST920 --> SST921CL
    SST921CL --> SST921
    SST921 --> SST921FM
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SST920CL
    SST920CL --> SGM580
    SST920CL --> SST920
    SST920 --> SST921CL
    SST921CL --> SST921
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENT_IU_BATCH_HEADER {
        int Batch_Number PK
        int School_Store FK
        string Course_Unit_Code FK
        string Expense_Code FK
        int IU_Number FK
        date Created_Date
        int Student_Count
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
        date Start_Date
        date End_Date
    }

    STUDENT_IU_BATCH_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_BATCH_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    STUDENT_IU_BATCH_HEADER }o--|| COURSE_IU_HEADER : "based on"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 11/04/2012 | TEECH | Created SST920 and SST920CL |
