# Complete Functional Specification: Course Product IU Inactive/Void

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Course Product IU Inactive/Void - Complete Functional Specification |
| Module | Course Product IU Inactive/Void |
| Primary Program | SGM677 |
| CL Entry Point | SGM677CL |
| Menu Option S No | 42 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Course Product IU Inactive/Void module allows authorised School (SCH) users to deactivate an existing Course Product IU record by marking it as Inactive or Void. The user locates the target IU by entering its number directly or via the Course IU Search screen. After reviewing the IU header details and its associated SKU items in a scrollable subfile, the user confirms the status change using Cmd 08. This action is not reversible within this module.

---

## Section 3: Scope

**In scope:**
- Retrieval of an existing Course IU record by number
- Display of IU header details and SKU items for review
- Confirmation of Inactive/Void status update (Cmd 08)
- Navigation to Course IU Search (SGM674) via Cmd 03

**Out of scope:**
- Creation or editing of IU records (handled by SGM672)
- Approval of IU records (handled by SGM676)
- Printing of IU records (handled by SGM679)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Full access to void IU records |

---

## Section 5: Entry Point and Authentication

Invoked via SGM677CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

If the user does not qualify, the session ends. Qualifying users proceed to SGM677.

---

## Section 6: Screen Specifications

### Screen SCRN4 - IU Entry Screen
**Green-screen title:** `Inactive/Void Course Product IU` (DDS record format: SCRN4)

The user enters a Course IU Number. The IU description is displayed after retrieval.

**Command Keys:**
- Cmd 01 = Return
- Cmd 03 = Course IU Search
- Cmd 07 = Accept (proceed to detail)

### Screen SCRN1 / SCRN2 - Detail and SKU Subfile
**Green-screen title:** `Inactive/Void Course Product IU` (DDS record format: SCRN1 / SCRN2)

Displays full IU header information plus a scrollable subfile of SKU items.

Header fields displayed: IU Number, Status, IU Description, Course Unit, Expense Code, Expense Store, Start Date, End Date, SKU Option, Special Instructions.

Subfile columns: SKU Number, Model Number, Unit of Measure, Description, Quantity.

**Command Keys:**
- Cmd 01 = Return
- Cmd 08 = Confirm Inactive/Void
- Roll keys = Page through SKU subfile

---

## Section 7: Process Flow

### 7.1 Void an Existing IU
1. User enters Course IU Number on SCRN4 and presses Cmd 07.
2. If IU not found, error is displayed and user is returned to entry screen.
3. If found, SCRN1/SCRN2 displays IU header and SKU subfile.
4. User reviews the information.
5. User presses Cmd 08 (Confirm Inactive/Void).
6. System updates the IU status to Inactive/Void in the Course IU Header file.
7. Screen refreshes showing updated status.

### 7.2 IU Search Navigation
1. User presses Cmd 03 from the entry screen.
2. The Course IU Search screen (SGM674) is launched.
3. User selects an IU; the number is returned to the entry screen.

---

## Section 8: Business Rules

### BR-SGM677-001: IU Retrieval
The user enters a Course IU Number. If the IU is found, header details and SKU items are loaded. If not found, an error is displayed.

### BR-SGM677-002: IU Search Navigation
Pressing Cmd 03 on the entry screen launches the Course IU Search screen, allowing the user to look up and select an IU number.

### BR-SGM677-003: SKU Detail Display
All SKU items associated with the retrieved IU are loaded into a scrollable subfile. Each row shows SKU number, model number, unit of measure, description, and quantity.

### BR-SGM677-004: Confirm Inactive/Void (Cmd 08)
When the user presses Cmd 08 on the detail screen, the system marks the IU status as Inactive or Void. This action is irreversible within this module.

### BR-SGM677-005: Status After Void
After confirmation, the IU status is updated in the Course IU Header file. The status description is resolved from the SIUSTS table.

### BR-SGM677-006: SKU Option Display
The IU header SKU Option field (A = all / O = one) is displayed but not editable. It indicates whether all SKUs or only a specified SKU apply.

---

## Section 9: User Stories

### US-SGM677-001: Void an Existing Course IU
**As a** School user, **I want to** enter a Course IU Number and confirm it as Inactive or Void, **so that** the IU is deactivated and no further processing occurs against it.

### US-SGM677-002: Review SKU Items Before Voiding
**As a** School user, **I want to** review all SKU items within the IU before confirming the void, **so that** I can verify the correct IU is being voided.

### US-SGM677-003: Navigate to IU Search
**As a** School user, **I want to** press Cmd 03 to open the Course IU Search screen, **so that** I can find the correct IU number.

### US-SGM677-004: Access Control Enforcement
**As a** system administrator, **I want to** ensure only SCH users at minimum level 1 can access this module, **so that** voiding is restricted to authorised personnel.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU record being marked as Inactive/Void |
| Course IU Detail | SKU items within the IU (displayed for review) |
| Course Unit Master | Looked up for description display |
| Expense Code Table | Looked up for description display |
| Store Table | Looked up for store name |
| Inventory Master | Looked up for SKU description and model number |
| IU Status Table | Provides status descriptions |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends; no screen displayed |
| IU number not found | Error message displayed; user returned to entry screen |
| Cmd 08 on already-voided IU | System may display error; status not changed |

---

## Section 13: Non-Functional Requirements

- Void operation completes in a single interactive session.
- Status change is written to the Course IU Header file on confirmation.
- SKU subfile loads all items associated with the IU.

---

## Section 14: Assumptions and Limitations

- Reversal of a Void is not supported within this module.
- The module does not check whether students are already enrolled in the IU before voiding.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SGM677CL | CL entry point; calls SGM580 then SGM677 | Available (SCSRC) |
| SGM677 | Main RPG void/inactive program | Available (SCSRC) |
| SGM677FM | Display file (DSPF) | Available (SCSRC) |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SGM677CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN4 - IU Number entry]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Cmd 03 --> F[Launch SGM674 - IU Search]
    F --> D
    E -- Cmd 07 with IU Number --> G[Retrieve IU Header from SGMIUH]
    G --> H{Found}
    H -- No --> I[Display error - not found]
    I --> D
    H -- Yes --> J[Load SKU subfile from SGMIUD]
    J --> K[Display SCRN1/SCRN2 - header and SKUs]
    K --> L{User Action}
    L -- Cmd 01 --> Z2
    L -- Roll keys --> K
    L -- Cmd 08 --> M[Update IU status to Inactive/Void in SGMIUH]
    M --> N[Display updated status on SCRN1]
    N --> D
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SGM677CL --> SGM580
    SGM677CL --> SGM677
    SGM677 --> SGM677FM
    SGM677 --> SGMIUH["SGMIUH (Course IU Header)"]
    SGM677 --> SGMIUD["SGMIUD (Course IU Detail)"]
    SGM677 --> SGMCCU["SGMCCU (Course Unit Master)"]
    SGM677 --> INVMST["INVMST (Inventory Master)"]
    SGM677 --> DATE10
    SGM677 --> DAT507
    SGM677 --> TBLF04
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SGM677CL
    SGM677CL --> SGM580
    SGM677CL --> SGM677
    SGM677 --> DATE10
    SGM677 --> DAT507
    SGM677 --> TBLF04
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
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        string UOM
        int Quantity
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string UOM
        string Description
    }
    STORE_TABLE {
        int Store_Number PK
        string Store_Name
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| STORE_TABLE : "charged to"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 05/04/2012 | TAYLH | Created SGM677 and SGM677CL |
