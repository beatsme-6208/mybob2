# Complete Functional Specification: Process Student Course Product IU

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Process Student Course Product IU - Complete Functional Specification |
| Module | Process Student Course Product IU |
| Primary Program | SST923 |
| CL Entry Point | SST923CL |
| Post-process Programs | SST917 (print listing), DEL554CL (stock cut) |
| Menu Option S No | 49 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Process Student Course Product IU module is the confirmation step for IU batch processing. The user retrieves a Student IU Batch by number, reviews the full details including the linked Course IU, course unit, expense information, and batch creator. A prominent warning is displayed noting that confirming the process will cut stock and cannot be reversed. On Cmd 07 confirmation, SST923CL calls SST917 to print the processed detail listing and DEL554CL to perform the stock deduction for all enrolled students.

---

## Section 3: Scope

**In scope:**
- Display of Student IU Batch details for review
- Irreversibility warning to the user
- Confirmation trigger that calls SST917 (print) and DEL554CL (stock cut)
- Student records view (Cmd 04) and IU SKU view (Cmd 05) for pre-confirmation review

**Out of scope:**
- Batch creation (SST920/SST921)
- Student exclusion (SST929)
- Check list printing (SST926)
- Completion listing (SST930)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Confirm IU processing and stock cut |

---

## Section 5: Entry Point and Authentication

Invoked via SST923CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

Qualifying users proceed to SST923. If SST923 returns command key 'KG' (confirm), SST923CL calls SST917 then DEL554CL.

---

## Section 6: Screen Specifications

### Screen SCRN1 - IU Batch Processing Confirmation
**Green-screen title:** `Process Student Course Product IU` (DDS record format: SCRN1)

Input field: Student IU Batch# (8-digit).

**Warning text (displayed in green):**
> "Please be noted that by CONFIRM this process, the stock will be cut and no reversal will be allowed. Do check your students records carefully prior this process."

Output fields: School Store# (and name), Course Unit code and description, Course Unit# (6-digit), Course IU Number (and description), Special Instructions, Expense Code, Expense Store (and name), Course IU Start/End dates, Batch Created Date, Created By (ID and name).

**Command Keys:**
- Cmd 01 = Return
- Cmd 02 = Search Student IU Batch
- Cmd 04 = View Student Records
- Cmd 05 = View Course IU SKU items
- Cmd 07 = Confirm IU Process

---

## Section 7: Process Flow

### 7.1 Process an IU Batch
1. User enters a Student IU Batch number.
2. System retrieves and displays full batch details with warning.
3. User optionally views student records (Cmd 04) and/or IU SKU items (Cmd 05).
4. User presses Cmd 07 (Confirm IU Process).
5. SST923 returns command key 'KG' and the batch number to SST923CL.
6. SST923CL calls SST917 to print the processed detail listing.
7. SST923CL calls DEL554CL to perform stock deduction.
8. Session ends.

---

## Section 8: Business Rules

### BR-SST923-001: Batch Lookup
Entering a batch number retrieves all batch details including IU, course unit, expense info, and creator.

### BR-SST923-002: Search for Batch (Cmd 02)
Cmd 02 opens a search screen to find a batch number.

### BR-SST923-003: View Student Records (Cmd 04)
Cmd 04 displays the student records for a final review.

### BR-SST923-004: View Course IU SKU Items (Cmd 05)
Cmd 05 displays the SKU items in the Course IU.

### BR-SST923-005: Confirm IU Process (Cmd 07)
On Cmd 07, the batch is marked as processed. SST923CL then calls SST917 (print) and DEL554CL (stock cut).

### BR-SST923-006: Irreversibility Warning
A screen-level warning informs the user that processing is irreversible. This is a business-critical safeguard.

### BR-SST923-007: Stock Cut
Actual inventory stock is reduced by the IU SKU quantities for each enrolled student via DEL554CL.

---

## Section 9: User Stories

### US-SST923-001: Process an IU Batch
**As a** School user, **I want to** confirm IU processing via Cmd 07, **so that** stock is cut and the detail listing is printed.

### US-SST923-002: Review Student Records Before Processing
**As a** School user, **I want to** press Cmd 04 to view student records, **so that** I can ensure the correct students are included.

### US-SST923-003: View Course IU SKU Items
**As a** School user, **I want to** press Cmd 05 to view the IU SKU items, **so that** I can verify what items will be issued.

### US-SST923-004: Search for a Batch
**As a** School user, **I want to** press Cmd 02 to search for a batch number.

### US-SST923-005: Access Control Enforcement
**As a** system administrator, **I want to** restrict confirmation to SCH users at minimum level 1.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Student IU Batch Header | The batch being confirmed for processing |
| Course IU Header | Provides IU details |
| Course IU Detail | SKU items to be issued (stock cut quantities) |
| Inventory Stock | Reduced on processing via DEL554CL |
| School Store Table | Provides store name |
| Education User Profile | Provides batch creator name |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SST917 | Print processed detail listing | Not staged (assumed available) |
| DEL554CL | Stock deduction CL | Not staged (assumed available) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends |
| Batch not found | Error message displayed |
| Processing failure in DEL554CL | Dependent on DEL554CL error handling |

---

## Section 13: Non-Functional Requirements

- Processing is irreversible once Cmd 07 is confirmed.
- Stock deduction runs synchronously via DEL554CL.
- Warning text is prominent (green, highlighted) to prevent accidental confirmation.

---

## Section 14: Assumptions and Limitations

- SST917 and DEL554CL are not staged; they are assumed available at runtime.
- No rollback mechanism exists once processing is confirmed.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SST923CL | CL entry point; calls SGM580, SST923, then SST917 and DEL554CL | Available (SCSRC) |
| SST923 | Main RPG processing confirmation program | Available (SCSRC) |
| SST923FM | Display file (DSPF) | Available (SCSRC) |
| SST917 | Print processed detail listing | Not staged |
| DEL554CL | Stock deduction CL | Not staged |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SST923CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - Process Confirmation via SST923]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 02 --> F[Search for batch number]
    F --> D
    E -- Cmd 04 --> G[View student records]
    G --> D
    E -- Cmd 05 --> H[View Course IU SKU items]
    H --> D
    E -- Enter batch number --> I[Retrieve and display batch details with warning]
    I --> D
    E -- Cmd 07 --> J{Command key KG returned}
    J -- No KG --> Z2
    J -- KG --> K[Call SST917 - Print detail listing]
    K --> L[Call DEL554CL - Cut stock for IU items]
    L --> Z2
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SST923CL --> SGM580
    SST923CL --> SST923
    SST923 --> SST923FM
    SST923 --> SSTIUH["SSTIUH (Student IU Batch Header)"]
    SST923 --> SGMIUH["SGMIUH (Course IU Header)"]
    SST923CL --> SST917["SST917 (Print Detail Listing)"]
    SST923CL --> DEL554CL["DEL554CL (Stock Cut)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SST923CL
    SST923CL --> SGM580
    SST923CL --> SST923
    SST923CL --> SST917["SST917 (print)"]
    SST923CL --> DEL554CL["DEL554CL (stock cut)"]
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENT_IU_BATCH_HEADER {
        int Batch_Number PK
        int IU_Number FK
        int School_Store FK
        string Course_Unit_Code FK
        string Expense_Code FK
        int Expense_Store FK
        date Created_Date
        int Created_By FK
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
        date Start_Date
        date End_Date
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    INVENTORY_STOCK {
        int SKU_Number PK
        int Stock_Quantity
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }

    STUDENT_IU_BATCH_HEADER }o--|| COURSE_IU_HEADER : "based on"
    STUDENT_IU_BATCH_HEADER }o--|| SCHOOL_STORE : "belongs to"
    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_DETAIL }o--|| INVENTORY_STOCK : "reduces on processing"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 16/04/2012 | TEECH | Created SST923 and SST923CL |
