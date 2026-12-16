# SGM578 -- On Demand Course Unit Enquiry
## Complete Functional Specification

**S No:** 36 | **Called Program:** SGM578CL | **Module Type:** Subfile Enquiry (Read-Only)
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SGM578CL.clp, SGM578.rpg, SGM578FM.dspf

---

## Section 1 -- Module Overview

The On Demand Course Unit Enquiry provides a read-only paginated view of on-demand event
records associated with course units. Each row in the subfile shows the course unit short
name, description, valid period in months, number of lessons, and lesson duration. The screen
can be called with or without a pre-selected course unit. Users may search interactively via
Cmd 03 (SGM551 popup) or scroll through the full list. No data is modified.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SGM578CL.clp | 29 | Auth via SGM580; calls SGM578 with course unit code and user number |
| RPG Main Program | SGM578.rpg | 158 | Subfile load, search, page advance |
| Display File | SGM578FM.dspf | 87 | SCRN1/SCRN2 (SFL), SCRN3 (command bar) |

---

## Section 3 -- Entry Parameters

| Parameter | Type | Description |
|---|---|---|
| &CRSU (INCDE) | CHAR(8) | Course unit short name passed from caller (blank = all) |
| &INNBR (INNUMB) | DEC(5) | User/school number from SGM580 |

---

## Section 4 -- Program Flow

1. **CL Controller** (`SGM578CL`): Retrieves user profile and group profile. Calls `SGM580`
   (MINLVL=1, PRGNM='SGM578'). If denied, exits. Otherwise calls `SGM578` with CRSU (course
   unit short name, blank by default) and user number.

2. **RPG Startup**: Sets page size to 15 rows. Opens MENUCTL. Calls DAT508 and DAT507 for
   system date. Calls NEWOPT to position and load the initial subfile.

3. **NEWOPT Subroutine**: Chains SGMCCUL1 (by short name) for course unit description and
   unit number. If not found, clears description and unit number. Sets SETLL position on
   SGMCCUL1. Resets RRN and SAVRRN. Writes SCRN1 header. Calls LDSFLE.

4. **Main Loop** (START): Sets SFSTRT=1. Writes SCRN3 (command bar). Executes SCRN1 (subfile
   control). Processes:
   - Cmd 01 (KA): exit.
   - Cmd 03 (KC): calls SGM551 to search and select a course unit; updates INCDE and unit
     number, calls NEWOPT, loops.
   - Offset SFSTRT from SFLLOC for page position.
   - Change (02): calls NEWOPT, loops.
   - Roll Up (03): calls LDSFLE, loops.
   - If subfile empty: loops.
   - Loops through subfile rows (no selection actions in read-only mode).

5. **LDSFLE Subroutine**: Reads SGMCCUL1 (course unit alpha view) sequentially. For each
   unit, reads SGMCUE (on-demand events) keyed and read-each by unit number. Each event
   produces one SCRN2 row (unit name, description, valid period, number of lessons, duration).
   Stops when page size (SCRNSZ=15) is reached. LDBLK subroutine resets numeric fields for
   blank padding. Advances SAVRRN.

---

## Section 5 -- Screen Formats

### SCRN1 -- Subfile Control (green-screen title: 'On Demand Course Unit Enquiry')
- Program header (SGM578), company name, date, time
- "Start at:" course unit code input
- Column headers: Course Unit, ValidPeriod, NoOfLessons, LessonDuration

### SCRN2 -- Subfile Rows
- Course unit short name (red)
- Course unit description (up to 33 characters)
- Valid period in months (displayed with "mths" suffix)
- Number of lessons
- Lesson duration in hours (displayed as "0.00 hrs")

### SCRN3 -- Command Bar
- Cmd 01=Return, Cmd 03=Srch Course Unit, Roll Keys to Page

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Unit Master | SGMCCU | SGMCCUL1 | Input (by short name, sequential) |
| On Demand Event Record | SGMCUE | -- | Input (keyed by unit number, read-each) |
| System Control | MENUCTL | -- | Input (UC) |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SGM580 | School access control (CL level) |
| SGM551 | Course unit search popup (Cmd 03) |
| DAT508 | Century-aware system date |
| DAT507 | Date format conversion |

---

## Section 8 -- Business Rules

*Full rules in SGM578-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required (CL level) |
| BR-002 | Pre-selected course unit short name positions the list |
| BR-003 | "Start at" positions list; Cmd 03 opens SGM551 search |
| BR-004 | 15 rows per page; Roll Up advances pages |
| BR-005 | Rows sourced from SGMCCUL1 (course unit alpha view) + SGMCUE (events) |
| BR-006 | Roll Up uses sequential file reads; no back-scroll |

---

## Section 9 -- User Stories (Summary)

*Full stories in SGM578-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Browse all on-demand course unit records |
| US-002 | Position list by typing a course unit short name |
| US-003 | Use Cmd 03 search popup (SGM551) |
| US-004 | Scroll through pages with Roll Up |
| US-005 | View on-demand records for a pre-selected course unit |
| US-006 | Return to menu via Cmd 01 |

---

## Section 10 -- Modification History

| Date | Author | Description |
|---|---|---|
| 02 Dec 2009 | Tee Chong Hong | Initial program created |
| 13 Sep 2011 | TAYLH | Removed check for non-blank course unit short name |

---

## Section 11 -- Access Control Summary

| Check | Program | Level |
|---|---|---|
| IBM i menu access | Menu system | Profile / group |
| School-level access control | SGM580 (CL) | MINLVL=1, USRGRP=SCH |

---

## Section 12 -- Diagram Placeholders

> **Figure 1 -- Process Flow:**
> ![Process Flow](diagrams/fig1_process_flow.jpg)

> **Figure 2 -- Component Dependency Graph:**
> ![Component Graph](diagrams/fig2_component_graph.jpg)

> **Figure 3 -- Call Hierarchy:**
> ![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

> **Figure 4 -- Entity Relationship Diagram:**
> ![ERD](diagrams/fig4_erd.jpg)

---

## Section 13 -- Mermaid Source: Process Flow

```mermaid
flowchart TD
    A[User opens menu option] --> B[SGM578CL: Retrieve user profile]
    B --> C[Call SGM580 auth check]
    C --> D{Access OK}
    D -- No --> E[Return to menu]
    D -- Yes --> F[Call SGM578 RPG with CRSU and INNUMB]
    F --> G[Get system date via DAT508 and DAT507]
    G --> H[NEWOPT: Position at CRSU short name]
    H --> I[LDSFLE: Load 15 rows from SGMCCUL1 and SGMCUE]
    I --> J[Display SCRN1 and SCRN2 subfile]
    J --> K{User action}
    K -- Cmd01 --> E
    K -- Cmd03 --> L[Call SGM551 search popup]
    L --> H
    K -- Change --> H
    K -- RollUp --> M[LDSFLE: Load next page]
    M --> J
```

---

## Section 14 -- Mermaid Source: Component Dependency Graph

```mermaid
flowchart LR
    subgraph CLP [CLP Controller]
        SGM578CL
    end
    subgraph RPG [RPG Program]
        SGM578
    end
    subgraph DSPF [Display File]
        SGM578FM
    end
    subgraph DB [Database Files]
        SGMCCUL1
        SGMCUE
        MENUCTL
    end
    subgraph Utils [Utilities]
        SGM580
        SGM551
        DAT507
        DAT508
    end
    SGM578CL --> SGM578
    SGM578CL --> SGM580
    SGM578 --> SGM578FM
    SGM578 --> SGMCCUL1
    SGM578 --> SGMCUE
    SGM578 --> MENUCTL
    SGM578 --> SGM551
    SGM578 --> DAT507
    SGM578 --> DAT508
```

---

## Section 15 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SGM578CL --> SGM580
    SGM578CL --> SGM578
    SGM578 --> SGM551
    SGM578 --> DAT508
    SGM578 --> DAT507
```

---

## Section 16 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SGM578-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SGM578-User-Stories.md) |
| ERD | COMPLETE (SGM578-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
