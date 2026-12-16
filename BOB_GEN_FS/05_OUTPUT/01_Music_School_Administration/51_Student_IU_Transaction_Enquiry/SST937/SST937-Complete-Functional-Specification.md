# Complete Functional Specification: Student IU Transaction Enquiry

**Module:** Student IU Transaction Enquiry
**Primary Program:** SST937
**CL Controller:** SST937CL
**Display File:** SST937FM
**Menu Option S No:** 51
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Student IU Transaction Enquiry module allows authorised School (SCH) users to view the IU (Internal Use) transaction history for a specific student. The user enters or searches for a student number, and the system displays a scrollable subfile of all IU transaction records associated with that student. The module is read-only — no modifications are possible.

Authentication is enforced by SGM580 using the program name 'SST838' (intentional shared access control with that module), requiring SCH group membership at minimum access level 1.

| Source File | Type | Description |
|---|---|---|
| SST937CL | CL | Controller program — authentication, parameter passing |
| SST937 | RPG | Interactive display program |
| SST937FM | DDS | Display file (SCRN1 header + SCRN2 subfile) |

---

## Section 2: Program Overview

| Attribute | SST937CL | SST937 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 26/04/2012 | 26/04/2012 |
| Last Modified | 26/04/2012 | 26/04/2012 |
| Author | TEECH | TEECH |
| Purpose | Authenticate and launch SST937 | Display student IU transaction subfile |
| Entry Parameters | None | User group, access level, school number, flag |
| Files Accessed | SCHUSR | SSTIUDL1, SSTIUH, TBLSTR, SGMCCU, INVMST, SCHUALL1 |
| External Calls | SGM580, SST937 | SST501 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SST937CL)

| Field | Value |
|---|---|
| Function Name | Main CL sequence |
| Description | Calls SGM580 for authentication; on success, calls SST937 with user context parameters |
| Trigger | Menu selection |
| Inputs | None (user context retrieved internally) |
| Processing | 1. Call SGM580 with PRGNM='SST838', USRGRP=SCH, MINLVL=1. 2. If authenticated, call SST937 passing user group, access level, school number. |
| Outputs | Calls SST937 |
| Programs Called | SGM580, SST937 |

### 3.2 Student Number Entry (SST937)

| Field | Value |
|---|---|
| Function Name | Student Number Entry and Validation |
| Description | Accepts an 8-digit student number, retrieves student name, loads transaction subfile |
| Trigger | User enters student number and presses Enter or Cmd 07 |
| Inputs | Student number (8 digits) |
| Processing | 1. Validate student number is not blank. 2. Read Student Master for student name. 3. If not found, display error. 4. Load SSTIUDL1 for matching transactions. |
| Outputs | Student name displayed; subfile populated |
| Files Used | SSTIUDL1 (read), SSTIUH (read), SCHUALL1 (read) |

### 3.3 Transaction Subfile Load

| Field | Value |
|---|---|
| Function Name | Load Transaction Subfile |
| Description | Reads all IU transaction detail records for the student; enriches each row with store name, course unit name, SKU description |
| Trigger | Valid student number entered |
| Inputs | Student number, default school store |
| Processing | 1. Chain SSTIUDL1 by student number. 2. For each row: read TBLSTR for store short name; read SGMCCU for course unit name; read INVMST for SKU description; read SSTIUH for batch header. 3. Write row to subfile. |
| Outputs | Populated subfile displayed |
| Files Used | SSTIUDL1, SSTIUH, TBLSTR, SGMCCU, INVMST |

### 3.4 Student Search (Cmd 03)

| Field | Value |
|---|---|
| Function Name | Student Search |
| Description | Calls SST501 to find a student by name or other criteria |
| Trigger | Cmd 03 pressed |
| Inputs | Current student number (passed to SST501 for context) |
| Processing | Call SST501. On return, populate student number and name fields. Reload subfile. |
| Outputs | Student number and name fields populated; subfile refreshed |
| Programs Called | SST501 |

### 3.5 Print Listing (Cmd 05)

| Field | Value |
|---|---|
| Function Name | Print IU Transaction Listing |
| Description | Submits a print job for the currently displayed student's IU transactions |
| Trigger | Cmd 05 pressed when a valid student is displayed |
| Inputs | Student number, school store |
| Processing | Submit print job for current student's IU transaction detail |
| Outputs | Print spool file |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify user has SCH access at level 1 | User profile | Allow/deny | SGM580 |
| Student Lookup | Retrieve student name from student number | Student number | Student name | Student Master |
| Default School Retrieval | Determine user's default school store | User ID | School store number | SCHUALL1 |
| Transaction Load | Populate subfile with IU transaction details | Student number | Subfile rows | SSTIUDL1, SSTIUH, TBLSTR, SGMCCU, INVMST |
| Student Search | Provide interactive student lookup | (none) | Student number | SST501 |
| Print | Print transaction listing for student | Student number | Spool file | (internal) |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SST937CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SST937: Display SCRN1]
    D --> E{User Action}
    E -- Enter student number --> F[Validate student number]
    F --> G{Student exists}
    G -- No --> H[Error: Student not exist]
    H --> D
    G -- Yes --> I[Retrieve student name]
    I --> J[Load SSTIUDL1 subfile]
    J --> K[Display transaction list SCRN2]
    K --> L{Command Key}
    L -- Cmd 03 --> M[Call SST501 student search]
    M --> I
    L -- Cmd 05 --> N[Print transaction listing]
    N --> K
    L -- Cmd 09 --> O[Add/Amend IU record]
    L -- Roll --> P[Page subfile]
    P --> K
    L -- Cmd 01 --> Q[Return to menu]
```

### Process Flow Narrative

1. The CL controller SST937CL calls SGM580 with PRGNM='SST838' to authenticate the user.
2. If the user does not qualify (not SCH, below level 1), the session ends.
3. SST937 displays the entry screen (SCRN1) with a student number input field.
4. The user enters an 8-digit student number.
5. The system validates the student number is not blank; if blank, displays error "Student Number must not be blank !".
6. The system looks up the student in the Student Master file. If not found, displays error "Student not exist, please check !".
7. The system retrieves the user's default school store from SCHUALL1.
8. The system reads all matching IU transaction detail records from SSTIUDL1 and enriches each row with store short name (TBLSTR), course unit name (SGMCCU), and SKU description (INVMST).
9. The subfile is displayed. The user may page through records with Roll keys.
10. Cmd 03 opens SST501 (Student Search). Selecting a student returns to step 7.
11. Cmd 05 triggers a print of the current listing.
12. Cmd 09 (if available) opens the add/amend IU record function.
13. Cmd 01 returns to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Student number is blank | Display error "Student Number must not be blank !" |
| Student number not found in Student Master | Display error "Student not exist, please check !" |
| Access level indicator 14 is set | Cmd 09 is visible |
| Access level indicator 14 is not set | Cmd 09 is hidden |
| Subfile is empty | No transaction data displayed |
| Roll Up pressed | Load next page of subfile |
| Roll Down pressed | Return to previous page |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (blank entry screen) | Valid student number entered | Student loaded, subfile populated |
| Student loaded | Cmd 03 (student search) | Student Search screen (SST501) |
| Student Search | Student selected | Return to loaded state with new student |
| Student loaded | Cmd 05 | Print submitted; return to loaded state |
| Student loaded | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SST937-001 | Student number must not be blank | SST937 source |
| BR-SST937-002 | Student number must exist in Student Master | SST937 source |
| BR-SST937-003 | Cmd 03 opens SST501 for student lookup | SST937 source |
| BR-SST937-004 | Subfile populates from SSTIUDL1; enriched with TBLSTR, SGMCCU, INVMST | SST937 source |
| BR-SST937-005 | SSTIUH batch header is read for each detail row | SST937 source |
| BR-SST937-006 | Default school store retrieved from SCHUALL1 on initial load | SST937 source |
| BR-SST937-007 | Cmd 05 triggers print of current student's IU transaction list | SST937 source |
| BR-SST937-008 | Cmd 09 visibility controlled by access level (indicator 14) | SST937 source |
| BR-SST937-009 | CL passes PRGNM='SST838' to SGM580 — intentional shared auth with SST838 | SST937CL source |

---

## Section 9: User Stories

### US-SST937-001: View IU Transactions for a Student

**As a** School user,
**I want to** enter a student number and view all their IU transaction records,
**So that** I can review the history of items issued to that student via the IU process.

**Acceptance Criteria:**
- Entering a valid student number loads a scrollable list of IU transaction records.
- Each row shows the school store, transaction batch number, class number, course unit, teacher number, SKU number, SKU description, and status.
- The student's name is displayed next to the student number field.
- If the student number is blank, the error "Student Number must not be blank !" is shown.
- If the student does not exist, the error "Student not exist, please check !" is shown.

---

### US-SST937-002: Search for a Student

**As a** School user,
**I want to** press Cmd 03 to open the Student Search screen,
**So that** I can find the correct student without knowing their number.

**Acceptance Criteria:**
- Pressing Cmd 03 opens the Student Search screen (SST501).
- Selecting a student populates the student number and name, and loads their IU transactions.

---

### US-SST937-003: Page Through Transaction History

**As a** School user,
**I want to** use the Roll keys to page through a student's IU transaction history,
**So that** I can see all transactions when there are more than fit on a single screen page.

**Acceptance Criteria:**
- Roll Up loads the next page of transactions.
- Roll Down returns to the previous page.
- Up to 14 rows are displayed per page.

---

### US-SST937-004: Print IU Transaction Listing

**As a** School user,
**I want to** press Cmd 05 to print the student's IU transaction listing,
**So that** I have a hard-copy record of their IU history.

**Acceptance Criteria:**
- Pressing Cmd 05 prints the currently displayed student's IU transaction list.
- The print function is available when a valid student number is loaded.

---

### US-SST937-005: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** student IU transaction data is protected from unauthorised viewing.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
- The CL passes program name 'SST838' to SGM580 for shared access control purposes.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Student number blank check | Student number field is spaces | Display error "Student Number must not be blank !" |
| Student existence check | Student number not in Student Master | Display error "Student not exist, please check !" |
| Access level check | User not in SCH group or below level 1 | SGM580 denies access; session ends |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Student | Student being enquired upon | Student number, student name | Student Master |
| IU Transaction Detail | Individual IU transaction records | Batch no, student no, class no, course unit, teacher no, SKU, status | SSTIUDL1 |
| IU Transaction Batch Header | Batch-level context for each detail | Batch number, school store, status | SSTIUH |
| School Store | Store reference for display | Store number, store short name | TBLSTR |
| Course Unit | Course unit reference | Course unit code, short name | SGMCCU |
| Inventory Item | SKU reference | SKU number, description | INVMST |
| School User Access Level | User's default school | User ID, default school store | SCHUALL1 |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SSTIUDL1 | Logical | Yes | No | No | No | IU transaction detail records for student |
| SSTIUH | Physical | Yes | No | No | No | IU batch header lookup |
| TBLSTR | Physical | Yes | No | No | No | Store short name lookup |
| SGMCCU | Physical | Yes | No | No | No | Course unit name lookup |
| INVMST | Physical | Yes | No | No | No | SKU description lookup |
| SCHUALL1 | Logical | Yes | No | No | No | User's default school store |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu selection | SST937CL | Program invocation |
| 2 | SST937CL | SGM580 | Authentication request with PRGNM='SST838' |
| 3 | SGM580 | SST937CL | Authentication result |
| 4 | SCHUALL1 | SST937 | User's default school store |
| 5 | User input | SST937 | Student number |
| 6 | Student Master | SST937 | Student name |
| 7 | SSTIUDL1 | SST937 | IU transaction detail records |
| 8 | SSTIUH | SST937 | Batch header for each detail row |
| 9 | TBLSTR | SST937 | Store short name for each row |
| 10 | SGMCCU | SST937 | Course unit name for each row |
| 11 | INVMST | SST937 | SKU description for each row |
| 12 | SST937 | SCRN2 subfile | Populated transaction rows for display |

---

## Section 13: User Interface Analysis

**SCRN1 — Student IU Transaction Enquiry (green-screen title: 'Student IU Transaction Enquiry')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Student Number | Alphanumeric (8) | Input | Student to search |
| Student Name | Alphanumeric (30) | Output | Retrieved student name |

**SCRN2 — Subfile columns:**

| Column | Type | Description |
|---|---|---|
| School | Alphanumeric (8) | Store short name |
| Batch Number | Numeric (8) | IU transaction batch number |
| Class Number | Numeric (8) | Class associated with the transaction |
| Course Unit Code | Alphanumeric (8) | Course unit code |
| Teacher Number | Numeric (5) | Teacher associated with the transaction |
| SKU Number | Numeric (6) | Inventory SKU number |
| SKU Description | Alphanumeric (28) | Description of the SKU |
| Status | Alphanumeric (1) | Transaction status (highlighted red) |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return to menu | Always available |
| Cmd 02 | Refresh / change search | Always available |
| Cmd 03 | Student Search (SST501) | Always available |
| Cmd 05 | Print listing | Always available |
| Cmd 09 | Add/Amend IU record | Available when indicator 14 is set |
| Roll Up/Down | Page through subfile | Always available |

**Color Coding:**

| Color | Usage |
|---|---|
| Red | Status field in subfile rows |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Student IU Transaction Listing | Cmd 05 | SST937 (internal) | All IU transaction detail rows for the current student |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SST937CL | User authentication | PRGNM='SST838', USRGRP=SCH, MINLVL=1 |
| SST501 | SST937 | Student Search | Student number |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SST937FM | SST937 | SCRN1, SCRN2 | Student entry and transaction subfile |

---

## Section 16: Error Handling

**Error Messages:**

| Error | Condition | Action |
|---|---|---|
| Student Number must not be blank ! | Student number field is blank | Display error; keep cursor on field |
| Student not exist, please check ! | Student number not found in Student Master | Display error; clear subfile |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group verification | SGM580 | Only SCH group users are permitted |
| Access level verification | SGM580 | Minimum level 1 required |
| Program name used for auth | SST937CL passes PRGNM='SST838' | Intentional — shares auth record with SST838 |
| Cmd 09 visibility | Indicator 14 | Add/amend only visible at appropriate access level |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SST937CL |
| 1 | SST937CL | Menu | SGM580, SST937 |
| 2 | SST937 | SST937CL | SST501 |
| 3 | SST501 | SST937 | (internal) |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SST937CL
    SST937CL --> SGM580
    SST937CL --> SST937
    SST937 --> SST937FM
    SST937 --> SSTIUDL1
    SST937 --> SSTIUH
    SST937 --> TBLSTR
    SST937 --> SGMCCU
    SST937 --> INVMST
    SST937 --> SCHUALL1
    SST937 --> SST501
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SST937CL | SGM580, SST937 |
| SST937 | SST937FM, SSTIUDL1, SSTIUH, TBLSTR, SGMCCU, INVMST, SCHUALL1, SST501 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SST937FM (SCRN1, SCRN2) | Student entry screen and transaction subfile |
| Business Logic | SST937 (RPG) | Validation, subfile population, row enrichment |
| Access Control | SGM580 (via SST937CL) | Verifies SCH group, min level 1 |
| Data Access | SSTIUDL1, SSTIUH, TBLSTR, SGMCCU, INVMST, SCHUALL1 | Read-only access across six files |
| External Services | SST501 | Student search sub-program |

---

## Section 21: ERD

```mermaid
erDiagram
    STUDENT_MASTER {
        int Student_Number PK
        string Student_Name
    }
    IU_TRANSACTION_DETAIL {
        int Transaction_Batch_Number FK
        int Student_Number FK
        int Class_Number
        string Course_Unit_Code FK
        int Teacher_Number
        int SKU_Number FK
        string Status
    }
    IU_TRANSACTION_BATCH_HEADER {
        int Batch_Number PK
        int School_Store FK
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Short_Name
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Course_Unit_Short_Name
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string SKU_Description
    }
    SCHOOL_USER_ACCESS_LEVEL {
        int User_Number PK
        int Default_School_Store FK
    }

    STUDENT_MASTER ||--o{ IU_TRANSACTION_DETAIL : "has"
    IU_TRANSACTION_DETAIL }o--|| IU_TRANSACTION_BATCH_HEADER : "belongs to"
    IU_TRANSACTION_BATCH_HEADER }o--|| SCHOOL_STORE : "processed at"
    IU_TRANSACTION_DETAIL }o--|| COURSE_UNIT_MASTER : "for course unit"
    IU_TRANSACTION_DETAIL }o--|| INVENTORY_MASTER : "issues SKU"
    SCHOOL_USER_ACCESS_LEVEL }o--|| SCHOOL_STORE : "default school"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; no ILE service programs |
| Screen formats | 2 (SCRN1 header + SCRN2 subfile) | Simple two-screen design |
| External calls | 2 (SGM580 via CL, SST501 direct) | Low coupling |
| File count | 6 | Moderate for a read-only enquiry |

**Hard-coded Values:**
- PRGNM='SST838' passed to SGM580 — intentional shared auth with SST838 module
- Up to 14 rows per subfile page

**Obsolete Techniques:**
- OPM RPG (fixed-format); no ILE, no free-form
- Indicator-driven display file conditioning (indicator 14 for Cmd 09 visibility)

**Missing Documentation:**
- Logic inside SST501 (Student Search) is not in supplied source; documented as external dependency

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SSTIUDL1 | LF | Yes | IU Transaction Detail logical view — staged |
| SSTIUH | PF | Yes | IU Transaction Batch Header — staged |
| TBLSTR | PF | Yes | Store Table — available in SCSRC |
| SGMCCU | PF | Yes | Course Unit Master — staged |
| INVMST | PF | Yes | Inventory Master — available in SCSRC |
| SCHUALL1 | LF | Yes | School User Access Level logical — staged |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| SST501 | RPG | Available (SCSRC) | Student Search |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SST937FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 2 | 2 | 0 |
| Display Files | 1 | 1 | 0 |
