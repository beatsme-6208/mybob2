# SRM537 — Studio Occupancy Download By Month: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Occupancy Download By Month  
**Primary Program:** SRM537  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Occupancy Download By Month module allows school staff to generate a downloadable studio occupancy report filtered by a period range (from month to month, in YYYYMM format). The user selects schools and optionally filters by course code. Email delivery is mandatory — the system checks for a valid user email before allowing the download. The report job is submitted to a background batch queue. This is the monthly-period equivalent of the Studio Occupancy Listing (SRM515).

| Source File | Type | Purpose |
|---|---|---|
| SRM537CL.clp | CL | Entry controller — allocates work files, checks email, calls RPG |
| SRM537.rpg | RPG | Interactive parameter screen — period range, school/course selection |
| SRM537FM.dspf | DDS | Display file — parameter entry screen |
| SRM538.rpg | RPG | Batch report orchestrator |
| SRM538JQ.clp | CL | Batch job queue wrapper |
| SRM539.rpg | RPG | Batch report generation program |

---

## Section 2: Program Overview

| Attribute | SRM537CL | SRM537 | SRM538 / SRM539 |
|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 18/09/2026 | 18/09/2026 | 18/09/2026 |
| Author | Janice Tay | Janice Tay | — |
| Purpose | Allocate work files; check user email; call SRM537 | Period range entry; school/course selection; submit batch | Batch orchestrator and report generation |
| Entry Parameters | None | WRKDPT, WRKDLC | Period from, period to, school/course selections |
| External Calls | MBRGET, ADDMBR, SGM670, SRM537 | SST632, SST640, MENU16, SBMJOB, MSGJOBQ | — |

---

## Section 3: Functional Specification

### 3.1 Work File Allocation (SRM537CL)

| Field | Description |
|---|---|
| Function Name | Allocate Work Files and Check Email |
| Trigger | Program entry |
| Processing | 1. Calls MBRGET and ADDMBR to allocate a unique member in WRKDPT (school selections). 2. Calls MBRGET and ADDMBR to allocate a unique member in WRKDLC (course selections). 3. Calls SGM670 to verify the current user has a registered email address. If no email, the program exits immediately — download is blocked. 4. Calls SRM537 with the two work file member names. |
| Programs Called | MBRGET, ADDMBR, SGM670, SRM537 |

### 3.2 Parameter Entry Screen (SRM537)

| Field | Description |
|---|---|
| Function Name | Parameter Entry |
| Trigger | Called from SRM537CL |
| Processing | 1. User enters Period From (YYYYMM) and Period To (YYYYMM). Both are mandatory. 2. User calls SST632 to multi-select school locations; selections written to WRKDPT. 3. User optionally calls SST640 (filtered by SGMCCTL1 course list) to select course codes; selections written to WRKDLC. 4. On confirmation, retrieves the target job queue from MENU16 option 9322. 5. Submits SRM538JQ to the job queue via SBMJOB with period from/to, work file names, and selection data. 6. Sends notification via MSGJOBQ with message 'Studio_Mth'. |
| Files Used | WRKDPT (write), WRKDLC (write), TBLSTR (read), MENUCTL (read), MENUPRF (read), SGMCCTL1 (read) |
| Programs Called | SST632, SST640, MENU16, SBMJOB, MSGJOBQ |

### 3.3 Cancel / Cleanup

| Field | Description |
|---|---|
| Function Name | Cancel and Release Work Files |
| Trigger | User presses F3 or F12 on the parameter screen |
| Processing | DLTOVR *ALL followed by ZAPMBR for WRKDPT and WRKDLC members. No job is submitted. |
| Programs Called | ZAPMBR |

### 3.4 Batch Report Execution (SRM538 / SRM539)

| Field | Description |
|---|---|
| Function Name | Batch Monthly Report Generation |
| Trigger | SRM538JQ runs in the background after SBMJOB |
| Processing | SRM538 orchestrates the report run for the specified period range. It calls SRM539 to produce the actual report output based on the school and course selections in the work files. |
| Programs Called | SRM539 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Work File Allocator | Allocate work members; block if no email | — | WRKDPT, WRKDLC member names | MBRGET, ADDMBR, SGM670 |
| Parameter Screen | Collect period range, schools, courses | Period from/to, school/course lists | Batch job submitted | SST632, SST640, MENU16, SBMJOB, MSGJOBQ |
| Cleanup | Release work files on cancel | Work member names | Work files cleared | ZAPMBR |
| Batch Report Engine | Generate monthly occupancy download | Period from/to, WRKDPT, WRKDLC | Report output | SRM539 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[User launches SRM537 from menu] --> B[SRM537CL: Allocate WRKDPT via MBRGET and ADDMBR]
    B --> C[SRM537CL: Allocate WRKDLC via MBRGET and ADDMBR]
    C --> D[SRM537CL: Check user email via SGM670]
    D --> E{Email found}
    E -- No --> Z[Exit - download blocked]
    E -- Yes --> F[Display parameter screen]
    F --> G[User enters Period From and Period To YYYYMM]
    G --> H[User calls SST632 to select schools]
    H --> I{Course filter}
    I -- Yes --> J[User calls SST640 to select courses]
    I -- No --> K[Proceed without course filter]
    J --> L{Confirm or Cancel}
    K --> L
    L -- Cancel --> M[DLTOVR + ZAPMBR cleanup]
    M --> Z
    L -- Confirm --> N[Get job queue from MENU16 option 9322]
    N --> O[SBMJOB: submit SRM538JQ to batch]
    O --> P[MSGJOBQ: notify Studio_Mth]
    P --> Z
    O -.->|Batch| Q[SRM538: call SRM539]
    Q --> R[SRM539: generate monthly report output]
```

### Numbered Workflow

1. User launches SRM537 from the menu.
2. SRM537CL allocates unique work members (WRKDPT and WRKDLC) using MBRGET and ADDMBR.
3. SGM670 checks the user's email. If no email is registered, the program exits — download blocked.
4. The parameter screen is displayed.
5. User enters Period From and Period To in YYYYMM format (both mandatory).
6. User calls SST632 to select one or more schools; selections written to WRKDPT.
7. Optionally, user calls SST640 to select course codes (filtered by SGMCCTL1); selections written to WRKDLC.
8. On confirmation, MENU16 option 9322 provides the target job queue.
9. SBMJOB submits SRM538JQ to the queue with period from/to, work file names, and selections.
10. MSGJOBQ sends notification 'Studio_Mth'.
11. On cancel: DLTOVR *ALL + ZAPMBR releases work files.
12. In batch: SRM538 calls SRM539 to generate the monthly report output.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGM670 returns no email | Program exits — download blocked |
| Period From or Period To blank | Submission blocked (confirmed from source) |
| Course filter not required | SST640 skipped; all courses included |
| User cancels | DLTOVR *ALL + ZAPMBR cleanup; no job submitted |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Work files | Not allocated | Before SRM537CL | Allocated via MBRGET/ADDMBR |
| Email check | Unknown | Program entry | SGM670 evaluates; block or proceed |
| Job status | Not submitted | Parameter screen | SBMJOB submits |
| Work files | Active | During session | ZAPMBR clears on cancel |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | A registered email address is mandatory before the monthly download can proceed. | SRM537CL — SGM670 email check |
| BR-002 | Period range (Period From and Period To) must be specified in YYYYMM format; both are mandatory. | SRM537 — parameter screen validation |
| BR-003 | School selection via SST632 is mandatory. | SRM537 — SST632 call |
| BR-004 | Course code selection via SST640 is optional. | SRM537 — SST640 optional |
| BR-005 | The batch job is submitted to the queue retrieved from MENU16 option 9322. | SRM537 — SBMJOB |
| BR-006 | On cancellation, all temporary work file members are cleaned up via ZAPMBR. | SRM537 — cancel path |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User email | SGM670 returns no email | Blocked — program exits |
| Period From | Mandatory YYYYMM | Blank input blocked |
| Period To | Mandatory YYYYMM | Blank input blocked |
| Period range | Period From must not exceed Period To | Confirmed from source |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Occupancy Schedule | Monthly studio usage records | Store, course, student, booking mode, period, charge | SGMSTCL4/5/6 (batch) |
| School / Store | Location hosting studio sessions | Store code, store name | TBLSTR |
| Course | Course filter for studio activity | Course code | SGMCCTL1 |
| Work File — School | Temporary school selection | Member name, school codes | WRKDPT |
| Work File — Course | Temporary course selection | Member name, course codes | WRKDLC |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| WRKDPT | Work PF | Yes | Yes | No | No | Temporary — school selection |
| WRKDLC | Work PF | Yes | Yes | No | No | Temporary — course selection |
| TBLSTR | PF | Yes | No | No | No | Store table |
| MENUCTL | PF | Yes | No | No | No | Menu navigation |
| MENUPRF | PF | Yes | No | No | No | User identity |
| SGMCCTL1 | LF | Yes | No | No | No | Course list for SST640 filter |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM537CL | Program launch |
| 2 | MBRGET | SRM537CL | Work member names |
| 3 | SGM670 | SRM537CL | Email check result |
| 4 | SRM537CL | SRM537 | WRKDPT, WRKDLC member names |
| 5 | User input | SRM537 | Period From, Period To |
| 6 | SST632 | SRM537 | Selected schools → WRKDPT |
| 7 | SST640 | SRM537 | Selected courses → WRKDLC |
| 8 | MENU16 | SRM537 | Job queue name |
| 9 | SRM537 | SBMJOB | SRM538JQ, periods, work files |
| 10 | SBMJOB | Job queue | Batch job submitted |
| 11 | SRM538 | SRM539 | Period range, selections |
| 12 | SRM539 | Report output | Monthly occupancy data |

---

## Section 13: User Interface Analysis

### Parameter Screen (SRM537FM — green-screen title: 'STUDIO OCCUPANCY DOWNLOAD BY MONTH')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Period From | Numeric YYYYMM | Input | Start month of report range (mandatory) |
| Period To | Numeric YYYYMM | Input | End month of report range (mandatory) |
| School Selection | Alphanumeric | Input (via SST632) | Multi-select school helper |
| Course Code | Alphanumeric | Input (via SST640, optional) | Multi-select course helper |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Cancel — clean up and exit |
| F12 | Return to previous screen |
| Enter | Confirm and submit |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Studio Monthly Download | Batch job SRM538JQ | SRM539 | Studio occupancy data grouped by month and school |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| MBRGET | SRM537CL | Allocate work member | Work file name |
| ADDMBR | SRM537CL | Create work member | Work file, member name |
| ZAPMBR | SRM537 | Release work member on cancel | Work file, member name |
| SGM670 | SRM537CL | Check user email | Returns email or blank |
| SST632 | SRM537 | Multi-select school | Returns selected schools |
| SST640 | SRM537 | Multi-select course (filtered by SGMCCTL1) | Returns selected courses |
| MENU16 | SRM537 | Get job queue for option 9322 | Returns job queue name |
| SBMJOB | SRM537 | Submit batch job | SRM538JQ, periods, work files |
| MSGJOBQ | SRM537 | Notify user of queued job | 'Studio_Mth' |
| SRM539 | SRM538 | Batch report generation | Period range, selections |

---

## Section 16: Error Handling

No explicit MONITOR blocks. Email check via SGM670 is the primary pre-condition gate. Cancel path clears work files via ZAPMBR.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | Menu profile | No program-level SGM580 authentication |
| Email prerequisite | SGM670 | Valid email required before download proceeds |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SRM537CL |
| 1 | SRM537CL | Menu | MBRGET, ADDMBR, SGM670, SRM537 |
| 2 | SRM537 | SRM537CL | SST632, SST640, MENU16, SBMJOB, MSGJOBQ, ZAPMBR |
| 3 | SRM538JQ | SBMJOB (batch) | SRM538 |
| 4 | SRM538 | SRM538JQ | SRM539 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM537CL
    SRM537CL --> MBRGET[MBRGET Work Alloc]
    SRM537CL --> ADDMBR[ADDMBR Member Create]
    SRM537CL --> SGM670[SGM670 Email Check]
    SRM537CL --> SRM537[SRM537 Param Screen]
    SRM537 --> SST632[SST632 School Select]
    SRM537 --> SST640[SST640 Course Select]
    SRM537 --> MENU16[MENU16 Job Queue]
    SRM537 --> SBMJOB[SBMJOB Submit]
    SRM537 --> MSGJOBQ[MSGJOBQ Notify]
    SRM537 --> ZAPMBR[ZAPMBR Cleanup]
    SBMJOB -.->|batch| SRM538JQ[SRM538JQ Batch CL]
    SRM538JQ --> SRM538[SRM538 Orchestrator]
    SRM538 --> SRM539[SRM539 Report]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM537CL | MBRGET, ADDMBR, SGM670, SRM537 |
| SRM537 | SST632, SST640, MENU16, SBMJOB, MSGJOBQ, ZAPMBR, WRKDPT, WRKDLC, TBLSTR, SGMCCTL1, MENUCTL, MENUPRF |
| SRM538 | SRM539 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM537FM | Parameter entry screen |
| Business Logic | SRM537, SRM538 | Period range collection; batch orchestration |
| Validation | SGM670 (email gate) | Email prerequisite check |
| Data Access | WRKDPT, WRKDLC, TBLSTR, SGMCCTL1, MENUCTL, MENUPRF | Temporary and reference file access |
| Batch Execution | SRM538JQ, SRM539 | Background report generation |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM537-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Job queue retrieved from MENU16 option 9322
- MSGJOBQ message text 'Studio_Mth' is fixed
- YYYYMM period format is a fixed convention

**Obsolete Techniques:**
- OPM RPG fixed-format source
- MBRGET/ADDMBR/ZAPMBR pattern

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| WRKDPT | Work PF | Available | Temporary — school selection |
| WRKDLC | Work PF | Available | Temporary — course selection |
| TBLSTR | PF | Available | Store table |
| MENUCTL | PF | Available (CTLSRC) | Menu navigation |
| MENUPRF | PF | Available (CTLSRC) | Menu user profile |
| SGMCCTL1 | LF | Available | Course list logical |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| MBRGET | CL/RPG | Not found | Work member allocation — library unknown |
| ADDMBR | CL/RPG | Not found | Work member creation — library unknown |
| ZAPMBR | CL/RPG | Not found | Work member cleanup — library unknown |
| SGM670 | RPG | Available (SCSRC) | Email check |
| SST632 | RPG | Available (SCSRC) | School multi-select |
| SST640 | RPG | Available (SCSRC) | Course multi-select |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |
| MSGJOBQ | RPG | Available (CTLSRC) | Job notification |
| SRM538 | RPG | Available | Batch orchestrator |
| SRM539 | RPG | Available | Report generation |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM537FM | DSPF | Available | Parameter entry screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 10 | 7 | 3 (MBRGET, ADDMBR, ZAPMBR) |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |
