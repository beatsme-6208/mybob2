# SGM681 -- Suspended Course Unit Enquiry
## Complete Functional Specification

**S No:** 34 | **Called Program:** SGM681CL | **Module Type:** Subfile Search + Detail Enquiry
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SGM681CL.clp, SGM681.rpg, SGM681FM.dspf

---

## Section 1 -- Module Overview

The Suspended Course Unit Enquiry provides read-only access to suspended course fee records.
Users can search by course unit short name, filter by school number and record status, and view
a paginated list. Selecting "I" on any row opens the full detail screen showing suspension
information and audit fields. The screen may also be opened in pass-through mode from SGM682
(Course Fee Enquiry By School) where it jumps directly to the detail for a pre-selected record.
The "X" selection returns a chosen record key to the calling program.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SGM681CL.clp | 21 | Auth via SGM580; calls SGM681 with user+school numbers |
| RPG Main Program | SGM681.rpg | 436 | Subfile search, detail view, record selection, audit display |
| Display File | SGM681FM.dspf | 177 | SCRN1/SCRN2 (SFL), SCRN3 (command bar), SCRN4 (detail) |

---

## Section 3 -- Entry Parameters

| Parameter | Type | Description |
|---|---|---|
| ZFXUNM | DEC(6) | Pre-selected unit number (from SGM682, 0 = none) |
| ZFXSTR | DEC(3) | Pre-selected school number |
| ZFXPEK | CHAR(1) | Pre-selected class hour type |
| ZFXEFD | DEC(8) | Pre-selected suspension effective date |

When all four are non-blank/non-zero, the program opens SCRN4 (detail) directly.

---

## Section 4 -- Program Flow

1. **CL Controller** (`SGM681CL`): Retrieves user profile, calls `SGM580` (MINLVL=1,
   PRGNM='SGM681'). If denied, exits. Otherwise calls `SGM681` with user and school numbers.

2. **RPG Startup**: Opens MENUCTL, chains user profile. Calls DAT508 and DAT507 for system
   date. Initialises defaults: all schools (YFXSTR=0), status = 'A' (Active), decoded via TBLF04.

3. **Pass-through check**: If ZFXUNM != 0 and all key fields are populated, chains SGMCFX
   directly and calls DSPDTL subroutine to display SCRN4, then exits.

4. **Main Loop** (START): Writes SCRN3 (command bar), executes SCRN1 (subfile control).
   Processes Cmd 01 (return), Cmd 03 (search popup via SGM551), school change validation
   (SGM527), status filter validation (TBLF04), Roll Up (LDSFLE), Change (NEWOPT).

5. **NEWOPT Subroutine**: Chains SGMCCUL1 for course unit description. Sets SETLL.
   Clears and reloads subfile via LDSFLE.

6. **LDSFLE Subroutine**: Reads SGMCCUL1 sequentially by unit short name. For each unit,
   reads SGMCFX (suspended fee records) keyed by unit number. Applies school and status filters.
   For each matching record, calls DAT507 to convert suspension effective date, looks up school
   name from TBLSTR, writes one SCRN2 row.

7. **Selection Processing**: Loops subfile rows; I opens DSPDTL, X returns key to caller.

8. **DSPDTL Subroutine** (detail): Chains SGMCCUL1 for unit description. Reads SGMCFX for
   the full record. Calls TBLF04 for class hour type description (SOPTYP table) and status
   description (SZSTSF table). Calls DAT507 for date conversion. Chains SCHUSR for
   created-by and updated-by user names. Displays SCRN4.

---

## Section 5 -- Screen Formats

### SCRN1 -- Subfile Control (green-screen title: 'Search For Suspended Course Unit')
- Program header (SGM681), company name, date, time
- "Start at Course Unit" input field
- School number input (write-protected in multi-school mode)
- Rec Status input (with "?" lookup)
- Column headers for SCRN2 rows

### SCRN2 -- Subfile Rows
- Selection column
- Course unit short name and description (35 chars)
- School number and short name (8 chars)
- Class hour type code
- Suspension effective date (DD/MM/YYYY, turquoise)
- Record status code (red)

### SCRN3 -- Command Bar
- Cmd 01=Return, Cmd 03=Search Course Unit, X=Select, I=View Detail

### SCRN4 -- Suspended Course Unit Details
- Course unit short name and description
- Suspended school number and name
- Class hour type code and description
- Suspension effective date
- Record status and status description
- Created By: user number, name, date/time
- Last Updated By: user number, name, date/time

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Unit Master | SGMCCU | SGMCCUL1 | Input (keyed and sequential) |
| Suspended Class Fee Record | SGMCFX | -- | Input (keyed by composite key) |
| School Location | TBLSTR | -- | Input |
| School User Master | SCHUSR | -- | Input (for audit name resolution) |
| System Control | MENUCTL | -- | Input (UC) |
| Menu Profile | MENUPRF | -- | Input |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SGM580 | School access control (CL level) |
| SGM551 | Course unit search popup (Cmd 03) |
| SGM527 | School number validation for user |
| DAT508 | Century-aware system date |
| DAT507 | Date format conversion |
| TBLF04 | Table lookup for type and status descriptions |
| TBLF03 | First valid value lookup (status "?" cycling) |

---

## Section 8 -- Business Rules

*Full rules in SGM681-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required |
| BR-002 | Entered school must be authorised (SGM527) |
| BR-003 | Pass-through from SGM682 opens detail directly |
| BR-004 | "Start at" positions subfile; Cmd 03 opens SGM551 |
| BR-005 | School filter; 0 = all authorised schools |
| BR-006 | Status filter with "?" cycling via TBLF03 |
| BR-007 | 12 rows per page; Roll Up advances pages |
| BR-008 | I selection opens SCRN4 detail |
| BR-009 | Class hour type decoded from SOPTYP via TBLF04 |
| BR-010 | Status decoded from SZSTSF via TBLF04 |
| BR-011 | Audit user numbers resolved to names via SCHUSR |
| BR-012 | X selection returns composite key to caller |
| BR-013 | Invalid selections cleared silently |

---

## Section 9 -- User Stories (Summary)

*Full stories in SGM681-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Browse list of suspended fee records |
| US-002 | Position list by course unit short name |
| US-003 | Use Cmd 03 search popup (SGM551) |
| US-004 | Filter by school number |
| US-005 | Filter by record status with "?" cycling |
| US-006 | View full suspension detail with I selection (SCRN4) |
| US-007 | Return selected record key to calling program with X |
| US-008 | Direct detail display when called from SGM682 |

---

## Section 10 -- Validation Logic

| Condition | Trigger | Outcome |
|---|---|---|
| School number entered | SGM527 auth check | Error if not authorised |
| Status "?" entered | TBLF03 cycles to first valid code | Status updated |
| Status code entered | TBLF04 lookup in SZSTSF | Error if not found |
| Selection code invalid | Comparison to I, X | Cleared silently |

---

## Section 11 -- Error Handling

| Error | Condition |
|---|---|
| School code is not invalid | Entered school not accessible to user |
| Rec status must be A Active or I Inactive | Status code not found in SZSTSF |

---

## Section 12 -- Modification History

| Date | Author | Description |
|---|---|---|
| 17 May 1991 | VINCENT | Initial screen formats |
| 02 May 2012 | TAYLH | Program created (SGM681 and display file) |
| 08 May 2012 | TAYLH | Screen size logic updated (SFL control) |
| 03 Jul 2013 | TAYLH | Screen size check logic added to RPG |

---

## Section 13 -- Access Control Summary

| Check | Program | Level |
|---|---|---|
| IBM i menu access | Menu system | Profile / group |
| School-level access control | SGM580 (CL) | MINLVL=1, USRGRP=SCH |
| Per-school number validation | SGM527 (RPG) | Called when school manually entered |

---

## Section 14 -- Dependency Map

| Dependency | Type | Availability |
|---|---|---|
| SGM580 | Auth controller | Available (SCSRC) |
| SGM551 | Course unit search | Available (SCSRC) |
| SGM527 | School access check | Available (SCSRC) |
| TBLF04, TBLF03 | Table lookup | Available (MMSRC) |
| DAT507, DAT508 | Date utilities | Available (CTLSRC) |
| MENUCTL, MENUPRF | System control | Available |
| SGMCCU / SGMCCUL1 | Course unit master | Available |
| SGMCFX | Suspended fee records | Available |
| TBLSTR | School location | Available |
| SCHUSR | School user master | Available |

---

## Section 15 -- Diagram Placeholders

> **Figure 1 -- Process Flow:**
> ![Process Flow](diagrams/fig1_process_flow.jpg)

> **Figure 2 -- Component Dependency Graph:**
> ![Component Graph](diagrams/fig2_component_graph.jpg)

> **Figure 3 -- Call Hierarchy:**
> ![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

> **Figure 4 -- Entity Relationship Diagram:**
> ![ERD](diagrams/fig4_erd.jpg)

---

## Section 16 -- Mermaid Source: Process Flow

```mermaid
flowchart TD
    A[User opens menu option] --> B[SGM681CL: Retrieve user profile]
    B --> C[Call SGM580 auth check]
    C --> D{Access OK}
    D -- No --> E[Return to menu]
    D -- Yes --> F[Call SGM681 RPG]
    F --> G[Open MENUCTL, get user number, get system date]
    G --> H{Pre-selected key passed from SGM682}
    H -- Yes --> I[Chain SGMCFX for record]
    I --> J[DSPDTL: Decode type and status, resolve user names]
    J --> K[Display SCRN4 detail]
    K --> E
    H -- No --> L[NEWOPT: Position subfile at start]
    L --> M[LDSFLE: Load subfile page]
    M --> N[Display SCRN1 and SCRN2]
    N --> O{User action}
    O -- Cmd01 --> E
    O -- Cmd03 --> P[Call SGM551 search popup]
    P --> L
    O -- RollUp --> M
    O -- Change school or status --> L
    O -- I selection --> J
    O -- X selection --> Q[Return composite key to caller]
```

---

## Section 17 -- Mermaid Source: Component Dependency Graph

```mermaid
flowchart LR
    subgraph CLP [CLP Controller]
        SGM681CL
    end
    subgraph RPG [RPG Program]
        SGM681
    end
    subgraph DSPF [Display File]
        SGM681FM
    end
    subgraph DB [Database Files]
        SGMCCU
        SGMCCUL1
        SGMCFX
        TBLSTR
        SCHUSR
        MENUCTL
        MENUPRF
    end
    subgraph Utils [Utilities]
        SGM580
        SGM551
        SGM527
        DAT507
        DAT508
        TBLF04
        TBLF03
    end
    SGM681CL --> SGM681
    SGM681 --> SGM681FM
    SGM681CL --> SGM580
    SGM681 --> SGMCCU
    SGM681 --> SGMCCUL1
    SGM681 --> SGMCFX
    SGM681 --> TBLSTR
    SGM681 --> SCHUSR
    SGM681 --> MENUCTL
    SGM681 --> MENUPRF
    SGM681 --> SGM551
    SGM681 --> SGM527
    SGM681 --> DAT507
    SGM681 --> DAT508
    SGM681 --> TBLF04
    SGM681 --> TBLF03
```

---

## Section 18 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SGM681CL --> SGM580
    SGM681CL --> SGM681
    SGM681 --> SGM551
    SGM681 --> SGM527
    SGM681 --> DAT508
    SGM681 --> DAT507
    SGM681 --> TBLF04
    SGM681 --> TBLF03
```

---

## Section 19 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SGM681-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SGM681-User-Stories.md) |
| ERD | COMPLETE (SGM681-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
