# Complete Functional Specification: Approve Course Product IU

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Approve Course Product IU - Complete Functional Specification |
| Module | Approve Course Product IU |
| Primary Program | SGM676 |
| CL Entry Point | SGM676CL |
| Menu Option S No | 45 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Approve Course Product IU module allows authorised School (SCH) users to approve Course Product IU records. It presents a scrollable list where users select IU records for approval individually (option X) or in bulk (Cmd 02). IU details can be viewed before approving (option I via SGM675). Pressing Cmd 07 finalises the approval, updating the status and recording the approver's identity and date/time on each approved IU header record.

---

## Section 3: Scope

**In scope:**
- Display of Course IU records pending approval in a scrollable subfile
- Position-by-IU-Number navigation
- Individual or bulk IU selection for approval
- Detail enquiry via SGM675
- Approval confirmation (Cmd 07) with audit stamping

**Out of scope:**
- Maintenance of IU records (SGM672)
- Voiding of IU records (SGM677)
- Printing of Approval Requests (SGM679)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Approve Course IU records |

---

## Section 5: Entry Point and Authentication

Invoked via SGM676CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

If the user does not qualify, the session ends. Qualifying users proceed to SGM676.

---

## Section 6: Screen Specifications

### Screen SCRN1 / SCRN2 - IU Approval List
**Green-screen title:** `Approve Course Product IU` (DDS record format: SCRN1 / SCRN2)

Displays up to 10 IU records per page.

Filter field: Start at Course IU# (9-digit) to position the list.

Subfile columns:
- Selection field (X = approve; I = view detail)
- IU Number, Course Unit, Description, Expense Code, Store, Start Date, End Date, Status

**Command Keys:**
- Cmd 01 = Clear and Exit
- Cmd 02 = Select All
- Cmd 07 = Accept (approve selected)
- Roll keys = Page through list

---

## Section 7: Process Flow

### 7.1 Approve IU Records
1. User accesses SGM676CL from the menu.
2. The IU approval subfile is displayed.
3. User optionally positions by IU Number.
4. User enters X next to desired IU records (or presses Cmd 02 to select all).
5. User optionally reviews details of any IU (option I).
6. User presses Cmd 07 (Accept).
7. System updates the status of all X-marked IUs to Approved.
8. Approver's user ID, date, and time are stamped on each record.

---

## Section 8: Business Rules

### BR-SGM676-001: Position by IU Number
The user enters a Course IU Number to position the subfile at or near a specific IU.

### BR-SGM676-002: Select Individual IUs for Approval
Entering X marks an IU for approval.

### BR-SGM676-003: Select All (Cmd 02)
Pressing Cmd 02 marks all displayed IU records for approval.

### BR-SGM676-004: View IU Detail (Option I)
Entering I opens the Course IU Detail view (SGM675).

### BR-SGM676-005: Approve Selected IUs (Cmd 07)
On Cmd 07, all X-marked IUs are updated to Approved status in the Course IU Header file.

### BR-SGM676-006: Approval Audit Trail
The approving user's ID, the approval date, and the approval time are recorded on each approved IU header record.

---

## Section 9: User Stories

### US-SGM676-001: Approve Selected Course IU Records
**As a** School user, **I want to** select and approve Course IU records with Cmd 07, **so that** approved IUs can proceed to student IU processing.

### US-SGM676-002: Select All IU Records for Approval
**As a** School user, **I want to** press Cmd 02 to select all displayed records, **so that** I can approve all without individual marking.

### US-SGM676-003: Position List by IU Number
**As a** School user, **I want to** enter an IU Number to position the list, **so that** I can navigate quickly to a specific IU.

### US-SGM676-004: View IU Detail Before Approving
**As a** School user, **I want to** enter I to view full IU details before approving, **so that** I can verify the content.

### US-SGM676-005: Access Control Enforcement
**As a** system administrator, **I want to** restrict approval to SCH users at minimum level 1, **so that** only authorised personnel can approve IUs.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU records being approved; status updated |
| Course IU Detail | Viewed via detail option |
| Inventory Master | Looked up for SKU descriptions in detail view |
| IU Status Table | Provides status descriptions |
| Education User Profile | Provides approver identity for audit stamping |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SGM675 | IU Detail Enquiry sub-program | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends; no screen displayed |
| No IUs selected before Cmd 07 | No action taken; user remains on screen |

---

## Section 13: Non-Functional Requirements

- Approval action is atomic; all selected IUs are updated in a single pass.
- Approver identity is captured from the IBM i user profile at the time of confirmation.

---

## Section 14: Assumptions and Limitations

- Reversal of approval is not supported within this module.
- Once approved, the IU can be used in student IU batch generation (SST920).

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SGM676CL | CL entry point; calls SGM580 then SGM676 | Available (SCSRC) |
| SGM676 | Main RPG approval program | Available (SCSRC) |
| SGM676FM | Display file (DSPF) | Available (SCSRC) |
| SGM675 | IU Detail Enquiry sub-program | Available (SCSRC) |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SGM676CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - IU Approval subfile]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Position by IU# --> F[Reload subfile from position]
    F --> D
    E -- Roll keys --> D
    E -- Cmd 02 --> G[Mark all rows as selected]
    G --> D
    E -- Option I --> H[Call SGM675 - IU Detail view]
    H --> D
    E -- Enter X on rows --> D
    E -- Cmd 07 --> I[For each X-marked IU: update status to Approved]
    I --> J[Stamp approver ID, date, time on each record]
    J --> D
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SGM676CL --> SGM580
    SGM676CL --> SGM676
    SGM676 --> SGM676FM
    SGM676 --> SGMIUH["SGMIUH (Course IU Header)"]
    SGM676 --> SGM675["SGM675 (IU Detail Enquiry)"]
    SGM675 --> SGMIUD["SGMIUD (Course IU Detail)"]
    SGM675 --> INVMST["INVMST (Inventory Master)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SGM676CL
    SGM676CL --> SGM580
    SGM676CL --> SGM676
    SGM676 --> SGM675
    SGM675 --> INVMST["INVMST"]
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
        date Approved_Date
        int Approved_By FK
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string Description
    }
    STATUS_TABLE {
        string Table_Name PK
        string Code PK
        string Description
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
    COURSE_IU_HEADER }o--|| EDUCATION_USER : "approved by"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 09/04/2012 | TAYLH | Created SGM676 and SGM676CL |
