# Complete Functional Specification: Course Product IU Enquiry

---

## Section 1: Document Control

| Field | Value |
|---|---|
| Document Title | Course Product IU Enquiry - Complete Functional Specification |
| Module | Course Product IU Enquiry |
| Primary Program | SGM674 |
| CL Entry Point | SGM674CL |
| Menu Option S No | 44 |
| Version | 1.0 |
| Date | 2026-12-16 |

---

## Section 2: Module Overview

The Course Product IU Enquiry module (also known as the Course Product IU Search screen) provides a read-only browsing and selection function for Course IU records. Users can position the list by Course Unit code and filter by status. Each record can be viewed in full detail. When this module is called from a maintenance program (such as SGM672 or SGM677), a specific IU can be selected and returned to the calling context.

---

## Section 3: Scope

**In scope:**
- Display of Course IU records in a scrollable subfile
- Position-by-Course-Unit and filter-by-status navigation
- Read-only detail view of individual IU records (via SGM675)
- Returning a selected IU number to a calling program

**Out of scope:**
- Maintenance or modification of IU records (SGM672)
- Approval of IU records (SGM676)
- Voiding of IU records (SGM677)

---

## Section 4: User Roles

| Role | Description |
|---|---|
| School User (Level 1 or above) | Read-only access to browse and enquire IU records |

---

## Section 5: Entry Point and Authentication

Invoked via SGM674CL. The CL calls SGM580 with:
- User Group: SCH
- Minimum Level: 1

If the user does not qualify, the session ends. Qualifying users proceed to SGM674 with two parameters: IU Number (initially 0) and an Enquiry Flag (initially 'N').

---

## Section 6: Screen Specifications

### Screen SCRN1 / SCRN2 - IU Search List
**Green-screen title:** `Course Product IU Search` (DDS record format: SCRN1 / SCRN2)

Displays up to 10 IU records per page.

Filter fields: Start at Course Unit (8 characters), Select Status (1 character).

Subfile columns:
- Selection field (I = view detail; X = select and return, in selection mode)
- IU Number, Course Unit, Description, Expense Code, Store, Start Date, End Date, Status

**Command Keys:**
- Cmd 01 = Return
- Cmd 04 = View Status codes
- Cmd 07 = Accept (in selection mode)
- Roll keys = Page through list

---

## Section 7: Process Flow

### 7.1 Standalone Enquiry
1. User accesses SGM674CL from the menu.
2. The IU search subfile is displayed.
3. User optionally positions by Course Unit or filters by status.
4. User scrolls through records.
5. User enters I next to a record to view full IU detail (SGM675).
6. User presses Cmd 01 to exit.

### 7.2 Selection Mode (called from another program)
1. Calling program invokes SGM674 passing an initial IU Number and enquiry flag.
2. The search subfile is displayed with the X selection option visible.
3. User finds the target IU and enters X.
4. The selected IU number is returned to the calling program.

---

## Section 8: Business Rules

### BR-SGM674-001: Position by Course Unit
The user enters a Course Unit code to position the subfile at matching or nearest IU records.

### BR-SGM674-002: Status Filter
The user can enter a status code to filter the IU list. Blank returns all records.

### BR-SGM674-003: View IU Detail (Option I)
Entering I on an IU row opens the full IU detail view (SGM675).

### BR-SGM674-004: Select IU and Return (Option X)
In selection mode, entering X returns the selected IU number to the calling program.

### BR-SGM674-005: View Status Codes (Cmd 04)
Pressing Cmd 04 displays valid IU status codes for reference.

### BR-SGM674-006: Enquiry Mode vs. Selection Mode
Standalone: only I is available. When called from a maintenance program: X is also visible.

---

## Section 9: User Stories

### US-SGM674-001: Browse Course IU Records
**As a** School user, **I want to** view a list of IU records, **so that** I can find information without making changes.

### US-SGM674-002: Position List by Course Unit
**As a** School user, **I want to** enter a Course Unit code to position the list, **so that** I can navigate quickly to relevant records.

### US-SGM674-003: Filter by IU Status
**As a** School user, **I want to** filter by status code, **so that** I can focus on IUs at a specific stage.

### US-SGM674-004: View Full IU Detail
**As a** School user, **I want to** enter I to view full IU details, **so that** I can see all header fields and SKU items.

### US-SGM674-005: Select and Return IU Number
**As a** calling program, **I want to** allow the user to select an IU with X, **so that** the selected IU number is returned to my context.

---

## Section 10: Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | Source of IU records for the subfile |
| Course IU Detail | Viewed via detail option |
| Inventory Master | Looked up for SKU description in detail view |
| IU Status Table | Provides status descriptions |

---

## Section 11: Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |
| SGM675 | IU Detail Enquiry sub-program | Available (SCSRC) |

---

## Section 12: Error Handling

| Condition | Response |
|---|---|
| User not authorised (SCH/1) | Session ends; no screen displayed |
| IU not found on detail view | Error shown by SGM675 |

---

## Section 13: Non-Functional Requirements

- Module is read-only; no data modifications occur.
- Supports both standalone and embedded selection modes.

---

## Section 14: Assumptions and Limitations

- When called from another program, the calling context controls the return flow.
- Status code reference (Cmd 04) is a lookup-only display, not an input selector.

---

## Section 15: Appendix A - Program Inventory

| Program | Description | Source Location |
|---|---|---|
| SGM674CL | CL entry point; calls SGM580 then SGM674 | Available (SCSRC) |
| SGM674 | Main RPG enquiry/search program | Available (SCSRC) |
| SGM674FM | Display file (DSPF) | Available (SCSRC) |
| SGM675 | IU Detail Enquiry sub-program | Available (SCSRC) |
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date with century utility | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 16: Process Flow Diagram

```mermaid
flowchart TD
    A([Start SGM674CL]) --> B[SGM580 - SCH group, min level 1]
    B --> C{Authorised}
    C -- No --> Z([End - Access Denied])
    C -- Yes --> D[Display SCRN1 - IU Search subfile]
    D --> E{User Action}
    E -- Cmd 01 --> Z2([End])
    E -- Enter Course Unit / Status filter --> F[Reload subfile with filter]
    F --> D
    E -- Roll keys --> D
    E -- Option I --> G[Call SGM675 - IU Detail view]
    G --> D
    E -- Option X in selection mode --> H[Return selected IU number to calling program]
    H --> Z2
    E -- Cmd 04 --> I[Display status code reference]
    I --> D
```

---

## Section 17: Component Graph

```mermaid
graph TD
    SGM674CL --> SGM580
    SGM674CL --> SGM674
    SGM674 --> SGM674FM
    SGM674 --> SGMIUH["SGMIUH (Course IU Header)"]
    SGM674 --> SGM675["SGM675 (IU Detail Enquiry)"]
    SGM675 --> SGMIUD["SGMIUD (Course IU Detail)"]
    SGM675 --> INVMST["INVMST (Inventory Master)"]
```

---

## Section 18: Call Hierarchy

```mermaid
graph TD
    MENU["Menu"] --> SGM674CL
    SGM674CL --> SGM580
    SGM674CL --> SGM674
    SGM674 --> SGM675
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

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```

---

## Section 20: Modification History

| Date | Author | Description |
|---|---|---|
| 05/04/2012 | TAYLH | Created SGM674 and SGM674CL |
