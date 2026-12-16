# SGM682 -- Course Fee Enquiry By School
## Complete Functional Specification

**S No:** 33 | **Called Program:** SGM682CL | **Module Type:** Subfile Search + Detail Enquiry
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SGM682CL.clp, SGM682.rpg, SGM682FM.dspf

---

## Section 1 -- Module Overview

The Course Fee Enquiry By School screen provides read-only access to course fee records,
grouped and filtered by school. Users browse a paginated subfile list of course units
showing fee amounts, status, dates, and suspension information. Full fee band details
can be viewed for any row. The screen also supports cross-program drilldown: "X" selection
returns a chosen fee record to the caller, and "S" drills into the Suspended Course Unit
Enquiry (SGM681). No data is written or modified.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SGM682CL.clp | 21 | Auth via SGM580; calls SGM682 with school number and start position |
| RPG Main Program | SGM682.rpg | ~646 | Subfile management, fee calc, screen logic, detail view |
| Display File | SGM682FM.dspf | 125 | SCRN1 (SFL control), SCRN2 (SFL rows), SCRN3 (command bar) |

---

## Section 3 -- Entry Parameters

| Parameter | Type | Description |
|---|---|---|
| &INNBR (ZGUNUM) | DEC(5) | School/user number from SGM580 auth check |
| &STRNUM (ZTRNUM) | DEC(3) | School number assigned to user |
| Optional: ZGUNUM, ZTRNUM, ZCFPEK, ZCFSDT | Various | Pre-selected course unit key passed from calling program |

---

## Section 4 -- Program Flow

1. **CL Controller** (`SGM682CL`): Retrieves user profile, calls `SGM580` for access control
   (MINLVL=1, PRGNM='SGM682'). If access denied, exits. Otherwise calls `SGM682` with
   user number and school number.

2. **RPG INIT Subroutine**: Opens MENUCTL, chains user profile for user number. Calls
   DAT508 for century-aware system date, DAT507 to convert to YMD. Calls GETGST (via RTRGST
   subroutine) to retrieve current GST rate from system options.

3. **If called with pre-selected key**: Chains course unit master, calls LDSFLE directly for
   the starting position. Displays detail if full key (unit+school+type+start date) is supplied.

4. **Main Loop** (START): Writes SCRN3 (command bar), executes SCRN1 (subfile control).
   Processes Cmd 01 (return), Cmd 03 (search popup via SGM551), Cmd 06 (toggle fold/expand),
   school number change, status filter change, Roll Up (LDSFLE).

5. **NEWOPT Subroutine**: Chains course unit alpha view for description. Sets SETLL position.
   Clears and reloads the subfile by calling LDSFLE.

6. **LDSFLE Subroutine**: Reads SGMCCUL1 sequentially by unit short name. For each unit,
   reads SGMCFXL1 (fee records). Applies school filter and status filter. For each fee record,
   retrieves school short name from TBLSTR, calls DAT507 to convert dates. Computes fee total
   (tuition + facility). Applies special billing override (SGMCCY) if present. Writes one
   SCRN2 row per fee record. Advances SAVRRN.

7. **Selection Processing**: Loops through all subfile rows checking for I, X, S selections.
   I opens detail (CSCRN2 subroutine), X returns key to caller, S calls SGM681.

8. **CSCRN2 Subroutine** (detail): Reads fee record, retrieves fee term months from SGMFTM
   (or SGMCCY if special billing), calls DAT507 for date conversion, computes GST amount,
   displays detail overlay.

9. **RTRGST Subroutine**: Retrieves GST rate from OPTIONS (system options table). Requires
   valid date range and option code lookup.

---

## Section 5 -- Screen Formats

### SCRN1 -- Subfile Control (green-screen title: 'Search For Course Fee By School')
- Program ID header (SGM682), company name, date, time
- "Start at Course Unit" input field
- School number input (defaults to user's school)
- Rec Status input field (with "?" lookup support)
- Column headers for subfile rows

### SCRN2 -- Subfile Rows
- Selection column (I / X / S)
- Course unit short name
- Course unit description (19 chars)
- School number and short name
- Total fee amount (with GST computed)
- Class hour type code
- Fee start and end dates (DD/MM/YYYY)
- Suspended class effective date
- Record status code

### SCRN3 -- Command Bar (persistent footer)
- Cmd 01=Return, Cmd 03=Srch Course Unit, I=View Detail, X=Select, S=View Suspended
- Cmd 06=Toggle (displayed when subfile has records)

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Unit Master | SGMCCU | SGMCCUL1 | Input (keyed by short name) |
| Course Fee Band | SGMCFX | SGMCFXL1 | Input (keyed by unit+school+type+date) |
| Suspended Class Fee | SGMCCY | -- | Input (keyed, opened June 2065+) |
| School Location | TBLSTR | -- | Input (keyed by school number) |
| Fee Terms Table | SGMFTM | -- | Input |
| User Access Level | SCHUALL1 | -- | Input |
| System Options (GST) | OPTIONS | -- | Input |
| System Control | MENUCTL | -- | Input (UC) |
| Menu Profile | MENUPRF | -- | Input (keyed by user) |
| Course Ref Data | TBLFLD / TBLSTR | -- | Input |
| Invoice Date | INVDAT | -- | Input (sequential) |
| Work Payment File | WRKPAY | -- | Update (keyed) |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SGM580 | School access control (CL level) |
| SGM551 | Course Unit Enquiry popup (Cmd 03 search) |
| SGM681 | Suspended Course Unit Enquiry (S selection) |
| SGM527 | School number access validation |
| DAT508 | Retrieve century-aware system date |
| DAT507 | Date format conversion (DMY <-> YMD) |
| TBLF04 | Table field description lookup (status, type decoding) |
| TBLF03 | Table first-value lookup (status "?" cycling) |
| GETGST | Retrieve current GST rate |

---

## Section 8 -- Business Rules

*The following rules are sourced from the Business Rules Wiki (see SGM682-Business-Rules-Wiki.md).*

| Rule ID | Summary |
|---|---|
| BR-001 | School-level authentication required via SGM580 |
| BR-002 | School number defaults to user's assigned school |
| BR-003 | Entered school number must be authorised for the user (SGM527) |
| BR-004 | "Start at" field positions the subfile; Cmd 03 opens SGM551 search popup |
| BR-005 | Fee status filter; "?" cycles through valid values via TBLF03 |
| BR-006 | Paginated subfile; Roll Up advances pages; Cmd 06 toggles fold/expand |
| BR-007 | Fee total = tuition fee + facility fee |
| BR-008 | GST computed at display time from current GST rate; not persisted |
| BR-009 | Fee term months from SGMFTM |
| BR-010 | Special billing override (SGMCCY) silently replaces standard fee term months |
| BR-011 | I selection opens fee band detail (CSCRN2) |
| BR-012 | X selection returns selected key to calling program |
| BR-013 | S selection opens SGM681 Suspended Course Unit Enquiry |
| BR-014 | Invalid selection codes cleared silently |

---

## Section 9 -- User Stories (Summary)

*Full stories in SGM682-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Browse course fees for my school -- default to assigned school on load |
| US-002 | Position the list by typing a course unit short name |
| US-003 | Use Cmd 03 search popup to find a course unit interactively |
| US-004 | Filter by fee record status; "?" cycles valid values |
| US-005 | Change school number to view another school (multi-school users) |
| US-006 | View full fee band detail with I selection |
| US-007 | See GST-inclusive fee total on the list rows |
| US-008 | Return a selected fee record to the calling program with X |
| US-009 | Drill into suspension details with S selection |

---

## Section 10 -- Validation Logic

| Condition | Trigger | Outcome |
|---|---|---|
| School number entered | SGM527 auth check | Error if not authorised |
| Fee status "?" | TBLF03 cycles to first valid code | Status updated |
| Fee status code entered | TBLF04 lookup in SZSTSF table | Error if not found |
| Selection code invalid | Comparison to I, X, S | Cleared silently |

---

## Section 11 -- Error Handling

| Error | Condition |
|---|---|
| School code is not invalid | Entered school not accessible to user |
| Rec status must be A Active or I Inactive | Status code not found in SZSTSF reference |

---

## Section 12 -- Modification History

| Date | Author | Description |
|---|---|---|
| 17 May 1991 | VINCENT | Initial release (screen formats) |
| 08 May 2012 | TAYLH | Screen size logic adjustments (SCRN1/SFLCTL) |
| 06 Jun 2065 (inferred) | TAYLH | Added SGMCCY special billing override logic |
| 17 Apr 2023 | TAYLH | Last DSPF update (V7R4 tools) |

---

## Section 13 -- Access Control Summary

| Check | Program | Level |
|---|---|---|
| IBM i menu access | Menu system | Profile / group |
| School-level access control | SGM580 (CL level) | MINLVL=1, USRGRP=SCH |
| Per-school number validation | SGM527 (RPG level) | Called when school manually changed |

---

## Section 14 -- Dependency Map

| Dependency | Type | Availability |
|---|---|---|
| SGM580 | Auth controller | Available (SCSRC) |
| SGM551 | Course unit search helper | Available (SCSRC) |
| SGM681 | Suspended course enquiry | Available (SCSRC) |
| SGM527 | School access check | Available (SCSRC) |
| GETGST | GST rate utility | Available (MMSRC) |
| DAT507, DAT508 | Date utilities | Available (CTLSRC) |
| TBLF04, TBLF03 | Table lookup utilities | Available (MMSRC) |
| MENUCTL, MENUPRF | System control files | Available |

---

## Section 15 -- Known Gaps

1. The special billing override (SGMCCY) is applied silently with no visual indicator on the row.
2. The fee-with-GST value is a runtime calculation and is not persisted anywhere.
3. WRKPAY is opened as an update file but no WRIT or UPDAT operation for it was traced in the
   RPG source overview -- purpose is unclear.

---

## Section 16 -- Diagram Placeholders

> **Figure 1 -- Process Flow:**
> ![Process Flow](diagrams/fig1_process_flow.jpg)

> **Figure 2 -- Component Dependency Graph:**
> ![Component Graph](diagrams/fig2_component_graph.jpg)

> **Figure 3 -- Call Hierarchy:**
> ![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

> **Figure 4 -- Entity Relationship Diagram:**
> ![ERD](diagrams/fig4_erd.jpg)

---

## Section 17 -- Mermaid Source: Process Flow

```mermaid
flowchart TD
    A[User opens menu option] --> B[SGM682CL: Retrieve user profile]
    B --> C[Call SGM580 auth check]
    C --> D{Access OK}
    D -- No --> E[Return to menu]
    D -- Yes --> F[Call SGM682 RPG]
    F --> G[INIT: Get system date and GST rate]
    G --> H{Pre-selected key passed}
    H -- Yes --> I[Open detail screen directly]
    H -- No --> J[NEWOPT: Position subfile at start]
    J --> K[LDSFLE: Load subfile page]
    K --> L[Display SCRN1 and SCRN2 subfile]
    L --> M{User action}
    M -- Cmd01 --> E
    M -- Cmd03 --> N[Call SGM551 search popup]
    N --> J
    M -- Cmd06 --> O[Toggle fold/expand rows]
    O --> L
    M -- RollUp --> K
    M -- Change school or status --> J
    M -- I selection --> P[CSCRN2: Display fee detail]
    P --> L
    M -- X selection --> Q[Return key to caller]
    M -- S selection --> R[Call SGM681 suspension enquiry]
    R --> L
```

---

## Section 18 -- Mermaid Source: Component Dependency Graph

```mermaid
flowchart LR
    subgraph CLP [CLP Controller]
        SGM682CL
    end
    subgraph RPG [RPG Program]
        SGM682
    end
    subgraph DSPF [Display File]
        SGM682FM
    end
    subgraph DB [Database Files]
        SGMCCU
        SGMCCUL1
        SGMCFXL1
        SGMCCY
        TBLSTR
        SGMFTM
        OPTIONS
        MENUCTL
        MENUPRF
        SCHUALL1
    end
    subgraph Utils [Utilities]
        SGM580
        SGM551
        SGM681
        SGM527
        DAT507
        DAT508
        TBLF04
        TBLF03
        GETGST
    end
    SGM682CL --> SGM682
    SGM682 --> SGM682FM
    SGM682 --> SGMCCU
    SGM682 --> SGMCCUL1
    SGM682 --> SGMCFXL1
    SGM682 --> SGMCCY
    SGM682 --> TBLSTR
    SGM682 --> SGMFTM
    SGM682 --> OPTIONS
    SGM682 --> MENUCTL
    SGM682 --> MENUPRF
    SGM682CL --> SGM580
    SGM682 --> SGM551
    SGM682 --> SGM681
    SGM682 --> SGM527
    SGM682 --> DAT507
    SGM682 --> DAT508
    SGM682 --> TBLF04
    SGM682 --> TBLF03
    SGM682 --> GETGST
```

---

## Section 19 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SGM682CL --> SGM580
    SGM682CL --> SGM682
    SGM682 --> SGM551
    SGM682 --> SGM681
    SGM682 --> SGM527
    SGM682 --> DAT508
    SGM682 --> DAT507
    SGM682 --> TBLF04
    SGM682 --> TBLF03
    SGM682 --> GETGST
```

---

## Section 20 -- Mermaid Source: ERD

*See SGM682-ERD.md for the full ERD with relationship annotations.*

```mermaid
erDiagram
    CourseUnitMaster ||--o{ CourseFeeRecord : "has fee bands"
    CourseFeeRecord }o--|| SchoolLocation : "fee applies to school"
    CourseFeeRecord ||--o| SuspendedClassFee : "may have suspension"
    CourseFeeRecord }o--|| FeeTermsRecord : "uses fee term months"
    SuspendedClassFee }o--o| SpecialBillingRecord : "overrides fee terms"
    SchoolLocation }o--|| UserSchoolAccessLevel : "access controlled by"
    CourseFeeRecord }o--|| GSTRate : "rate applied at display"
```

---

## Section 21 -- Appendix A: Full Dependency Availability

| Program / File | Source | Status |
|---|---|---|
| SGM682CL | BIBASSRC/SCSRC | Available |
| SGM682 | BIBASSRC/SCSRC | Available |
| SGM682FM | BIBASSRC/SCSRC | Available |
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM681 | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| GETGST | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | System file | Available |
| MENUPRF | System file | Available |
| SGMCCU / SGMCCUL1 | DB2 for i | Available |
| SGMCFXL1 | DB2 for i | Available |
| SGMCCY | DB2 for i | Available |
| TBLSTR | DB2 for i | Available |
| SGMFTM | DB2 for i | Available |
| OPTIONS | DB2 for i | Available |
| SCHUALL1 | DB2 for i | Available |
| WRKPAY | DB2 for i | Available (purpose unclear) |

---

## Section 22 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SGM682-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SGM682-User-Stories.md) |
| ERD | COMPLETE (SGM682-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
