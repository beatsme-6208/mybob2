# SGM653 -- Listing of Courses Conducted by YMS
## Complete Functional Specification

**S No:** 38 | **Called Program:** SGM653CL | **Module Type:** Batch Report Parameter Selection
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SGM653CL.clp, SGM653.rpg, SGM653FM.dspf

---

## Section 1 -- Module Overview

The Listing of Courses Conducted by YMS screen collects a course code filter and an optional
batch schedule time, then submits the SGM653JQ batch job to generate a printed list of all
courses offered at YMS (Yamaha Music School) locations. Users may select a single course code
or use Cmd 02 to multi-select course codes. The CL controller uses the MBRGET/ADDMBR/ZAPMBR
pattern to pass selected course codes via a temporary work file.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SGM653CL.clp | 50 | Auth via SGM580; calls SGM653; retrieves job queue; submits SGM653JQ |
| RPG Selection Screen | SGM653.rpg | 325 | SCRN1, course code validation, schedule date/time validation, writes to WRKDPT |
| Display File | SGM653FM.dspf | 64 | Single SCRN1 with course code, schedule date/time |

---

## Section 3 -- Entry Parameters (CL to RPG)

| Parameter | Type | Description |
|---|---|---|
| Returned: XCMDKY | CHAR(2) | 'KA' = cancel, 'KG' = submit |
| Returned: XRUNDT | DEC(6) | Scheduled run date in YMD format |
| Returned: XRUNTM | DEC(6) | Scheduled run time |

After return, CL passes MBR1 (work file member name) and &INNBR (school number) to SGM653JQ.

---

## Section 4 -- Program Flow

1. **CL Controller** (`SGM653CL`): Calls MBRGET to allocate a work file member. Calls ADDMBR
   to add the member to WRKCUS file. Sets OVRDBF for WRKCUS. Calls SGM580 for auth
   (MINLVL=1, PRGNM='SGM653'). If denied, calls ZAPMBR and exits. Otherwise calls SGM653.

   **Note:** The staged CL shows auth before MBRGET in one reading, but closer analysis shows
   MBRGET is called before SGM580. This is confirmed by the CL structure -- MBRGET runs first.

2. **RPG INIT-like startup**: Gets system date via DATGET, DATCHG, DAT508, DAT507. Sets
   current YYYYMM. Sets default date/time to current system values.

3. **Main Loop** (START): Displays SCRN1. Processes:
   - Cmd 01 (KA): sets XCMDKY='KA', exits.
   - Cmd 02 (KB): calls SST640 multi-course selection popup; sets MCRSCD='Y' or clears.
   - Course code validation (CHKCRS): chains SGMCCTL1 for course number and description.
   - Schedule date validation if provided.
   - On Cmd 07 (KG): calls WRTDTA subroutine, sets XCMDKY='KG', returns.

4. **CHKCRS Subroutine**: If WGCSNM (course short name) is non-blank, chains SGMCCTL1.
   If not found (IN99=1), shows ERR,1. If found, populates course description.

5. **WRTDTA Subroutine**: If not multi-select (IN24=0):
   - If single course entered: chains SGMCCTL1, writes SGCNUM to WRKDPT.
   - If blank: reads all SGMCCTL1 and writes each SGCNUM to WRKDPT.

6. **CL post-RPG**: If XCMDKY='KA', calls ZAPMBR and exits. If 'KG': retrieves job queue
   via MENU16 (option 8228). Submits SGM653JQ with MBR1 and &INNBR. Calls MSGJOBQ.
   Calls ZAPMBR. Removes override.

---

## Section 5 -- Screen Format

### SCRN1 (green-screen title: 'List Of Courses Conducted By Location')
- Course Code short name input (write-protected in multi-select mode)
- Schedule Date: DD/MM/YYYY
- Schedule Time: HH:MM:SS

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 02 | Multi-course selection popup (SST640) |
| Cmd 07 | Accept and submit batch job |

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Code Master | SGMCCT | SGMCCTL1 | Input (by short name, sequential) |
| Work File -- Course Codes | WRKCUS | -- | Update (member-based) |
| System Control | MENUCTL | -- | Input (UC) |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SGM580 | School access control (CL) |
| SST640 | Multi-course code selection popup |
| MBRGET | Allocate work file member (CL) |
| ADDMBR | Add member to WRKCUS (CL) |
| ZAPMBR | Delete work file member (CL) |
| MENU16 | Retrieve job queue from system options |
| MSGJOBQ | Show job queued confirmation |
| SGM653JQ | Batch report program (not staged) |
| DAT508, DAT507, DATGET, DATCHG | Date utilities |
| DAT505, DAT506, IDATE | Date validation utilities |

---

## Section 8 -- Business Rules

*Full rules in SGM653-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required |
| BR-002 | Course code filter is optional |
| BR-003 | Course code must exist in course master if entered |
| BR-004 | Cmd 02 opens SST640 multi-course popup |
| BR-005 | Immediate or scheduled batch submission |
| BR-006 | Run date validation |
| BR-007 | Run time validation |
| BR-008 | Job queue from system options (8228) via MENU16 |
| BR-009 | Selections written to WRKCUS work file |
| BR-010 | Batch program is SGM653JQ |

---

## Section 9 -- User Stories (Summary)

*Full stories in SGM653-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Submit the course location listing report |
| US-002 | Filter by course code (single or blank for all) |
| US-003 | Select multiple course codes via Cmd 02 (SST640) |
| US-004 | Schedule the report for a future date and time |
| US-005 | Cannot schedule with invalid or past run date |
| US-006 | Cancel without submitting |

---

## Section 10 -- Modification History

| Date | Author | Description |
|---|---|---|
| 10 Jun 2011 | TeeCH | Initial program and screen created |
| 14 Jul 2011 | TeeCH | Added schedule date/time functionality |

---

## Section 11 -- Diagram Placeholders

> **Figure 1 -- Process Flow:**
> ![Process Flow](diagrams/fig1_process_flow.jpg)

> **Figure 2 -- Component Dependency Graph:**
> ![Component Graph](diagrams/fig2_component_graph.jpg)

> **Figure 3 -- Call Hierarchy:**
> ![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

> **Figure 4 -- Entity Relationship Diagram:**
> ![ERD](diagrams/fig4_erd.jpg)

---

## Section 12 -- Mermaid Source: Process Flow

```mermaid
flowchart TD
    A[User opens menu option] --> B[SGM653CL: Allocate work file member via MBRGET]
    B --> C[ADDMBR: Add member to WRKCUS]
    C --> D[Call SGM580 auth check]
    D --> E{Access OK}
    E -- No --> F[ZAPMBR cleanup and return to menu]
    E -- Yes --> G[Call SGM653 RPG]
    G --> H[Display SCRN1 selection screen]
    H --> I{User action}
    I -- Cmd01 --> J[Set XCMDKY KA and return]
    J --> F
    I -- Cmd02 --> K[Call SST640 multi-course popup]
    K --> H
    I -- Cmd07 --> L{Validate course code and dates}
    L -- Invalid --> H
    L -- Valid --> M[WRTDTA: Write selections to WRKCUS work file]
    M --> N[Set XCMDKY KG and return to CL]
    N --> O[CL: Retrieve job queue via MENU16]
    O --> P[Submit SGM653JQ batch job]
    P --> Q[Call MSGJOBQ confirmation]
    Q --> F
```

---

## Section 13 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SGM653CL --> MBRGET
    SGM653CL --> ADDMBR
    SGM653CL --> SGM580
    SGM653CL --> SGM653
    SGM653CL --> MENU16
    SGM653CL --> SGM653JQ
    SGM653CL --> MSGJOBQ
    SGM653CL --> ZAPMBR
    SGM653 --> SST640
    SGM653 --> DAT507
    SGM653 --> DAT508
    SGM653 --> DATGET
    SGM653 --> DATCHG
    SGM653 --> DAT505
    SGM653 --> DAT506
    SGM653 --> IDATE
```

---

## Section 14 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SGM653-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SGM653-User-Stories.md) |
| ERD | COMPLETE (SGM653-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
