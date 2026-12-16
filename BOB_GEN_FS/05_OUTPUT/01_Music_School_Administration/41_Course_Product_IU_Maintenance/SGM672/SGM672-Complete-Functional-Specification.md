# Complete Functional Specification: Course Product IU Maintenance

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Course Product IU Maintenance - Complete Functional Specification |
| Module | Course Product IU Maintenance |
| Primary Program | SGM672 |
| CL Entry Point | SGM672CL |
| Menu Option S No | 41 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Course Product IU Maintenance module enables authorised Education (EDU) users to create and maintain Course Product Internal Use (IU) records. An IU defines the physical items (SKUs) that are to be internally issued against a course unit over a specified date range. The maintenance function allows the user to generate a new IU number, enter all header attributes, and save the record. Existing IU records can be retrieved by number for review and amendment.

---

## Section 3: Scope

**In scope:**
- Creation of new Course IU header records
- Retrieval and update of existing IU header records
- Navigation to Course IU Search (SGM674) to look up IU numbers
- Authentication via GETUSR (EDU group, minimum level C)

**Out of scope:**
- Maintenance of IU detail lines (SKU items within an IU) - managed separately
- Approval or voiding of IU records - handled by SGM676 and SGM677

---

## Section 4: User Roles

| Role | Description |
|---|---|
| Education User (Level C or above) | Full access to create and maintain IU records |

---

## Section 5: Entry Point and Authentication

The module is invoked via SGM672CL. On startup, the CL retrieves the current IBM i user profile via RTVJOBA and calls GETUSR with:
- User Group: EDU
- Minimum Level: C

If the user does not meet the criteria, the session ends immediately. Qualifying users proceed to the SGM672 RPG program.

---

## Section 6: Screen Specifications

### Screen 1 - Course IU Maintenance Entry
**Green-screen title:** `Course Product IU Maintenance` (DDS record format: SCRN1)

This is the primary maintenance screen. It displays:
- The control centre name (from the Menu Control file)
- Current system date and time
- A Course IU Number input field (blank = new entry mode; populated = retrieve existing)
- An IU Description display field (populated after retrieval)

**Command Keys:**
- Cmd 01 = Return (exit)
- Cmd 03 = Course IU Search
- Cmd 07 = Accept (save)
- Cmd 09 = New Course IU# (generate new number)

---

## Section 7: Process Flow

### 7.1 Create New IU
1. User presses Cmd 09 to generate a new IU number.
2. System assigns the next available IU number and displays it.
3. User enters: IU Description, Course Unit code, Expense Code, Expense Store, Start Date, End Date, SKU Option (A/O), and optional Special Instructions.
4. User presses Cmd 07 (Accept).
5. System validates all fields (date formats, mandatory fields, valid codes).
6. If valid, the IU header record is written to the Course IU Header file.
7. A confirmation message is displayed.

### 7.2 Retrieve and Update Existing IU
1. User enters an existing Course IU Number and presses Enter.
2. System retrieves the IU header record. If not found, an error is shown.
3. Retrieved fields are displayed for review.
4. User modifies desired fields and presses Cmd 07 (Accept).
5. System validates and updates the record.

### 7.3 Course IU Search Navigation
1. User presses Cmd 03.
2. The Course IU Search screen (SGM674) is launched.
3. User selects an IU; the number is returned to the maintenance screen.

---

## Section 8: Business Rules

### BR-SGM672-001: New IU Creation
When the user presses Cmd 09, the system generates a new Course IU number using an internal sequence counter. The new number is displayed for subsequent data entry.

### BR-SGM672-002: Existing IU Retrieval
When the user enters a Course IU Number and presses Enter, the system looks up the IU header record. If found, the IU Description is displayed. If not found, an error is shown.

### BR-SGM672-003: IU Header Fields
An IU header record contains at minimum: IU Number, Course Unit code, IU Description, SKU Option (A = all / O = one), Expense Code, Expense Store, Start Date, End Date, and Status.

### BR-SGM672-004: Date Validation
The IU Start Date and End Date are validated for correct format. Invalid dates produce an inline error message.

### BR-SGM672-005: Status Codes
IU Status values are looked up from the SIUSTS table. Only valid status codes are accepted. The status description is displayed alongside the code.

### BR-SGM672-006: SKU Option
The SKU Option field determines whether the IU applies to all SKUs in the course (A) or only one specific SKU (O). The option description is looked up from the SIUSOP table.

### BR-SGM672-007: Accept (Cmd 07)
On Cmd 07, all header fields are validated. If valid, the IU header record is written or updated in the Course IU Header file (SGMIUH).

### BR-SGM672-008: Course IU Search Navigation
Pressing Cmd 03 suspends the maintenance screen and launches the Course IU Search module (SGM674), allowing the user to look up and return an IU number.

### BR-SGM672-009: User Identity
The IBM i user profile is retrieved via the program status data structure and used to stamp the Created By and Updated By fields on the IU header record.

---

## Section 9: User Stories

### US-SGM672-001: Create a New Course IU Record
**As an** Education user, **I want to** generate a new Course IU number and enter the associated IU details, **so that** physical items required for a course unit can be formally defined for a specific date range.

### US-SGM672-002: Retrieve and Update an Existing IU Record
**As an** Education user, **I want to** retrieve an existing IU record by number for review or amendment, **so that** I can correct or update an IU without recreating it.

### US-SGM672-003: Navigate to Course IU Search
**As an** Education user, **I want to** press Cmd 03 to open the Course IU Search screen, **so that** I can look up an IU number without having to know it in advance.

### US-SGM672-004: Access Control Enforcement
**As a** system administrator, **I want to** ensure only authorised EDU users at minimum level C can access this screen, **so that** IU records are protected from unauthorised changes.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU master record being created or maintained |
| Course Unit Master | Looked up to validate and display course unit description |
| Education User Profile | Provides the creating/updating user identity |
| IU Status Table | Provides status code descriptions |
| SKU Option Table | Provides SKU option (A/O) descriptions |
| Expense Code Table | Validates the expense code |
| Store Table | Looks up the store name for the expense store |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| GETUSR | Authentication utility | Available (CTLSRC) |
| SGM674 | Course IU Search | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (EDU/C) | Session ends; no screen displayed |
| IU number not found | Error message displayed on screen |
| Invalid date format | Inline field-level error; record not saved |
| Missing mandatory field | Inline error message; cursor positioned to field |

---

## Section 13: Non-Functional Requirements

- Screen response time is consistent with standard interactive AS/400 workload.
- All date fields are validated before record write.
- Changes are written to the Course IU Header file immediately on Cmd 07 confirmation.

---

## Section 14: Assumptions and Limitations

- The IU number sequence is maintained internally by the RPG program using the SGMIUH file.
- No batch processing is involved in this module; all processing is interactive.
- Reversal of an IU after approval must be performed via SGM677 (Inactive/Void).

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SGM672CL | CL entry point; calls GETUSR then SGM672 | Available (SCSRC) |
| SGM672 | Main RPG maintenance program | Available (SCSRC) |
| SGM672FM | Display file (DSPF) | Available (SCSRC) |
| GETUSR | Education user authentication | Available (CTLSRC) |
| SGM674 | Course IU Search | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SGM672CL]) --> B[GETUSR - EDU group, min level C]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - IU Number entry]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 09 --> F[Generate new IU Number]
    F --> D
    E -- Cmd 03 --> G[Launch SGM674 - IU Search]
    G --> D
    E -- Enter with IU Number --> H[Retrieve IU Header from SGMIUH]
    H --> I{Found}
    I -- No --> J[Display error - not found]
    J --> D
    I -- Yes --> K[Display IU details on SCRN1]
    K --> L{User Action}
    L -- Cmd 01 --> Z2
    L -- Cmd 07 --> M[Validate all fields]
    M --> N{Valid}
    N -- No --> O[Show field errors]
    O --> K
    N -- Yes --> P[Write or update SGMIUH record]
    P --> Q[Show confirmation]
    Q --> D
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SGM672CL --> GETUSR
    SGM672CL --> SGM672
    SGM672 --> SGM672FM
    SGM672 --> SGMIUH["SGMIUH (Course IU Header file)"]
    SGM672 --> SGMCCU["SGMCCU (Course Unit Master)"]
    SGM672 --> DATE10
    SGM672 --> DAT507
    SGM672 --> TBLF04
    SGM672 --> SGM674["SGM674 (IU Search - via Cmd 03)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SGM672CL
    SGM672CL --> GETUSR
    SGM672CL --> SGM672
    SGM672 --> DATE10
    SGM672 --> DAT507
    SGM672 --> TBLF04
    SGM672 --> SGM674["SGM674 (IU Search)"]
```

---

## Section 19: Entity-Relationship Diagram

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string SKU_Option
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
        int Created_By FK
        date Created_Date
        int Updated_By FK
        date Updated_Date
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    EXPENSE_CODE_TABLE {
        string Expense_Code PK
        string Description
    }
    STORE_TABLE {
        int Store_Number PK
        string Store_Name
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| EXPENSE_CODE_TABLE : "uses"
    COURSE_IU_HEADER }o--|| STORE_TABLE : "charged to"
    COURSE_IU_HEADER }o--|| EDUCATION_USER : "created/updated by"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 04/04/2012 | TAYLH | Created SGM672 and SGM672CL |
