# SRM515 — Studio Occupancy Listing: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Occupancy Listing  
**Primary Program:** SRM515  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Occupancy Listing module allows school staff to generate printed reports of studio occupancy data. The user selects one or more schools and optionally filters by course code. The report is submitted as a background batch job. Email delivery is mandatory — the system checks for a valid user email address before allowing the submission. If no email is found, the download is blocked. Report output is routed to a job queue specified by the system menu configuration.

| Source File | Type | Purpose |
|---|---|---|
| SRM515CL.clp | CL | Entry controller — sets up work files, calls RPG |
| SRM515.rpg | RPG | Interactive parameter screen — school/course selection |
| SRM515FM.dspf | DDS | Display file — parameter entry screen |
| SRM516.rpg | RPG | Batch job orchestrator — drives report programs |
| SRM516JQ.clp | CL | Batch job queue wrapper |
| SRM516JQB.clp | CL | Secondary batch CL (additional processing) |
| SRM517.rpg | RPG | Report program 1 |
| SRM517RP.prtf | PRTF | Printer file for report 1 |
| SRM518.rpg | RPG | Report program 2 |
| SRM518RP.prtf | PRTF | Printer file for report 2 |
| SRM519.rpg | RPG | Report program 3 |
| SRM519RP.prtf | PRTF | Printer file for report 3 |

---

## Section 2: Program Overview

| Attribute | SRM515CL | SRM515 | SRM516 | SRM517/518/519 |
|---|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 07/04/2003 | 07/04/2003 | 07/04/2003 | 07/04/2003 |
| Last Modified | 21/02/2012 | 21/02/2012 | — | — |
| Author | Janice Tay | Janice Tay | — | — |
| Purpose | Allocate work files; check user email; call SRM515 | Parameter entry; school/course selection; submit batch job | Batch orchestrator — calls report programs | Individual report printing programs |
| Entry Parameters | None | WRKDPT (work file), WRKDLC (work file) | WRKDPT, WRKDLC, school list, course list | Report parameters |
| External Calls | MBRGET, ADDMBR, SGM670, SRM515 | SST632 (school select), SST640 (course select), MENU16 (job queue), SBMJOB, MSGJOBQ | SRM517, SRM518, SRM519 | — |

---

## Section 3: Functional Specification

### 3.1 Work File Allocation (SRM515CL)

| Field | Description |
|---|---|
| Function Name | Allocate Work Files |
| Trigger | Program entry |
| Processing | 1. Calls MBRGET to allocate a unique member in the WRKDPT work file. 2. Calls ADDMBR to create the member. 3. Calls MBRGET to allocate a unique member in the WRKDLC work file. 4. Calls ADDMBR to create the member. 5. Calls SGM670 to check whether the current user has a valid email address. If no email is registered, the program exits immediately — download is blocked. 6. Calls SRM515 with the two work file member names. |
| Programs Called | MBRGET, ADDMBR, SGM670, SRM515 |

### 3.2 Parameter Entry Screen (SRM515)

| Field | Description |
|---|---|
| Function Name | Parameter Entry |
| Trigger | Called from SRM515CL |
| Processing | 1. User selects one or more schools by calling the multi-select school helper (SST632). Selected schools are written to WRKDPT. 2. User optionally selects one or more course codes by calling the multi-select course helper (SST640). Selected courses are written to WRKDLC. 3. User may optionally enter a scheduled date and time (SCDDATE / SCDTIME) for delayed job submission. 4. On confirmation, retrieves the target job queue from MENU16 option 9322. 5. Submits SRM516JQ to the batch job queue using SBMJOB, passing WRKDPT, WRKDLC, school list, course list, and optional schedule date/time. 6. Sends a job queued notification via MSGJOBQ with message 'Studio_Lst'. |
| Programs Called | SST632 (school select), SST640 (course select), MENU16 (job queue lookup), SBMJOB, MSGJOBQ |
| Files Used | WRKDPT (write), WRKDLC (write), TBLSTR (read), MENUCTL (read), MENUPRF (read) |

### 3.3 Cancel / Cleanup

| Field | Description |
|---|---|
| Function Name | Cancel and Clean Up Work Files |
| Trigger | User presses F3 or F12 on the parameter screen |
| Processing | 1. Issues DLTOVR *ALL to remove any file overrides. 2. Calls ZAPMBR to clear and release the WRKDPT work member. 3. Calls ZAPMBR to clear and release the WRKDLC work member. 4. Exits without submitting a job. |
| Programs Called | ZAPMBR |

### 3.4 Batch Report Execution (SRM516/SRM517/SRM518/SRM519)

| Field | Description |
|---|---|
| Function Name | Batch Report Generation |
| Trigger | SRM516JQ runs in the background job queue after SBMJOB |
| Processing | SRM516 orchestrates the report run. It calls SRM517, SRM518, and SRM519 in sequence, each producing a printed report to their respective printer files (SRM517RP, SRM518RP, SRM519RP). Report content is based on the school and course selections passed via WRKDPT and WRKDLC. |
| Programs Called | SRM517, SRM518, SRM519 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Work File Allocator | Allocate unique work members; block if no user email | — | WRKDPT and WRKDLC member names | MBRGET, ADDMBR, SGM670 |
| Parameter Screen | Collect school/course selections; schedule job | School list, course list, optional schedule date/time | Batch job submitted | SST632, SST640, MENU16, SBMJOB, MSGJOBQ |
| Cleanup | Release work files on cancel | Work member names | Work files cleared | ZAPMBR |
| Batch Report Engine | Generate studio occupancy printed reports | WRKDPT, WRKDLC | Spooled output files | SRM517, SRM518, SRM519 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[User launches SRM515 from menu] --> B[SRM515CL: Allocate WRKDPT via MBRGET and ADDMBR]
    B --> C[SRM515CL: Allocate WRKDLC via MBRGET and ADDMBR]
    C --> D[SRM515CL: Check user email via SGM670]
    D --> E{Email found}
    E -- No --> Z[Exit - download blocked]
    E -- Yes --> F[Display parameter entry screen]
    F --> G[User calls SST632 to select schools]
    G --> H{Course filter required}
    H -- Yes --> I[User calls SST640 to select courses]
    H -- No --> J[Proceed without course filter]
    I --> K[User optionally sets SCDDATE and SCDTIME]
    J --> K
    K --> L{Confirm or Cancel}
    L -- Cancel --> M[DLTOVR + ZAPMBR cleanup]
    M --> Z
    L -- Confirm --> N[Get job queue from MENU16 option 9322]
    N --> O[SBMJOB: submit SRM516JQ to batch]
    O --> P[MSGJOBQ: notify Studio_Lst]
    P --> Z
    O -.->|Batch| Q[SRM516: call SRM517 SRM518 SRM519]
    Q --> R[Print reports to SRM517RP SRM518RP SRM519RP]
```

### Numbered Workflow

1. User launches SRM515 from the school menu.
2. SRM515CL allocates unique work file members (WRKDPT for schools, WRKDLC for courses) using MBRGET and ADDMBR.
3. SGM670 checks whether the current user has a registered email address. If no email is found, the program exits immediately without displaying the parameter screen.
4. The parameter entry screen is shown.
5. The user calls SST632 to multi-select school locations; selections are written to WRKDPT.
6. Optionally, the user calls SST640 to multi-select course codes; selections are written to WRKDLC.
7. The user may enter a scheduled date and time for delayed submission.
8. On confirmation, the target job queue is retrieved from MENU16 option 9322.
9. SBMJOB submits SRM516JQ to the batch job queue with the work file names, school/course selections, and schedule date/time.
10. MSGJOBQ sends a notification message 'Studio_Lst' to inform the user the job is queued.
11. On cancel: DLTOVR *ALL clears overrides; ZAPMBR releases WRKDPT and WRKDLC members.
12. In batch: SRM516 runs SRM517, SRM518, and SRM519 in sequence, producing printed reports.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGM670 returns no email for current user | Program exits — report download blocked |
| User calls SST632 and selects schools | Selected school codes written to WRKDPT |
| User calls SST640 and selects courses | Selected course codes written to WRKDLC |
| SCDDATE / SCDTIME provided | SBMJOB schedules job for future execution |
| SCDDATE / SCDTIME blank | SBMJOB submits immediately |
| User presses F3 or F12 | DLTOVR *ALL + ZAPMBR cleanup; no job submitted |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Work files | Not allocated | Before SRM515CL | MBRGET/ADDMBR allocates members |
| Email check | Unknown | Program entry | SGM670 evaluates; block or proceed |
| Job status | Not submitted | Parameter screen | SBMJOB submits to queue |
| Work files | Active | During session | ZAPMBR clears on cancel |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | A registered email address is mandatory before a studio occupancy listing can be generated. If the user has no email, the download is blocked entirely. | SRM515CL — SGM670 email check (Oct 2011) |
| BR-002 | School selection is mandatory — at least one school must be selected via SST632. | SRM515 — school selection flow |
| BR-003 | Course code selection is optional — the report may be generated for all courses in the selected schools. | SRM515 — SST640 optional call |
| BR-004 | The report job is submitted to the batch job queue retrieved from MENU16 option 9322. | SRM515 — SBMJOB with MENU16 job queue |
| BR-005 | On cancellation, all work file members are cleared and released to prevent orphaned temporary data. | SRM515 — DLTOVR + ZAPMBR cleanup |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User email check | SGM670 returns no email | Program exits without loading parameter screen |
| School selection | No schools selected | Submission blocked (confirmed from source) |
| Schedule date/time | Optional; if supplied must be valid YYYYMMDD format | DAT507/SGM525/DAT506 validation applied (confirmed from source) |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Occupancy Record | Record of a studio usage event linked to a student, class, and room | School, course, student, room, charge, booking mode | SGMSTCL4/5/6 (batch) |
| School / Store | Location hosting studio sessions | Store code, store name | TBLSTR |
| Course | Course for which studio booking applies | Course code, description | SGMCCTL1 (via SST640) |
| Work File — School Selection | Temporary store for selected school codes | Member name, school codes | WRKDPT |
| Work File — Course Selection | Temporary store for selected course codes | Member name, course codes | WRKDLC |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| WRKDPT | Work PF | Yes | Yes | No | No | Temporary — stores selected school codes |
| WRKDLC | Work PF | Yes | Yes | No | No | Temporary — stores selected course codes |
| TBLSTR | PF | Yes | No | No | No | Store table — school locations for selection list |
| MENUCTL | PF | Yes | No | No | No | Menu control — navigation |
| MENUPRF | PF | Yes | No | No | No | Menu profile — user identity |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM515CL | Program launch |
| 2 | MBRGET | SRM515CL | Unique work member names for WRKDPT and WRKDLC |
| 3 | SGM670 | SRM515CL | Email check result (block or proceed) |
| 4 | SRM515CL | SRM515 | WRKDPT and WRKDLC member names |
| 5 | SST632 | SRM515 | Selected school codes → written to WRKDPT |
| 6 | SST640 | SRM515 | Selected course codes → written to WRKDLC |
| 7 | MENU16 | SRM515 | Target job queue identifier |
| 8 | SRM515 | SBMJOB | SRM516JQ, WRKDPT, WRKDLC, schools, courses, SCDDATE, SCDTIME |
| 9 | SBMJOB | Job queue | Batch job submitted |
| 10 | SRM516 | SRM517/518/519 | Report parameters |
| 11 | SRM517/518/519 | SRM517RP/518RP/519RP | Printed output |

---

## Section 13: User Interface Analysis

### Parameter Screen (SRM515FM — green-screen title: 'STUDIO OCCUPANCY LISTING')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| School Selection | Alphanumeric | Input (via SST632) | Multi-select school helper |
| Course Code | Alphanumeric | Input (via SST640, optional) | Multi-select course helper |
| Schedule Date | Numeric YYYYMMDD | Input (optional) | Scheduled date for delayed batch submission |
| Schedule Time | Numeric HHMMSS | Input (optional) | Scheduled time for delayed batch submission |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Cancel — clean up work files and exit |
| F12 | Return to previous screen |
| Enter | Confirm and submit batch job |

---

## Section 14: Reports

| Report | Trigger | Program | Printer File | Content |
|---|---|---|---|---|
| Studio Occupancy Report 1 | Batch job SRM516JQ | SRM517 | SRM517RP | Studio occupancy details (content confirmed from source file usage) |
| Studio Occupancy Report 2 | Batch job SRM516JQ | SRM518 | SRM518RP | Studio occupancy details — alternate format |
| Studio Occupancy Report 3 | Batch job SRM516JQ | SRM519 | SRM519RP | Studio occupancy details — alternate format |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| MBRGET | SRM515CL | Allocate unique work file member | Work file name |
| ADDMBR | SRM515CL | Create work file member | Work file name, member name |
| ZAPMBR | SRM515 | Clear and release work file member on cancel | Work file name, member name |
| SGM670 | SRM515CL | Check user email address | Returns email or blank |
| SST632 | SRM515 | Multi-select school helper | Returns selected school codes |
| SST640 | SRM515 | Multi-select course code helper | SGMCCTL1 course file; returns selected codes |
| MENU16 | SRM515 | Retrieve batch job queue for option 9322 | Returns job queue name |
| SBMJOB | SRM515 | Submit batch job | SRM516JQ, work file names, job queue, SCDDATE/SCDTIME |
| MSGJOBQ | SRM515 | Send job queued notification | 'Studio_Lst' |
| SRM516 | SRM516JQ | Batch orchestrator | WRKDPT, WRKDLC |
| SRM517 | SRM516 | Report program 1 | Report parameters |
| SRM518 | SRM516 | Report program 2 | Report parameters |
| SRM519 | SRM516 | Report program 3 | Report parameters |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SRM515FM | SRM515 | Parameter entry screen |

**Printer Files:**
| Printer File | Used By | Purpose |
|---|---|---|
| SRM517RP | SRM517 | Report 1 output |
| SRM518RP | SRM518 | Report 2 output |
| SRM519RP | SRM519 | Report 3 output |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified in SRM515. SGM670 email check acts as a pre-condition gate. Work file cleanup on cancel prevents orphaned WRKDPT/WRKDLC members.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | Menu profile | No program-level SGM580 authentication — access controlled at menu |
| Email prerequisite | SGM670 | User must have a registered email address before the report download is permitted |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SRM515CL |
| 1 | SRM515CL | Menu | MBRGET, ADDMBR, SGM670, SRM515 |
| 2 | SRM515 | SRM515CL | SST632, SST640, MENU16, SBMJOB, MSGJOBQ, ZAPMBR |
| 3 | SRM516JQ | SBMJOB (batch) | SRM516 |
| 4 | SRM516 | SRM516JQ | SRM517, SRM518, SRM519 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM515CL
    SRM515CL --> MBRGET[MBRGET Work Alloc]
    SRM515CL --> ADDMBR[ADDMBR Member Create]
    SRM515CL --> SGM670[SGM670 Email Check]
    SRM515CL --> SRM515[SRM515 Param Screen]
    SRM515 --> SST632[SST632 School Select]
    SRM515 --> SST640[SST640 Course Select]
    SRM515 --> MENU16[MENU16 Job Queue]
    SRM515 --> SBMJOB[SBMJOB Submit]
    SRM515 --> MSGJOBQ[MSGJOBQ Notify]
    SRM515 --> ZAPMBR[ZAPMBR Cleanup]
    SBMJOB -.->|batch| SRM516JQ[SRM516JQ Batch CL]
    SRM516JQ --> SRM516[SRM516 Orchestrator]
    SRM516 --> SRM517[SRM517 Report 1]
    SRM516 --> SRM518[SRM518 Report 2]
    SRM516 --> SRM519[SRM519 Report 3]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM515CL | MBRGET, ADDMBR, SGM670, SRM515 |
| SRM515 | SST632, SST640, MENU16, SBMJOB, MSGJOBQ, ZAPMBR, WRKDPT, WRKDLC, TBLSTR, MENUCTL, MENUPRF |
| SRM516 | SRM517, SRM518, SRM519 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM515FM | Parameter entry screen |
| Business Logic | SRM515, SRM516 | Parameter collection; batch orchestration; report generation |
| Validation | SGM670 (email gate) | Email prerequisite check |
| Data Access | WRKDPT, WRKDLC, TBLSTR, MENUCTL, MENUPRF | Temporary and reference file access |
| Batch Execution | SRM516JQ, SRM517, SRM518, SRM519 | Background report printing |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM515-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Job queue retrieved from MENU16 option 9322
- MSGJOBQ message text 'Studio_Lst' is fixed
- SGM670 email check introduced October 2011

**Obsolete Techniques:**
- OPM RPG fixed-format source
- MBRGET/ADDMBR/ZAPMBR pattern for work file management (non-modern temporary file strategy)

**Missing Documentation:**
- MBRGET, ADDMBR, ZAPMBR — library unknown; used as work file management utilities
- SGM670 — email check program; source not in this module
- SST632, SST640 — multi-select helpers; source in SCSRC but not part of this module's delivered files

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
| SGMCCTL1 | LF | Available | Course list logical (used by SST640) |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| MBRGET | CL/RPG | Not found | Work member allocation — library unknown |
| ADDMBR | CL/RPG | Not found | Work member creation — library unknown |
| ZAPMBR | CL/RPG | Not found | Work member cleanup — library unknown |
| SGM670 | RPG | Available (SCSRC) | User email check |
| SST632 | RPG | Available (SCSRC) | Multi-select school helper |
| SST640 | RPG | Available (SCSRC) | Multi-select course helper |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |
| MSGJOBQ | RPG | Available (CTLSRC) | Job queued notification |
| SRM516 | RPG | Available | Batch report orchestrator |
| SRM517 | RPG | Available | Report program 1 |
| SRM518 | RPG | Available | Report program 2 |
| SRM519 | RPG | Available | Report program 3 |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM515FM | DSPF | Available | Parameter entry screen |

### A.4 Printer Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM517RP | PRTF | Available | Report 1 |
| SRM518RP | PRTF | Available | Report 2 |
| SRM519RP | PRTF | Available | Report 3 |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 12 | 9 | 3 (MBRGET, ADDMBR, ZAPMBR) |
| Display Files | 1 | 1 | 0 |
| Printer Files | 3 | 3 | 0 |
