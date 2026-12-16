# SST943 -- Course Unit With No Active Student
## Complete Functional Specification

**S No:** 39 | **Called Program:** SST943CL | **Module Type:** Batch Report Parameter Selection
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SST943CL.clp, SST943.rpg, SST943FM.dspf

---

## Section 1 -- Module Overview

The Course Unit With No Active Student screen collects a cut-off date and an optional course
unit selection, then submits the SST944JQ batch job to identify course units with no active
students as at that date. The cut-off date defaults to the current system date. Multi-course
unit selection is supported via the SST633 popup. The CL controller uses the MBRGET/ADDMBR/
ZAPMBR pattern to pass selected course units via a temporary work file. No school-level
SGM580 authentication is performed; this is a central administration report.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SST943CL.clp | 72 | Allocates work file; calls SST943 RPG; submits SST944JQ; cleanup |
| RPG Selection Screen | SST943.rpg | 333 | SCRN1, cut-off date validation, schedule params, writes to WRKDPT |
| Display File | SST943FM.dspf | 85 | Single SCRN1 with course unit, cut-off date, schedule date/time |

---

## Section 3 -- Entry Parameters (CL to RPG)

| Parameter | Type | Description |
|---|---|---|
| Returned: ZASDT | DEC(8) | Cut-off date in YYYYMMDD format (returned from RPG to CL) |
| Returned: MCRSEU | CHAR(1) | Multi-course unit flag Y/N |
| Returned: WRUNDT, WRUNTM | DEC(6) | Scheduled run date and time |
| Returned: CANCOD | CHAR(8) | 'CANCEL' = cancel, 'ACCEPT' = submit |

After return, CL passes ASDTC (cut-off date as char), MCRSEU, and MBR1 to SST944JQ.

---

## Section 4 -- Program Flow

1. **CL Controller** (`SST943CL`): Calls MBRGET to allocate work file member. Calls ADDMBR
   to add member to WRKDPT. Sets OVRDBF. Calls SST943 RPG.

2. **RPG INIT Subroutine**: Opens MENUCTL, chains user profile. Gets system date via DATGET,
   DATCHG, DATE10 (century-aware date). Sets WASDT (cut-off date display field) = today.
   Sets title from TTL array.

3. **Main Loop** (START): Displays SCRN1. Processes:
   - Cmd 01 (INKA): sets CANCOD='CANCEL', exits.
   - Cmd 02 (INKB): calls SST633 for multi-course unit selection. If Y returned, write-protects
     course unit field, shows "Multi-selected." Otherwise clears.
   - CHKCRU subroutine: validates manually entered course unit short name.
   - Validates cut-off date (WASDT): must not be blank; validated via DAT507, SGM525, DAT506.
   - Schedule date/time validation if provided.
   - On Cmd 07 (KG): calls WRTDTA subroutine; sets CANCOD='ACCEPT'; returns.

4. **CHKCRU Subroutine**: Chains SGMCCUL1 by unit short name. If not found, shows ERR,1.

5. **WRTDTA Subroutine**: If not multi-select (IN22=0) and course short name non-blank:
   chains SGMCCUL1, writes unit number to WRKDPT if not already there.
   If blank: sets MCRSEU='N'.

6. **CL post-RPG**: If CANCOD='CANCEL', calls ZAPMBR for WRKDPT and exits. If 'ACCEPT':
   retrieves job queue via MENU16 (option 8228). If no schedule: submits SST944JQ immediately.
   If scheduled: submits with SCDDATE and SCDTIME. Calls MSGJOBQ. ZAPMBR runs at END label.

---

## Section 5 -- Screen Format

### SCRN1 (green-screen title: 'Course Unit With No Active Student')
- Course unit short name input (write-protected in multi-select mode)
- No Active Student After Cut-off Date: DD/MM/YYYY (defaults to today)
- Run at Date: DD/MM/YYYY
- Run at Time: HH:MM:SS

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 02 | Multi-course unit selection popup (SST633) |
| Cmd 07 | Accept and submit batch job |

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Unit Master | SGMCCU | SGMCCUL1 | Input (validation and work file write) |
| Work File -- Course Units | WRKDPT | -- | Update (member-based) |
| System Control | MENUCTL | -- | Input (UC) |
| Menu Profile | MENUPRF | -- | Input |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SST633 | Multi-course unit selection popup |
| MBRGET | Allocate work file member (CL) |
| ADDMBR | Add member to WRKDPT (CL) |
| ZAPMBR | Delete work file member (CL) |
| MENU16 | Retrieve job queue from system options |
| MSGJOBQ | Show job queued confirmation |
| SST944JQ | Batch report program (not staged) |
| DATE10 | Century-aware system date (CTLSRC utility) |
| DAT507 | Date format conversion |
| DATGET, DATCHG | Date utilities |
| DAT505, DAT506, SGM525, IDATE | Date validation utilities |

---

## Section 8 -- Business Rules

*Full rules in SST943-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | No SGM580 school auth; central admin tool |
| BR-002 | Course unit filter is optional |
| BR-003 | Course unit short name must exist if entered |
| BR-004 | Cmd 02 enables multi-course unit selection via SST633 |
| BR-005 | Cut-off date is mandatory |
| BR-006 | Cut-off date must be valid DDMMYYYY |
| BR-007 | Cut-off date defaults to today (DATE10) |
| BR-008 | Immediate or scheduled batch submission |
| BR-009 | Run date and time validation |
| BR-010 | Job queue from system options (8228) |
| BR-011 | Batch program is SST944JQ |
| BR-012 | Work file WRKDPT used for multi-unit selections |

---

## Section 9 -- User Stories (Summary)

*Full stories in SST943-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Submit the no active student report |
| US-002 | Cut-off date defaults to today |
| US-003 | Enter a specific historical cut-off date |
| US-004 | Filter by course unit short name |
| US-005 | Multi-select course units via Cmd 02 (SST633) |
| US-006 | Schedule report for a future time |
| US-007 | Cancel without submitting; cleanup work files |

---

## Section 10 -- Modification History

| Date | Author | Description |
|---|---|---|
| 09 May 2012 | Janice Tay | Initial program and CL created |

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
    A[User opens menu option] --> B[SST943CL: Allocate work file via MBRGET and ADDMBR]
    B --> C[Call SST943 RPG]
    C --> D[INIT: Default cut-off date to today via DATE10]
    D --> E[Display SCRN1]
    E --> F{User action}
    F -- Cmd01 --> G[Set CANCOD CANCEL and return]
    G --> H[CL: ZAPMBR cleanup and exit]
    F -- Cmd02 --> I[Call SST633 multi-unit popup]
    I --> E
    F -- Cmd07 --> J{Validate cut-off date and schedule}
    J -- Invalid --> E
    J -- Valid --> K[WRTDTA: Write units to WRKDPT]
    K --> L[Set CANCOD ACCEPT and return]
    L --> M[CL: Retrieve job queue via MENU16]
    M --> N{Schedule date provided}
    N -- No --> O[SBMJOB SST944JQ immediately]
    N -- Yes --> P[SBMJOB SST944JQ with SCDDATE and SCDTIME]
    O --> Q[Call MSGJOBQ confirmation]
    P --> Q
    Q --> H
```

---

## Section 13 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SST943CL --> MBRGET
    SST943CL --> ADDMBR
    SST943CL --> SST943
    SST943CL --> MENU16
    SST943CL --> SST944JQ
    SST943CL --> MSGJOBQ
    SST943CL --> ZAPMBR
    SST943 --> SST633
    SST943 --> DATE10
    SST943 --> DAT507
    SST943 --> DATGET
    SST943 --> DATCHG
    SST943 --> DAT505
    SST943 --> DAT506
    SST943 --> SGM525
    SST943 --> IDATE
```

---

## Section 14 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SST943-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SST943-User-Stories.md) |
| ERD | COMPLETE (SST943-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
