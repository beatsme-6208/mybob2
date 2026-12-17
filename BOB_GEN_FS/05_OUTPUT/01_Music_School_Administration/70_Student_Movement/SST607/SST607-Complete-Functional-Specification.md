# SST607 — Student Movement: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Student Movement  
**Primary Program:** SST607  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Student Movement module processes changes to a student's class enrolment — including transfers between classes, withdrawals, and related movements. The flow has two phases: Phase 1 prepares work files before the interactive screen; Phase 2 creates additional payment and scheduling work files after the user confirms movement via Command Key KG. The movement engine (SST608) performs the actual record updates. After SST608 completes, batch jobs for payment processing and enrolment notification are submitted, an optional confirmation slip is generated, and Phase 2 work files are released before looping for the next movement.

| Source File | Type | Purpose |
|---|---|---|
| SST607CL.clp | CL | Entry controller — authenticates; allocates Phase 1 work files; calls SST607 |
| SST607FM.dspf | DDS | Display file — interactive movement screen |
| SST744.rpg | RPG | Confirmation slip generation (called after movement) |

---

## Section 2: Program Overview

| Attribute | SST607CL | SST607 (RPG) | SST608 |
|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | — | — | — |
| Last Modified | Jun 2011 | Jun 2011 | — |
| Author | — | — | — |
| Purpose | Authenticate; allocate Phase 1 work files; call SST607 | Interactive movement screen; phase management; loop | Movement engine — applies enrolment changes |
| Entry Parameters | Student number, member number | Student number, WRKSST, WRKDBA | Movement parameters |
| External Calls | SGM580, MBRGET, ADDMBR, SST607 | SST608, SPM522JQ, SEN501JQ, SST744, ZAPMBR | — |

---

## Section 3: Functional Specification

### 3.1 CL Entry and Authentication (SST607CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection with student number and member number |
| Processing | 1. Calls SGM580 to authenticate user (application SCH, minimum level 1, program name SST607). 2. Calls MBRGET and ADDMBR to allocate WRKSST (Phase 1 — per movement cycle). 3. Calls MBRGET and ADDMBR to allocate WRKDBA (Phase 1 — per movement cycle). 4. Calls SST607 (interactive screen). |
| Programs Called | SGM580, MBRGET, ADDMBR, SST607 |

### 3.2 Course Exit Fee Work File (SST607)

| Field | Description |
|---|---|
| Function Name | Allocate Course Exit Fee Work Files Once |
| Trigger | First entry to SST607 (before the LOOP) |
| Processing | WRKCEF and WRKCEFL1 are created once (member MBR2) using MBRGET and ADDMBR. These persist across all movement iterations in the session — they are not cleared between loops. Introduced April 2009. |
| Programs Called | MBRGET, ADDMBR |

### 3.3 Interactive Movement Screen — Phase 1 (SST607)

| Field | Description |
|---|---|
| Function Name | Display Student Movement Screen |
| Trigger | Program entry for each movement cycle |
| Processing | Displays SST607FM — the student movement screen. User selects the movement type (transfer, withdrawal, etc.) and confirms with Command Key KG. |
| Files Used | WRKSST (read), WRKDBA (read) |

### 3.4 Phase 2 Work File Allocation (SST607)

| Field | Description |
|---|---|
| Function Name | Allocate Phase 2 Work Files |
| Trigger | After user confirms with Cmd KG (before calling SST608) |
| Processing | Allocates seven Phase 2 work files using MBRGET and ADDMBR: WRKMPY, WRKMPYL1, WRKPAY, WRKPAYL1, WRKSCH, WRKDBT, WRKDBTL7. These support payment processing and scheduling within SST608. |
| Programs Called | MBRGET, ADDMBR |

### 3.5 Movement Engine (SST608)

| Field | Description |
|---|---|
| Function Name | Apply Movement |
| Trigger | Called after Phase 2 work file allocation |
| Processing | SST608 performs the actual enrolment change — deregistering from the source class and (if transfer) registering into the target class. Uses Phase 2 work files for payment calculations and scheduling. If SST608 returns KEY2='NK' (not okay), the movement is aborted and the program jumps to ENDALL. |
| Programs Called | SST608 |

### 3.6 Post-Movement Actions (SST607)

| Field | Description |
|---|---|
| Function Name | Submit Jobs and Generate Documents After Movement |
| Trigger | SST608 returns successfully (KEY2 not 'NK') |
| Processing | 1. Issues DLTOVR *ALL to clear file overrides. 2. Submits SPM522JQ to job queue (MENU16 option 9325) for payment processing. 3. Submits SEN501JQ to job queue (MENU16 option 9325) for enrolment notification. 4. If CONF='Y': calls SST744 to generate a confirmation slip. 5. Cleans up all Phase 2 work files via ZAPMBR. 6. Loops back to START for the next movement. |
| Programs Called | SPM522JQ, SEN501JQ, SST744, ZAPMBR, MENU16 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Authenticate; allocate Phase 1 work files | Student number, member number | WRKSST, WRKDBA member names | SGM580, MBRGET, ADDMBR |
| Course Exit Fee Init | Allocate WRKCEF once per session | — | WRKCEF / WRKCEFL1 member (MBR2) | MBRGET, ADDMBR |
| Movement Screen | Display movement options; collect user confirmation | Student data, Phase 1 files | Cmd KG confirmation | SST607FM |
| Phase 2 Allocator | Allocate payment/schedule work files after Cmd KG | — | 7 Phase 2 work file members | MBRGET, ADDMBR |
| Movement Engine | Apply enrolment change; return OK/NK | Phase 2 files, movement parameters | Enrolment updated or aborted | SST608 |
| Post-Movement | Submit jobs; generate documents; clean up Phase 2 | KEY2 result | Jobs queued; documents generated; work files released | SPM522JQ, SEN501JQ, SST744, ZAPMBR |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Caller passes student and member numbers] --> B[SST607CL: Authenticate via SGM580]
    B --> C{Authorised}
    C -- No --> Z[Exit]
    C -- Yes --> D[Allocate Phase 1 work files WRKSST and WRKDBA]
    D --> E[Allocate WRKCEF once - MBR2]
    E --> F[START: Display SST607FM movement screen]
    F --> G{User action}
    G -- F3 or F12 --> H[ENDALL: cleanup and exit]
    H --> Z
    G -- Cmd KG: confirm movement --> I[Allocate Phase 2 files WRKMPY WRKPAY WRKSCH WRKDBT]
    I --> J[Call SST608 - Movement Engine]
    J --> K{KEY2 = NK}
    K -- Yes --> L[ENDALL: abort movement]
    L --> Z
    K -- No --> M[DLTOVR + submit SPM522JQ and SEN501JQ]
    M --> N{CONF = Y}
    N -- Yes --> O[Call SST744 - Confirmation Slip]
    N -- No --> P[ZAPMBR: release Phase 2 work files]
    O --> P
    P --> F
```

### Numbered Workflow

1. The caller passes student number and member number to SST607CL.
2. SGM580 authenticates the user (application: SCH, minimum level 1, program: SST607).
3. If authentication fails, the program exits.
4. MBRGET and ADDMBR allocate Phase 1 work files: WRKSST and WRKDBA.
5. Before the loop starts, WRKCEF and WRKCEFL1 are allocated once (member MBR2) for course exit fees. These persist across all iterations.
6. The interactive movement screen (SST607FM) is displayed (START label).
7. User selects the movement action and confirms with Command Key KG.
8. Phase 2 work files are allocated: WRKMPY, WRKMPYL1, WRKPAY, WRKPAYL1, WRKSCH, WRKDBT, WRKDBTL7.
9. SST608 (movement engine) is called to apply the enrolment change.
10. If SST608 returns KEY2='NK' (not okay): program jumps to ENDALL and exits.
11. On success: DLTOVR *ALL clears overrides. SPM522JQ is submitted (job queue option 9325) for payment processing. SEN501JQ is submitted (option 9325) for enrolment notification.
12. If CONF='Y': SST744 is called to generate a confirmation slip.
13. Phase 2 work files are released via ZAPMBR.
14. The program loops back to START (Step 6) for the next movement.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGM580 rejects user | Program exits |
| User presses F3 or F12 | ENDALL — exit without processing |
| User presses Cmd KG | Phase 2 allocated; SST608 called |
| SST608 returns KEY2 = 'NK' | ENDALL — movement aborted; exit |
| CONF = 'Y' | Call SST744 — confirmation slip |
| CONF not 'Y' | No confirmation slip |
| Phase 2 work files allocated | ZAPMBR releases them after each loop |
| WRKCEF / WRKCEFL1 | Allocated once (MBR2); not released between loops |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Phase 1 work files | Allocated | SST607CL entry | Available throughout session |
| WRKCEF | Allocated once (MBR2) | Before first loop | Persistent for session |
| Phase 2 work files | Not allocated | Before Cmd KG | Allocated after Cmd KG |
| Phase 2 work files | Allocated | Cmd KG pressed | Active during SST608 |
| Phase 2 work files | Released | ZAPMBR after movement | Cleared for next loop |
| Movement result | Pending | SST608 called | KEY2 = OK or NK |
| Movement result | Aborted (NK) | SST608 returns NK | ENDALL — exit |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Only users authenticated to application SCH at minimum level 1 may process student movements. | SST607CL — SGM580 |
| BR-002 | Phase 1 work files (WRKSST, WRKDBA) are allocated per session and support the interactive movement screen. | SST607CL — MBRGET/ADDMBR for Phase 1 |
| BR-003 | Course exit fee work files (WRKCEF, WRKCEFL1) are allocated once per session using member MBR2 and persist across all movement iterations. Introduced April 2009. | SST607 — WRKCEF allocation before loop |
| BR-004 | Phase 2 work files (WRKMPY, WRKMPYL1, WRKPAY, WRKPAYL1, WRKSCH, WRKDBT, WRKDBTL7) are allocated after each Cmd KG confirmation and released after each movement completes. | SST607 — Phase 2 allocation/ZAPMBR pattern |
| BR-005 | If the movement engine (SST608) returns KEY2='NK' (not okay), the movement is aborted and the program exits without submitting jobs. | SST607 — KEY2='NK' check |
| BR-006 | After each successful movement, two background jobs are always submitted: SPM522JQ (payment) and SEN501JQ (notification), both to job queue option 9325. | SST607 — post-movement SBMJOB |
| BR-007 | A confirmation slip (SST744) is generated only if CONF='Y'. | SST607 — conditional SST744 call |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User authorisation | SGM580 returns rejection | Program exits |
| Movement validity | SST608 returns KEY2='NK' | Movement aborted; program exits |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Student | Student subject to the movement | Student number, name | WRKSST |
| Registration | Existing class enrolment being changed | Registration number, class code, status | WRKSST |
| Class | Source class (from) and target class (to) for transfer | Class code, vacancy count | Phase 2 work files / SST608 |
| Payment | Financial adjustments arising from the movement | Payment amounts, type | WRKMPY, WRKPAY, WRKDBT |
| Course Exit Fee | Fee triggered by withdrawal from a course | Fee code, amount | WRKCEF |
| Movement Transaction | Record of the enrolment change | Movement type, date, from/to class | SST608 processing |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| WRKSST | Work PF | Yes | Yes | No | No | Phase 1 — student registration data |
| WRKDBA | Work PF | Yes | Yes | No | No | Phase 1 — supporting data |
| WRKCEF | Work PF | Yes | Yes | No | No | Course exit fee (MBR2 — session persistent) |
| WRKCEFL1 | Work LF | Yes | No | No | No | Logical view of WRKCEF |
| WRKMPY | Work PF | Yes | Yes | No | No | Phase 2 — payment processing |
| WRKMPYL1 | Work LF | Yes | No | No | No | Logical view of WRKMPY |
| WRKPAY | Work PF | Yes | Yes | No | No | Phase 2 — payment data |
| WRKPAYL1 | Work LF | Yes | No | No | No | Logical view of WRKPAY |
| WRKSCH | Work PF | Yes | Yes | No | No | Phase 2 — schedule data |
| WRKDBT | Work PF | Yes | Yes | No | No | Phase 2 — debt data |
| WRKDBTL7 | Work LF | Yes | No | No | No | Logical view of WRKDBT |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Caller | SST607CL | Student number, member number |
| 2 | SGM580 | SST607CL | Authorisation result |
| 3 | MBRGET | SST607CL | Phase 1 work member names (WRKSST, WRKDBA) |
| 4 | MBRGET | SST607 | WRKCEF member (MBR2) |
| 5 | SST607FM | User | Movement screen display |
| 6 | User (Cmd KG) | SST607 | Movement confirmation |
| 7 | MBRGET | SST607 | Phase 2 work member names |
| 8 | SST607 | SST608 | Phase 2 work files, movement parameters |
| 9 | SST608 | SST607 | KEY2 (OK or NK) |
| 10 | SST607 | SBMJOB | SPM522JQ, SEN501JQ, job queue 9325 |
| 11 | SST607 | SST744 | Student/class data (if CONF='Y') |
| 12 | SST607 | ZAPMBR | Phase 2 work file member names (release) |
| 13 | SST607 | START label | Loop for next movement |

---

## Section 13: User Interface Analysis

### Movement Screen (SST607FM — green-screen title: 'STUDENT MOVEMENT')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Movement Type | Alphanumeric | Input | Type of movement (transfer, withdrawal, etc.) |
| From Class | Alphanumeric | Input | Source class code |
| To Class | Alphanumeric | Input (for transfers) | Target class code |
| Effective Date | Date | Input | Date the movement takes effect |

**Function Keys:**
| Key | Function |
|---|---|
| Cmd KG | Confirm movement — triggers Phase 2 and SST608 |
| F3 | Exit — ENDALL |
| F12 | Return to previous |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Confirmation Slip | CONF='Y' after movement | SST744 | Student movement confirmation slip |
| Payment Processing | Each movement | SPM522JQ (batch) | Payment adjustments arising from movement |
| Enrolment Notification | Each movement | SEN501JQ (batch) | Notification to student/household of movement |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SST607CL | User authentication | Application (SCH), level (1), program (SST607) |
| MBRGET | SST607CL / SST607 | Allocate work members | Work file name |
| ADDMBR | SST607CL / SST607 | Create work members | Work file, member name |
| ZAPMBR | SST607 | Release Phase 2 work members | Work file, member name |
| SST608 | SST607 | Movement engine | Phase 2 work files, movement parameters |
| SPM522JQ | SST607 | Payment processing batch job | Job queue 9325 |
| SEN501JQ | SST607 | Enrolment notification batch job | Job queue 9325 |
| SST744 | SST607 | Confirmation slip | Student/class data (if CONF='Y') |
| MENU16 | SST607 | Get job queue for option 9325 | Returns job queue name |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SST607FM | SST607 | Interactive movement screen |

---

## Section 16: Error Handling

SST608 returns KEY2='NK' to signal a movement that could not be completed. SST607 catches this result and jumps to ENDALL rather than submitting jobs. No MONITOR blocks identified in the supplied source.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User authentication | SGM580 | Minimum level 1 required for application SCH |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SST607CL |
| 1 | SST607CL | Menu | SGM580, MBRGET, ADDMBR, SST607 |
| 2 | SST607 | SST607CL | MBRGET, ADDMBR, ZAPMBR, SST608, SPM522JQ, SEN501JQ, SST744, MENU16 |
| 3 | SST608 | SST607 | Enrolment update (source not in this module) |
| 3 | SST744 | SST607 | Confirmation slip |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SST607CL
    SST607CL --> SGM580[SGM580 Auth]
    SST607CL --> MBRGET1[MBRGET Phase 1]
    SST607CL --> ADDMBR1[ADDMBR Phase 1]
    SST607CL --> SST607[SST607 Movement Screen]
    SST607 --> MBRGET2[MBRGET WRKCEF and Phase 2]
    SST607 --> SST608[SST608 Movement Engine]
    SST607 --> SPM522JQ[SPM522JQ Payment Batch]
    SST607 --> SEN501JQ[SEN501JQ Notification]
    SST607 --> SST744[SST744 Confirm Slip]
    SST607 --> ZAPMBR[ZAPMBR Phase 2 Cleanup]
    SST607 --> MENU16[MENU16 Job Queue 9325]
    SST607 --> WRKSST[(WRKSST Phase 1)]
    SST607 --> WRKDBA[(WRKDBA Phase 1)]
    SST607 --> WRKCEF[(WRKCEF Exit Fee)]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SST607CL | SGM580, MBRGET, ADDMBR, SST607 |
| SST607 | SST608, SPM522JQ, SEN501JQ, SST744, ZAPMBR, MENU16, MBRGET, ADDMBR, all work files |
| SST744 | Student/class data |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SST607FM | Interactive movement screen |
| Business Logic | SST607, SST608 | Phase management; movement engine; work file lifecycle |
| Security | SGM580 | User authentication |
| Data Access | WRKSST, WRKDBA, WRKCEF, WRKMPY, WRKPAY, WRKSCH, WRKDBT (all work files) | Temporary data for movement processing |
| Batch Execution | SPM522JQ, SEN501JQ | Payment and notification background jobs |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SST607-ERD.md |

---

## Section 22: Technical Observations

**Code Complexity:**
| Metric | Value | Assessment |
|---|---|---|
| Work file groups | 3 (Phase 1, WRKCEF, Phase 2) | High — complex lifecycle management |
| Modification entries | 4 (Apr 2009, Jun 2009, Jun/Jul 2009, Jun 2011) | Moderate churn |
| Post-movement jobs | 2 always (SPM522JQ, SEN501JQ) + 1 conditional (SST744) | Well-structured |

**Hard-coded Values:**
- Job queue option 9325 for both SPM522JQ and SEN501JQ
- KEY2='NK' as the movement abort signal from SST608
- MBR2 as the fixed member name for WRKCEF

**Obsolete Techniques:**
- OPM RPG fixed-format source
- MBRGET/ADDMBR/ZAPMBR three-tier work file lifecycle pattern
- Indicator-driven phase management

**Missing Documentation:**
- SST608 — movement engine source not in this module's delivered files

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| WRKSST | Work PF | Available | Phase 1 — student data |
| WRKDBA | Work PF | Available | Phase 1 — supporting data |
| WRKCEF | Work PF | Available | Course exit fee (session persistent, MBR2) |
| WRKCEFL1 | Work LF | Available | Logical view of WRKCEF |
| WRKMPY | Work PF | Available | Phase 2 — payment processing |
| WRKMPYL1 | Work LF | Available | Logical view of WRKMPY |
| WRKPAY | Work PF | Available | Phase 2 — payment data |
| WRKPAYL1 | Work LF | Available | Logical view of WRKPAY |
| WRKSCH | Work PF | Available | Phase 2 — schedule data |
| WRKDBT | Work PF | Available | Phase 2 — debt data |
| WRKDBTL7 | Work LF | Available | Logical view of WRKDBT |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | CL/RPG | Available (CTLSRC) | User authentication |
| MBRGET | CL/RPG | Not found | Library unknown |
| ADDMBR | CL/RPG | Not found | Library unknown |
| ZAPMBR | CL/RPG | Not found | Library unknown |
| SST608 | RPG | Available (SCSRC) | Movement engine |
| SPM522JQ | CL | Available (SCSRC) | Payment batch job |
| SEN501JQ | CL | Available (SCSRC) | Notification batch job |
| SST744 | RPG | Available | Confirmation slip |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SST607FM | DSPF | Available | Movement screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 11 | 11 | 0 |
| Programs | 9 | 6 | 3 (MBRGET, ADDMBR, ZAPMBR) |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |
