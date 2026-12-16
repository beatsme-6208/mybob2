# SPM854 -- Course Income Extract and Download
## Complete Functional Specification

**S No:** 35 | **Called Program:** SPM854CL | **Module Type:** Batch Report Submission
**Document Standard:** v2 Business View | **Date:** December 2026
**Source Files:** SPM854CL.clp, SPM854.rpg, SPM854FM.dspf

---

## Section 1 -- Module Overview

The Course Income Extract and Download screen is the submission interface for the course income
extract batch job. The user enters a reporting month (YYYYMM) and optionally schedules the job
to run at a future date and time. Before the screen is shown, the system verifies that the
logged-in user has an email address in the employee master. The actual data extraction and file
generation is performed by the batch program SPM855JQ, which is submitted to a job queue
determined by system option code 8228.

---

## Section 2 -- Source Component Summary

| Component | File | Lines | Purpose |
|---|---|---|---|
| CL Controller | SPM854CL.clp | 61 | Retrieves job queue from MENU16, submits SPM855JQ immediately or scheduled |
| RPG Selection Screen | SPM854.rpg | 280 | SCRN1 display, all validation, returns REPYM + schedule parameters to CL |
| Display File | SPM854FM.dspf | 71 | Single SCRN1 format with extract month, run date, run time |

**Note:** The RPG source header references program name "SPM826" -- this is a copy-forward
artifact. The compiled program is SPM854.

---

## Section 3 -- Entry Parameters (CL to RPG)

| Parameter | Type | Description |
|---|---|---|
| WREPYM | DEC(6) | Report month in YYYYMM format (returned from RPG to CL) |
| WRUNDT | DEC(6) | Scheduled run date (returned from RPG) |
| WRUNTM | DEC(6) | Scheduled run time (returned from RPG) |
| CANCOD | CHAR(2) | Cancel code: 'KA' = cancel, 'KG' = accept |

---

## Section 4 -- Program Flow

### RPG Screen Program (SPM854)

1. Opens MENUCTL, chains user profile for user number.
2. Calls SGM670 to check if the user has an email address. If not, sets ERR,8 and shows
   error on SCRN1 (submission blocked but screen still displayed).
3. Calls DATGET, DATCHG, DAT508, and DAT507 to retrieve and convert the system date.
   Computes current system year/month (WSYSYM) for future-month validation.
4. Displays SCRN1 (START loop). On Cmd 01: sets CANCOD='KA', returns to CL.
5. On Cmd 07 (KG indicator): validates email check, then:
   a. Validates report month not blank (ERR,1).
   b. Validates report month as valid YYYYMM using DAT507 and SGM525 (ERR,2).
   c. Validates year range via DAT506 (ERR shown directly).
   d. Validates report month <= system month (ERR,3).
   e. If schedule date/time provided: validates run date via DAT505, IDATE, DAT506 (ERR,4,5).
   f. Validates run time format (ERR,6,7).
   g. If all pass: sets CANCOD='KG' (via NKG/KG indicator), returns.

### CL Controller (SPM854CL)

1. Calls SPM854 RPG for the selection screen.
2. If CANCOD = 'KA', exits (GOTO END).
3. Calls MENU16 with option code 8228 to retrieve the job queue name.
4. If WRUNDT = 0 (no schedule): submits SPM855JQ immediately with REPYMC as parameter.
5. If WRUNDT != 0: submits SPM855JQ with scheduled date and time.
6. Calls MSGJOBQ with 'SPM855JQ' to show the job queued confirmation message.

---

## Section 5 -- Screen Format

### SCRN1 (green-screen title: 'Course Income Extract and Download')
- SPM854 program ID header, company name, date, time
- Extract Month: YYYYMM numeric input
- Run at Date: DD/MM/YYYY optional input
- Run at Time: HH:MM:SS optional input
- Error message line
- System screen (CTLSCR) footer from MENUCTL

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 07 | Accept selections and submit the batch job |

---

## Section 6 -- Database Files Used

| Entity (Business Name) | Physical File | Access |
|---|---|---|
| System Control | MENUCTL | Input (UC) |
| Menu Profile | MENUPRF | Input |

*The batch program SPM855JQ reads the actual course income data files; those are not visible
from SPM854 source.*

---

## Section 7 -- External Program Calls

| Program | Called By | Purpose |
|---|---|---|
| SGM670 | SPM854 (RPG) | Check if user has email address in employee master |
| DATGET | SPM854 (RPG) | Retrieve system date |
| DATCHG | SPM854 (RPG) | Convert date formats |
| DAT508 | SPM854 (RPG) | Century-aware system date |
| DAT507 | SPM854 (RPG) | Date format conversion |
| DAT505 | SPM854 (RPG) | Parse run date with century |
| DAT506 | SPM854 (RPG) | Validate year range for dates |
| SGM525 | SPM854 (RPG) | Validate DDMMYYYY date format |
| IDATE | SPM854 (RPG) | Validate date in system format |
| MENU16 | SPM854CL (CL) | Retrieve job queue from system options |
| MSGJOBQ | SPM854CL (CL) | Show job queued confirmation message |
| SPM855JQ | SPM854CL (CL) | Batch extract program (not staged) |

---

## Section 8 -- Business Rules

*Full rules in SPM854-Business-Rules-Wiki.md.*

| Rule ID | Summary |
|---|---|
| BR-001 | No SGM580 school auth; access by menu authority only |
| BR-002 | Email address in employee master required (SGM670) before screen shown |
| BR-003 | Report month is mandatory |
| BR-004 | Report month must be valid YYYYMM |
| BR-005 | Report month must be <= current system month |
| BR-006 | Immediate or scheduled batch submission |
| BR-007 | Run date must be valid and not in the past |
| BR-008 | Run time must be valid HHMMSS |
| BR-009 | Job queue retrieved from system options (code 8228) via MENU16 |
| BR-010 | Batch program is SPM855JQ |
| BR-011 | MSGJOBQ called after submission |

---

## Section 9 -- User Stories (Summary)

*Full stories in SPM854-User-Stories.md.*

| Story | Summary |
|---|---|
| US-001 | Submit extract for a specific month |
| US-002 | Email address is mandatory to submit |
| US-003 | Cannot submit for a future month |
| US-004 | Invalid month shows appropriate error |
| US-005 | Schedule the extract for a future date and time |
| US-006 | Cannot schedule with an invalid or past run date |
| US-007 | Cannot schedule with invalid run time |
| US-008 | Return without submitting via Cmd 01 |

---

## Section 10 -- Validation Logic

| Condition | Trigger | Outcome |
|---|---|---|
| Screen displayed | SGM670 email check | Error shown if no email; submission blocked |
| Accept (Cmd 07) | REPYM = 0 | ERR,1 |
| Accept (Cmd 07) | SGM525 date format check | ERR,2 |
| Accept (Cmd 07) | DAT506 year range check | ERR shown from DAT506 |
| Accept (Cmd 07) | REPYM > system YYYYMM | ERR,3 |
| Accept (Cmd 07) | Run date provided but invalid | ERR,4 |
| Accept (Cmd 07) | Run date before current date | ERR,5 |
| Accept (Cmd 07) | Run time = 0 when date given | ERR,6 |
| Accept (Cmd 07) | Run time invalid HHMMSS | ERR,7 |

---

## Section 11 -- Error Messages

| Error | Condition |
|---|---|
| Report month must not be blank | Extract month left empty |
| Report month must be in YYYYMM format | Invalid month value |
| Report month must be less than or equal to system month | Future month selected |
| Invalid Run at Date entered | Date not a valid calendar date |
| Run at Date cannot be before Current Date | Past date entered |
| Run at Time can only be 0 if the Run at Date is blank | Time without date |
| Invalid Run at Time entered | Time out of valid range |
| You do not have email address in employee master | No email found for user |

---

## Section 12 -- Modification History

| Date | Author | Description |
|---|---|---|
| 06 Oct 2004 | Janice Tay | Initial version (written as SPM826, copied to SPM854) |
| 03 Feb 2005 | Janice Tay | CL created (SPM854CL) |
| 03 Dec 2014 | TAYLH | Added email address check (SGM670) |

---

## Section 13 -- Access Control Summary

| Check | Program | Level |
|---|---|---|
| IBM i menu access | Menu system | Profile / group |
| Email address prerequisite | SGM670 (RPG) | Employee master check |
| No school-level SGM580 check | N/A | Not applicable for this module |

---

## Section 14 -- Dependency Map

| Dependency | Type | Availability |
|---|---|---|
| SPM854CL | CL Controller | Available (SCSRC) |
| SPM854 | RPG Screen | Available (SCSRC) |
| SPM855JQ | Batch extract | Not staged (source unknown) |
| SGM670 | Email check | Available (SCSRC) |
| MENU16 | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | Job confirmation | Available (CTLSRC) |
| DAT507, DAT508, DATGET | Date utilities | Available (CTLSRC) |
| DAT505, DAT506, DATCHG | Date utilities | Available (CTLSRC) |
| SGM525 | Date format validation | Available (SCSRC) |
| IDATE | Date validation | Available |
| MENUCTL, MENUPRF | System control | Available |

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
    A[User opens menu option] --> B[SPM854CL calls SPM854 RPG]
    B --> C[RPG: Check email address via SGM670]
    C --> D{Email found}
    D -- No --> E[Show error on SCRN1]
    E --> F[Display SCRN1 with error]
    D -- Yes --> F
    F --> G{User action}
    G -- Cmd01 --> H[Set CANCOD KA and return]
    H --> I[CL: CANCOD is KA so GOTO END]
    G -- Cmd07 --> J{Validate report month}
    J -- Invalid --> F
    J -- Valid --> K{Schedule date provided}
    K -- No --> L[Return REPYM and CANCOD KG to CL]
    K -- Yes --> M{Validate run date and time}
    M -- Invalid --> F
    M -- Valid --> L
    L --> N[CL: Retrieve job queue via MENU16]
    N --> O{Run date = 0}
    O -- Yes --> P[SBMJOB SPM855JQ immediately]
    O -- No --> Q[SBMJOB SPM855JQ with SCDDATE and SCDTIME]
    P --> R[Call MSGJOBQ confirmation]
    Q --> R
    R --> I
    I[End]
```

---

## Section 17 -- Mermaid Source: Component Dependency Graph

```mermaid
flowchart LR
    subgraph CLP [CLP Controller]
        SPM854CL
    end
    subgraph RPG [RPG Screen]
        SPM854
    end
    subgraph Batch [Batch Program]
        SPM855JQ
    end
    subgraph DB [Database Files]
        MENUCTL
        MENUPRF
    end
    subgraph Utils [Utilities]
        SGM670
        MENU16
        MSGJOBQ
        DAT507
        DAT508
        DAT505
        DAT506
        DATGET
        DATCHG
        SGM525
        IDATE
    end
    SPM854CL --> SPM854
    SPM854CL --> MENU16
    SPM854CL --> SPM855JQ
    SPM854CL --> MSGJOBQ
    SPM854 --> SGM670
    SPM854 --> DAT507
    SPM854 --> DAT508
    SPM854 --> DAT505
    SPM854 --> DAT506
    SPM854 --> DATGET
    SPM854 --> DATCHG
    SPM854 --> SGM525
    SPM854 --> IDATE
    SPM854 --> MENUCTL
    SPM854 --> MENUPRF
```

---

## Section 18 -- Mermaid Source: Call Hierarchy

```mermaid
flowchart TD
    SPM854CL --> SPM854
    SPM854CL --> MENU16
    SPM854CL --> MSGJOBQ
    SPM854CL --> SPM855JQ
    SPM854 --> SGM670
    SPM854 --> DAT508
    SPM854 --> DAT507
    SPM854 --> DATGET
    SPM854 --> DATCHG
    SPM854 --> DAT505
    SPM854 --> DAT506
    SPM854 --> SGM525
    SPM854 --> IDATE
```

---

## Section 19 -- Document Completion Status

| Deliverable | Status |
|---|---|
| Business Rules Wiki | COMPLETE (SPM854-Business-Rules-Wiki.md) |
| User Stories | COMPLETE (SPM854-User-Stories.md) |
| ERD | COMPLETE (SPM854-ERD.md) |
| Functional Specification | COMPLETE (this document) |
| Diagrams (fig1-fig4) | PENDING -- render via mermaid.ink |
