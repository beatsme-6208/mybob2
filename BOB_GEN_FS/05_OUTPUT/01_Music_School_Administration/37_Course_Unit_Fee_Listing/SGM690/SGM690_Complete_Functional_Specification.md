# SGM690 -- Course Unit Fee Listing
## Complete Functional Specification

**S No:** 37 | **Called Program:** SGM690CL | **Module Type:** Batch Report Parameter Selection
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SGM690CL.clp, SGM690.rpg, SGM690FM.dspf

---

## Section 1 -- Module Overview

The Course Unit Fee Listing screen collects selection criteria for a batch report that lists
course unit fee information. Users can filter by school number, course unit, activity status,
effective date, and creation date range. Multi-school and multi-course-unit selection is
supported via popup helpers. The report is submitted to a job queue; the actual printing is
done by a batch program. The CL controller uses the MBRGET/ADDMBR/ZAPMBR pattern to pass
selections via temporary work files.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SGM690CL.clp | 32 | Auth via SGM580; calls SGM690; retrieves job queue; submits batch job |
| RPG Selection Screen | SGM690.rpg | ~507 | SCRN1, all validation, writes selections to work files, returns schedule params |
| Display File | SGM690FM.dspf | 121 | Single SCRN1 with school, course unit, filters, schedule date/time |

---

## Section 3 -- Entry Parameters (CL to RPG)

| Parameter | Type | Description |
|---|---|---|
| &INNBR | DEC(5) | User number from SGM580 |
| Returned: MTRNUM | CHAR(1) | Multi-store flag (Y/N) |
| Returned: MCRSEU | CHAR(1) | Multi-course unit flag (Y/N) |
| Returned: WEFFDT, WFCRTD, WTCRTD | DEC(8) | Date filter parameters in YMD format |
| Returned: WFLG | CHAR(1) | Active flag (Y/N/blank) |
| Returned: WRUNDT, WRUNTM | DEC(6) | Schedule date and time |
| Returned: CANCOD | CHAR(8) | 'CANCEL' = cancel, 'ACCEPT' = submit |

---

## Section 4 -- Program Flow

1. **CL Controller** (`SGM690CL`): Retrieves user profile. Calls SGM580 (MINLVL=1,
   PRGNM='SGM690'). If denied, exits. Otherwise calls SGM690.

2. **RPG INIT Subroutine**: Opens MENUCTL, chains user profile. Calls DATGET, DATCHG, DAT508,
   DAT507 for system date. Sets default flags (WFLG blank = all active).

3. **Main Loop** (START): Displays SCRN1. Processes:
   - Cmd 01 (KA): exit.
   - Cmd 02 (KB): calls SST632 school selection popup; sets MTRNUM='Y' or clears.
   - Cmd 04 (KD): calls SST633 course unit selection popup; sets MCRSEU='Y' or clears.
   - Validates school via CHKSTR subroutine (SGM527).
   - Validates course unit via CHKCRU subroutine.
   - Validates effective date, creation date range via DAT507, SGM525, DAT506.
   - Validates schedule date and time.
   - On Cmd 07 (KG): calls WRTDTA subroutine, sets CANCOD='ACCEPT', returns to CL.

4. **CHKSTR Subroutine**: If school number non-zero, chains TBLSTR for school name, calls
   SGM527 to verify user access.

5. **CHKCRU Subroutine**: If course unit short name non-blank, chains SGMCCUL1 for description.

6. **WRTDTA Subroutine**: If not multi-select mode and course short name entered, chains
   SGMCCTL1, writes course number to WRKDPT. If blank, writes all course numbers from
   SGMCCTL1 (full table scan) to WRKDPT.

7. **CL post-RPG**: Retrieves job queue via MENU16. Submits batch job immediately or
   scheduled. Calls MSGJOBQ. Calls ZAPMBR for WRKDLC and WRKDPT cleanup.

---

## Section 5 -- Screen Format

### SCRN1 (green-screen title: 'Print Course Unit Fee Listing')
- School number input (write-protected in multi-select mode)
- Course unit short name input (write-protected in multi-select mode)
- All Active Records: Y / N / Blank
- Effective Date From: DD/MM/YYYY
- Creation Date From / To: DD/MM/YYYY
- Run at Date and Run at Time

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
| Course Code Master | SGMCCT | SGMCCTL1 | Input (all courses if no filter) |
| School Location | TBLSTR | -- | Input |
| Work File -- Course Units | WRKDPT | -- | Update (write selected units) |
| Work File -- Schools | WRKDLC | -- | Update (write selected schools) |
| System Control | MENUCTL | -- | Input (UC) |

---

## Section 7 -- External Program Calls

| Program | Purpose |
|---|---|
| SGM580 | School access control (CL) |
| SST632 | Multi-school selection popup |
| SST633 | Multi-course unit selection popup |
| SGM527 | School number access validation |
| MBRGET | Allocate work file member (CL) |
| ADDMBR | Add member to work file (CL) |
| ZAPMBR | Delete work file member (CL) |
| MENU16 | Retrieve job queue from system options |
| MSGJOBQ | Show job queued confirmation |
| DAT507, DAT508, DATGET, DATCHG | Date utilities |
| DAT505, DAT506, SGM525, IDATE | Date validation utilities |

---

## Section 8 -- Business Rules

*Full rules in SGM690-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required |
| BR-002 | School number is optional; 0 = all authorised schools |
| BR-003 | Cmd 02 enables multi-school selection via SST632 |
| BR-004 | Course unit short name is optional; Cmd 04 for multi-select via SST633 |
| BR-005 | Active flag: Y=active only, N=inactive only, blank=all |
| BR-006 | Effective date filter is optional |
| BR-007 | Creation date range filter is optional |
| BR-008 | Immediate or scheduled batch submission |
| BR-009 | Run date and time validation |
| BR-010 | Job queue from system options via MENU16 |
| BR-011 | Selections written to WRKDLC and WRKDPT before submission |

---

## Section 9 -- User Stories (Summary)

*Full stories in SGM690-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Submit course unit fee listing report |
| US-002 | Filter by school number |
| US-003 | Select multiple schools via Cmd 02 popup |
| US-004 | Filter by course unit short name |
| US-005 | Select multiple course units via Cmd 04 popup |
| US-006 | Filter by activity status (Y/N/blank) |
| US-007 | Filter by effective date and creation date range |
| US-008 | Schedule the report for a future time |
| US-009 | Cancel without submitting |

---

## Section 10 -- Modification History

| Date | Author | Description |
|---|---|---|
| (original date unknown) | TRACY | Initial screen formats and program structure |
| 25 Apr 2016 | TAYLH | Last DSPF update (V7R1 tools); added multi-school and multi-unit support |

---

## Section 11 -- Known Gaps

- The batch report program submitted by the CL is not explicitly named in the available
  source. SGM690 RPG builds work files and returns; the batch program call is in the CL
  but not visible in the staged CL source (the CL is 32 lines and does not show SBMJOB).
  This needs live source investigation.
- MBRGET/ADDMBR/ZAPMBR are "Not found" per project rules.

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
    A[User opens menu option] --> B[SGM690CL: Retrieve user profile]
    B --> C[Call SGM580 auth check]
    C --> D{Access OK}
    D -- No --> E[Return to menu]
    D -- Yes --> F[Call SGM690 RPG]
    F --> G[Display SCRN1 selection screen]
    G --> H{User action}
    H -- Cmd01 --> E
    H -- Cmd02 --> I[Call SST632 multi-school popup]
    I --> G
    H -- Cmd04 --> J[Call SST633 multi-unit popup]
    J --> G
    H -- Cmd07 --> K{Validate all fields}
    K -- Invalid --> G
    K -- Valid --> L[WRTDTA: Write selections to WRKDPT]
    L --> M[Return ACCEPT to CL]
    M --> N[CL: Retrieve job queue via MENU16]
    N --> O[CL: Submit batch report job]
    O --> P[Call MSGJOBQ confirmation]
    P --> Q[ZAPMBR cleanup work files]
    Q --> E
```

---

## Section 14 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SGM690CL --> SGM580
    SGM690CL --> SGM690
    SGM690CL --> MBRGET
    SGM690CL --> ADDMBR
    SGM690CL --> MENU16
    SGM690CL --> MSGJOBQ
    SGM690CL --> ZAPMBR
    SGM690 --> SST632
    SGM690 --> SST633
    SGM690 --> SGM527
    SGM690 --> DAT507
    SGM690 --> DAT508
    SGM690 --> DATGET
    SGM690 --> DATCHG
    SGM690 --> DAT505
    SGM690 --> DAT506
    SGM690 --> SGM525
    SGM690 --> IDATE
```

---

## Section 15 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SGM690-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SGM690-User-Stories.md) |
| ERD | COMPLETE (SGM690-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
