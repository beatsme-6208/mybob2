# SST946 -- Active/Inactive Student By Course Unit
## Complete Functional Specification

**S No:** 40 | **Called Program:** SST946CL | **Module Type:** Batch Report Parameter Selection
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SST946CL.clp, SST946.rpg, SST946FM.dspf

---

## Section 1 -- Module Overview

The Active/Inactive Student By Course Unit screen collects selection criteria -- school,
course unit, enrolment month, and student activity status -- and submits the SST947JQ batch
job to report on active and/or inactive students grouped by course unit for the specified
period. Both school and course unit support multi-selection via popup helpers. The CL
controller uses two separate work files (WRKDLC for schools, WRKDPT for course units). No
SGM580 school authentication is performed; this is a central administration report. The
system options code 9322 (not the standard 8228) is used to retrieve the job queue.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SST946CL.clp | 80 | Allocates two work files; calls SST946 RPG; submits SST947JQ; cleanup |
| RPG Selection Screen | SST946.rpg | 475 | SCRN1, all validation, work file writes, schedule params |
| Display File | SST946FM.dspf | 103 | Single SCRN1 with school, course unit, month, status, schedule |

---

## Section 3 -- Entry Parameters (CL to RPG)

| Parameter | Type | Description |
|---|---|---|
| Returned: MTRNUM | CHAR(1) | Multi-store/school flag Y/N |
| Returned: MCRSEU | CHAR(1) | Multi-course unit flag Y/N |
| Returned: WRPYM | DEC(6) | Enrolment month YYYYMM |
| Returned: WSTSF | CHAR(1) | Student status code (A/I/etc.) |
| Returned: WRUNDT, WRUNTM | DEC(6) | Scheduled run date and time |
| Returned: CANCOD | CHAR(8) | 'CANCEL' or 'ACCEPT' |

After return, CL passes RPYMC, MTRNUM, MCRSEU, WSTS, MBR1 to SST947JQ.

---

## Section 4 -- Program Flow

1. **CL Controller** (`SST946CL`): Calls MBRGET to allocate MBR1. Calls ADDMBR for WRKDPT
   and WRKDLC. Sets OVRDBFs for both. Calls SST946 RPG.

2. **RPG INIT Subroutine**: Opens MENUCTL, chains user profile. Gets system date. Sets current
   YYYYMM as default for WRPYM (For The Month). Initialises status to 'A' (active) via
   MOVELDSC,1 logic.

3. **Main Loop** (START): Displays SCRN1. Processes:
   - Cmd 01 (INKA): sets CANCOD='CANCEL', exits.
   - Cmd 02 (INKB): calls SST632 school popup; sets MTRNUM='Y' or clears.
   - Cmd 04 (INKD): calls SST633 course unit popup; sets MCRSEU='Y' or clears.
   - CHKSTR subroutine: validates school number via TBLSTR and SGM527.
   - CHKCRU subroutine: validates course unit short name via SGMCCUL1; also validates
     course code via SGMCCT (chains SGMCCT for base course code existence).
   - Validates For The Month (WRPYM): must not be blank; validates via DAT507, SGM525, DAT506.
   - Validates student status: if '?', cycles via TBLF03; validates via TBLF04 (SZSTSF table).
   - Schedule date/time validation if provided.
   - On Cmd 07 (KG): calls WRTDTA subroutine; sets CANCOD='ACCEPT'; returns.

4. **CHKSTR Subroutine**: If WTRNUM non-zero, chains TBLSTR, then calls SGM527 for user auth.

5. **CHKCRU Subroutine**: Chains SGMCCUL1 by short name. Gets SGCNUM from course unit. Chains
   SGMCCT by SGCNUM to verify course code exists. If not found, ERR,18.

6. **WRTDTA Subroutine**:
   - Schools: If WTRNUM non-zero and not multi-select, writes WTRNUM to WRKDLC.
   - Units: If WGUSNM non-blank and not multi-select, chains SGMCCUL1, writes unit number to WRKDPT.
   - If blank, sets MCRSEU='N'.

7. **CL post-RPG**: If CANCOD='CANCEL', calls ZAPMBR for WRKDLC and WRKDPT, then exits.
   If 'ACCEPT': retrieves job queue via MENU16 (option 9322). Submits SST947JQ immediately
   or scheduled. Calls MSGJOBQ. ZAPMBR for both files.

---

## Section 5 -- Screen Format

### SCRN1 (green-screen title: 'Active/Inactive Student By Course Unit')
- School number input (write-protected in multi-select mode)
- Course unit short name input (write-protected in multi-select mode)
- For The Month: YYYYMM (mandatory, defaults to current month)
- Active/Inactive Student status code (with "?" cycling)
- Run at Date: DD/MM/YYYY
- Run at Time: HH:MM:SS

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 02 | Multi-school selection popup (SST632) |
| Cmd 04 | Multi-course unit selection popup (SST633) |
| Cmd 07 | Accept and submit batch job |

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Logical File | Access |
|---|---|---|---|
| Course Unit Master | SGMCCU | SGMCCUL1 | Input (validation and work file write) |
| Course Code Master | SGMCCT | -- | Input (course base validation) |
| School Location | TBLSTR | -- | Input (school validation) |
| Fee Record Status Reference | (TBLF03/TBLF04) | -- | Lookup (SZSTSF table) |
| Work File -- Schools | WRKDLC | -- | Update (member-based) |
| Work File -- Course Units | WRKDPT | -- | Update (member-based) |
| System Control | MENUCTL | -- | Input (UC) |
| Menu Profile | MENUPRF | -- | Input |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SST632 | Multi-school selection popup |
| SST633 | Multi-course unit selection popup |
| SGM527 | School number access validation |
| TBLF03 | First valid status code lookup (for "?" cycling) |
| TBLF04 | Status code description lookup (SZSTSF) |
| MBRGET | Allocate work file member (CL) |
| ADDMBR | Add member to WRKDPT and WRKDLC (CL) |
| ZAPMBR | Delete work file members (CL) |
| MENU16 | Retrieve job queue from system options |
| MSGJOBQ | Show job queued confirmation |
| SST947JQ | Batch report program (not staged) |
| DATE10 | Century-aware system date (CTLSRC) |
| DAT507 | Date format conversion |
| DATGET, DATCHG, DAT505, DAT506, SGM525, IDATE | Date utilities |

---

## Section 8 -- Business Rules

*Full rules in SST946-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | No SGM580 school auth; central admin tool |
| BR-002 | School number is optional; validated via SGM527 if entered |
| BR-003 | Cmd 02 opens SST632 multi-school popup |
| BR-004 | Course unit filter is optional; validates against SGMCCUL1 and SGMCCT |
| BR-005 | Cmd 04 opens SST633 multi-course unit popup |
| BR-006 | For The Month is mandatory (YYYYMM) |
| BR-007 | Month must be valid YYYYMM |
| BR-008 | Student status filter with "?" cycling via TBLF03 |
| BR-009 | Immediate or scheduled batch submission |
| BR-010 | Run date and time validation |
| BR-011 | Job queue from option code 9322 (not standard 8228) |
| BR-012 | Batch program is SST947JQ |
| BR-013 | Both WRKDLC and WRKDPT cleaned up on cancel |

---

## Section 9 -- User Stories (Summary)

*Full stories in SST946-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Submit the student activity report |
| US-002 | Filter by school number |
| US-003 | Select multiple schools via Cmd 02 (SST632) |
| US-004 | Filter by course unit short name |
| US-005 | Select multiple course units via Cmd 04 (SST633) |
| US-006 | Enter the enrolment month (mandatory) |
| US-007 | Filter by student activity status with "?" cycling |
| US-008 | Schedule report for a future time |
| US-009 | Cancel; both work files are cleaned up |

---

## Section 10 -- Modification History

| Date | Author | Description |
|---|---|---|
| 18 May 2012 | Janice Tay | Initial program and CL created |

---

## Section 11 -- Known Gaps

1. Error messages ERR,3 ("At least one report must be selected") and ERR,4 ("Please use X only")
   are defined in the error array but are not referenced in any active code path. Carry-over
   from template.
2. System options code 9322 (not 8228) used for job queue -- different queue than other modules.
3. SST947JQ batch program not staged; report format and content unknown.
4. MBRGET/ADDMBR/ZAPMBR marked "Not found" per project rules.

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
    A[User opens menu option] --> B[SST946CL: MBRGET and ADDMBR for WRKDPT and WRKDLC]
    B --> C[Call SST946 RPG]
    C --> D[INIT: Default For The Month to current YYYYMM]
    D --> E[Display SCRN1]
    E --> F{User action}
    F -- Cmd01 --> G[Set CANCOD CANCEL and return]
    G --> H[CL: ZAPMBR for WRKDLC and WRKDPT and exit]
    F -- Cmd02 --> I[Call SST632 school popup]
    I --> E
    F -- Cmd04 --> J[Call SST633 course unit popup]
    J --> E
    F -- Cmd07 --> K{Validate school and course unit}
    K -- Invalid --> E
    K -- Valid --> L{Validate month and status}
    L -- Invalid --> E
    L -- Valid --> M{Validate schedule date and time}
    M -- Invalid --> E
    M -- Valid --> N[WRTDTA: Write to WRKDLC and WRKDPT]
    N --> O[Set CANCOD ACCEPT and return]
    O --> P[CL: Retrieve job queue via MENU16 option 9322]
    P --> Q{Schedule date provided}
    Q -- No --> R[SBMJOB SST947JQ immediately]
    Q -- Yes --> S[SBMJOB SST947JQ with SCDDATE and SCDTIME]
    R --> T[Call MSGJOBQ confirmation]
    S --> T
    T --> H
```

---

## Section 14 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SST946CL --> MBRGET
    SST946CL --> ADDMBR
    SST946CL --> SST946
    SST946CL --> MENU16
    SST946CL --> SST947JQ
    SST946CL --> MSGJOBQ
    SST946CL --> ZAPMBR
    SST946 --> SST632
    SST946 --> SST633
    SST946 --> SGM527
    SST946 --> TBLF03
    SST946 --> TBLF04
    SST946 --> DATE10
    SST946 --> DAT507
    SST946 --> DATGET
    SST946 --> DATCHG
    SST946 --> DAT505
    SST946 --> DAT506
    SST946 --> SGM525
    SST946 --> IDATE
```

---

## Section 15 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SST946-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SST946-User-Stories.md) |
| ERD | COMPLETE (SST946-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
