# SRM531 — Studio Occupancy Summary Download: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Occupancy Summary Download  
**Primary Program:** SRM531  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Occupancy Summary Download module allows school staff to generate a summary download of studio occupancy data for a specified report month. The user selects schools and then, for each accepted school, confirms per-store selections. Each accepted store triggers an individual background batch job. If at least one store's job is submitted, a job queued notification is sent. The module uses no program-level authentication — access is controlled at the menu level.

| Source File | Type | Purpose |
|---|---|---|
| SRM531CL.clp | CL | Entry controller — allocates WRKDLC, calls RPG |
| SRM531.rpg | RPG | Interactive screen — report month entry and school selection |
| SRM531FM.dspf | DDS | Display file — parameter entry screen |
| SRM532.rpg | RPG | Per-store confirmation helper |
| SRM533.rpg | RPG | Batch report generation program |
| SRM533JQ.clp | CL | Batch job queue wrapper for SRM533 |
| SRM534.rpg | RPG | Supporting batch program |
| SRM535.rpg | RPG | Supporting batch program |
| SRM535JQ.clp | CL | Batch job queue wrapper for SRM535 |

---

## Section 2: Program Overview

| Attribute | SRM531CL | SRM531 | SRM532 | SRM533 |
|---|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 25/02/2020 | 25/02/2020 | 25/02/2020 | 25/02/2020 |
| Author | Janice Tay | Janice Tay | — | — |
| Purpose | Allocate WRKDLC; call SRM531 | Report month entry; school multi-select; per-store loop; batch submit | Per-store selection confirmation | Batch summary generation |
| Entry Parameters | None | WRKDLC member name | Store code, report month | Report month, store code |
| External Calls | MBRGET, ADDMBR, SRM531 | SST632, SRM532 (loop), MENU16, SBMJOB, MSGJOBQ, ZAPMBR | — | — |

---

## Section 3: Functional Specification

### 3.1 Work File Allocation (SRM531CL)

| Field | Description |
|---|---|
| Function Name | Allocate WRKDLC Work File |
| Trigger | Program entry |
| Processing | 1. Calls MBRGET to allocate a unique member in WRKDLC. 2. Calls ADDMBR to create the member. 3. Calls SRM531 with the WRKDLC member name. Note: only WRKDLC is allocated (no WRKDPT — no school work file needed; school selection goes through SST632 directly). |
| Programs Called | MBRGET, ADDMBR, SRM531 |

### 3.2 Parameter Entry and School Selection (SRM531)

| Field | Description |
|---|---|
| Function Name | Report Month Entry and School Loop |
| Trigger | Called from SRM531CL |
| Processing | 1. User enters Report Month (YYYYMM) — mandatory. 2. User calls SST632 to select one or more schools. 3. For each accepted school, the program enters a LOOP calling SRM532 for per-store confirmation. SRM532 presents store-level options for the school. 4. For each store confirmed by SRM532 as accepted: SBMJOB submits SRM533JQ to the batch job queue (from MENU16 option 9322) with the report month and store code. Sets RUNC='Y' (at least one job submitted). 5. After processing all stores for all schools, if RUNC='Y', MSGJOBQ sends a notification. |
| Files Used | SGMCLSL5 (read), TBLSTR (read), TBLSTX (read), MENUCTL (read), MENUPRF (read), WRKDLC (write) |
| Programs Called | SST632, SRM532, MENU16, SBMJOB, MSGJOBQ |

### 3.3 Per-Store Confirmation (SRM532)

| Field | Description |
|---|---|
| Function Name | Store-Level Acceptance |
| Trigger | Called once per store from the LOOP in SRM531 |
| Processing | Presents a confirmation screen for the specified store. User accepts or rejects the store for inclusion in the batch run. Returns acceptance flag to SRM531. |

### 3.4 Cancel / Cleanup

| Field | Description |
|---|---|
| Function Name | Cancel and Release Work File |
| Trigger | User exits or no schools selected |
| Processing | ZAPMBR releases the WRKDLC member. If RUNC remains 'N' (no jobs submitted), MSGJOBQ is not called. |
| Programs Called | ZAPMBR |

### 3.5 Batch Report Execution (SRM533)

| Field | Description |
|---|---|
| Function Name | Generate Studio Occupancy Summary |
| Trigger | SRM533JQ submitted via SBMJOB for each accepted store |
| Processing | Runs in the background. Generates summary studio occupancy data for the specified report month and store code. |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Work File Allocator | Allocate WRKDLC member | — | WRKDLC member name | MBRGET, ADDMBR |
| Parameter Screen | Month entry; school selection; per-store loop | Report month, school/store selections | Batch jobs submitted | SST632, SRM532, MENU16, SBMJOB, MSGJOBQ |
| Per-Store Confirm | Accept or reject each store for inclusion | Store code, report month | Acceptance flag | — |
| Cleanup | Release WRKDLC on exit | WRKDLC member name | Member released | ZAPMBR |
| Batch Report | Generate monthly summary per store | Report month, store code | Report output | — |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[User launches SRM531 from menu] --> B[SRM531CL: Allocate WRKDLC via MBRGET and ADDMBR]
    B --> C[Call SRM531]
    C --> D[User enters Report Month YYYYMM]
    D --> E[User calls SST632 to select schools]
    E --> F[For each selected school - enter LOOP]
    F --> G[Call SRM532 for per-store confirmation]
    G --> H{Store accepted}
    H -- Yes --> I[SBMJOB: submit SRM533JQ with month and store]
    I --> J[Set RUNC = Y]
    J --> F
    H -- No --> F
    F -- All schools processed --> K{RUNC = Y}
    K -- Yes --> L[MSGJOBQ: notify user]
    K -- No --> M[No notification]
    L --> N[ZAPMBR: release WRKDLC]
    M --> N
    N --> Z[Exit to menu]
    I -.->|Batch| O[SRM533JQ - SRM533]
    O --> P[Generate summary for month and store]
```

### Numbered Workflow

1. User launches SRM531 from the menu.
2. SRM531CL allocates a unique WRKDLC member via MBRGET and ADDMBR.
3. SRM531 is called.
4. User enters the Report Month in YYYYMM format.
5. User calls SST632 to select one or more schools.
6. For each selected school, the program loops through stores by calling SRM532.
7. SRM532 presents a per-store confirmation prompt. If the user accepts, SBMJOB submits SRM533JQ to the batch job queue (MENU16 option 9322) with the report month and store code, and RUNC is set to 'Y'.
8. After all schools and stores are processed, if RUNC='Y' (at least one job submitted), MSGJOBQ sends a notification.
9. ZAPMBR releases the WRKDLC member.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| User accepts a store in SRM532 | SBMJOB submits SRM533JQ for that store; RUNC set to 'Y' |
| User rejects a store in SRM532 | No job submitted for that store; loop continues |
| RUNC = 'Y' at end of loop | MSGJOBQ notification sent |
| RUNC = 'N' at end | No notification sent |
| User cancels without selecting any stores | ZAPMBR cleanup; no jobs submitted; no notification |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| RUNC flag | 'N' | Program entry | No jobs yet submitted |
| RUNC flag | 'Y' | First SBMJOB success | At least one job queued |
| WRKDLC | Allocated | SRM531CL | Active during session |
| WRKDLC | Released | ZAPMBR on exit | Member cleared |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | The report month is a mandatory YYYYMM input; no submission occurs without it. | SRM531 — parameter screen |
| BR-002 | Individual batch jobs are submitted per store, not per school — allowing finer-grained background scheduling. | SRM531 — SBMJOB loop per store |
| BR-003 | A job queued notification is only sent if at least one store was accepted and at least one SBMJOB was submitted (RUNC='Y'). | SRM531 — RUNC flag check |
| BR-004 | Access to this module is controlled at the menu level only — no program-level SGM580 authentication. | SRM531 — no SGM580 call |
| BR-005 | The WRKDLC temporary work member is always released on exit, regardless of whether jobs were submitted. | SRM531CL / SRM531 — ZAPMBR cleanup |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Report month | Mandatory YYYYMM | Blank input blocked |
| Store acceptance | Confirmed per-store via SRM532 | Rejected stores excluded from batch |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Occupancy Summary | Aggregated studio usage for a month and store | Store code, report month, occupancy counts | SGMCLSL5 (batch) |
| School / Store | Location hosting studio sessions | Store code, store name, store type | TBLSTR, TBLSTX |
| Work File — Course/Location | Temporary file for selection tracking | Member name | WRKDLC |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMCLSL5 | LF | Yes | No | No | No | Studio occupancy logical view — batch source |
| TBLSTR | PF | Yes | No | No | No | Store table |
| TBLSTX | PF | Yes | No | No | No | Extended store information |
| MENUCTL | PF | Yes | No | No | No | Menu navigation |
| MENUPRF | PF | Yes | No | No | No | User identity |
| WRKDLC | Work PF | Yes | Yes | No | No | Temporary — selection tracking |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM531CL | Program launch |
| 2 | MBRGET | SRM531CL | WRKDLC member name |
| 3 | SRM531CL | SRM531 | WRKDLC member name |
| 4 | User input | SRM531 | Report Month (YYYYMM) |
| 5 | SST632 | SRM531 | Selected school codes |
| 6 | SRM532 | SRM531 | Per-store acceptance flag |
| 7 | MENU16 | SRM531 | Job queue name |
| 8 | SRM531 | SBMJOB | SRM533JQ, report month, store code, job queue |
| 9 | SBMJOB | Job queue | Batch job per store |
| 10 | SRM533JQ | SRM533 | Report month, store code |
| 11 | SRM533 | Report output | Studio occupancy summary |

---

## Section 13: User Interface Analysis

### Parameter Screen (SRM531FM — green-screen title: 'STUDIO OCCUPANCY SUMMARY DOWNLOAD')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Report Month | Numeric YYYYMM | Input | Period for the summary report (mandatory) |
| School Selection | Alphanumeric | Input (via SST632) | Multi-select school helper |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Cancel — clean up and exit |
| F12 | Return to previous screen |
| Enter | Confirm and proceed |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Studio Occupancy Summary | Batch job SRM533JQ (one per store) | SRM533 | Studio occupancy summary for the specified month and store |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| MBRGET | SRM531CL | Allocate work member | Work file name |
| ADDMBR | SRM531CL | Create work member | Work file, member name |
| ZAPMBR | SRM531 | Release work member | Work file, member name |
| SST632 | SRM531 | Multi-select school | Returns selected schools |
| SRM532 | SRM531 | Per-store confirmation | Store code, report month |
| MENU16 | SRM531 | Get job queue for option 9322 | Returns job queue name |
| SBMJOB | SRM531 | Submit per-store batch job | SRM533JQ, report month, store code |
| MSGJOBQ | SRM531 | Notify user (if RUNC='Y') | No specific message text confirmed |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified. RUNC flag prevents spurious notifications. ZAPMBR cleanup ensures work files are not orphaned.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | Menu profile | No program-level SGM580 authentication — menu controls access |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SRM531CL |
| 1 | SRM531CL | Menu | MBRGET, ADDMBR, SRM531 |
| 2 | SRM531 | SRM531CL | SST632, SRM532, MENU16, SBMJOB, MSGJOBQ, ZAPMBR |
| 3 | SRM533JQ | SBMJOB (batch, per store) | SRM533 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM531CL
    SRM531CL --> MBRGET[MBRGET Work Alloc]
    SRM531CL --> ADDMBR[ADDMBR Member Create]
    SRM531CL --> SRM531[SRM531 Param Screen]
    SRM531 --> SST632[SST632 School Select]
    SRM531 --> SRM532[SRM532 Store Confirm]
    SRM531 --> MENU16[MENU16 Job Queue]
    SRM531 --> SBMJOB[SBMJOB Submit per Store]
    SRM531 --> MSGJOBQ[MSGJOBQ Notify]
    SRM531 --> ZAPMBR[ZAPMBR Cleanup]
    SBMJOB -.->|batch per store| SRM533JQ[SRM533JQ Batch CL]
    SRM533JQ --> SRM533[SRM533 Summary Report]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM531CL | MBRGET, ADDMBR, SRM531 |
| SRM531 | SST632, SRM532, MENU16, SBMJOB, MSGJOBQ, ZAPMBR, SGMCLSL5, TBLSTR, TBLSTX, MENUCTL, MENUPRF, WRKDLC |
| SRM533 | Studio occupancy data files |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM531FM | Parameter entry; school and store selection |
| Business Logic | SRM531, SRM532 | Month/school/store selection; per-store batch submission loop |
| Validation | RUNC flag | Prevents notification if no jobs submitted |
| Data Access | SGMCLSL5, TBLSTR, TBLSTX, MENUCTL, MENUPRF, WRKDLC | Reference and temporary file access |
| Batch Execution | SRM533JQ, SRM533 | Per-store background summary generation |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM531-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Job queue from MENU16 option 9322
- RUNC flag 'Y'/'N' pattern

**Obsolete Techniques:**
- OPM RPG fixed-format source
- MBRGET/ADDMBR/ZAPMBR work file management pattern
- Per-store loop using SBMJOB — high job count if many stores

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SGMCLSL5 | LF | Available | Studio occupancy logical view |
| TBLSTR | PF | Available | Store table |
| TBLSTX | PF | Available | Extended store info |
| MENUCTL | PF | Available (CTLSRC) | Menu navigation |
| MENUPRF | PF | Available (CTLSRC) | Menu user profile |
| WRKDLC | Work PF | Available | Temporary work file |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| MBRGET | CL/RPG | Not found | Library unknown |
| ADDMBR | CL/RPG | Not found | Library unknown |
| ZAPMBR | CL/RPG | Not found | Library unknown |
| SST632 | RPG | Available (SCSRC) | School multi-select |
| SRM532 | RPG | Available | Per-store confirmation |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |
| MSGJOBQ | RPG | Available (CTLSRC) | Job notification |
| SRM533 | RPG | Available | Batch summary report |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM531FM | DSPF | Available | Parameter entry screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 8 | 5 | 3 (MBRGET, ADDMBR, ZAPMBR) |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |
