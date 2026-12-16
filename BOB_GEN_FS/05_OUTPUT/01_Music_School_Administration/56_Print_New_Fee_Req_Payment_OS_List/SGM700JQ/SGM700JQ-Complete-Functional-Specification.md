# Complete Functional Specification: Print New Fee Request Payment/OS List

**Module:** Print New Fee Request Payment/OS List
**Primary Program:** SGM700JQ (invoked via SBMPGM)
**Type:** Batch CL — no interactive screen
**Menu Option S No:** 56
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Print New Fee Request Payment/OS List module is a batch job that produces a printed listing of New Course Unit Fee Request records showing payment and outstanding balance status. The batch CL program SGM700JQ manages a temporary user-specific work file, calls three sequential print programs (SGM700, SGM702, SGM701), then cleans up the work file on completion. There is no interactive screen for this module.

The job is submitted via SBMPGM (the system batch job launcher) with the parameter SGM700JQ.

| Source File | Type | Description |
|---|---|---|
| SGM700JQ | CL | Batch job controller — work file management and print program sequencing |

---

## Section 2: Program Overview

| Attribute | SGM700JQ |
|---|---|
| Program Type | CL (batch) |
| Library | BIBASSRC/SCSRC |
| Last Modified | Unknown |
| Author | Unknown |
| Purpose | Orchestrate three-stage print of fee request payment/OS listing |
| Entry Parameters | None |
| Files Accessed | WRKDBT, WRKDBTL5, WRKDBTL7 |
| External Calls | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SGM700, SGM702, SGM701 |

---

## Section 3: Functional Specification

### 3.1 Work Member Generation

| Field | Value |
|---|---|
| Function Name | Obtain Unique Work Member |
| Description | Calls MBRGET to generate a unique member name for this user's execution instance |
| Trigger | Job start |
| Inputs | Current user/job context |
| Processing | Call MBRGET. Returned member name is used for all subsequent work file operations. |
| Programs Called | MBRGET |

### 3.2 Work File Member Creation

| Field | Value |
|---|---|
| Function Name | Create Work File Members |
| Description | Adds the user-specific member to the base work file and two logical files |
| Trigger | Successful MBRGET call |
| Processing | 1. Call ADDMBR to add member to WRKDBT (physical work file). 2. Call ADDLFMBR to add matching member to WRKDBTL5 (logical). 3. Call ADDLFMBR to add matching member to WRKDBTL7 (logical). |
| Programs Called | ADDMBR, ADDLFMBR |

### 3.3 Database File Override

| Field | Value |
|---|---|
| Function Name | Override Work Files |
| Description | Overrides WRKDBT, WRKDBTL5, and WRKDBTL7 to use the user-specific member |
| Trigger | After members created |
| Processing | OVRDBF WRKDBT with user member and SHARE(*YES). OVRDBF WRKDBTL5 and WRKDBTL7 with user member. |
| Notes | SHARE(*YES) on WRKDBT allows SGM700, SGM702, and SGM701 to share the same open file instance |

### 3.4 First Print Stage (SGM700)

| Field | Value |
|---|---|
| Function Name | First Print Stage |
| Description | Calls SGM700 to produce the first section of the payment/OS listing |
| Trigger | Work file overrides complete |
| Programs Called | SGM700 |

### 3.5 Second Print Stage (SGM702)

| Field | Value |
|---|---|
| Function Name | Second Print Stage |
| Description | Calls SGM702 to produce the second section of the listing |
| Trigger | SGM700 completes |
| Programs Called | SGM702 |

### 3.6 Third Print Stage (SGM701)

| Field | Value |
|---|---|
| Function Name | Third Print Stage / Summary |
| Description | Calls SGM701 to produce the third section (summary/totals) of the listing |
| Trigger | SGM702 completes |
| Programs Called | SGM701 |

### 3.7 Work File Cleanup

| Field | Value |
|---|---|
| Function Name | Work File Cleanup |
| Description | Removes the user-specific members from all work files and deletes overrides |
| Trigger | All three print programs complete |
| Processing | 1. Call ZAPMBR for WRKDBTL5 member. 2. Call ZAPMBR for WRKDBTL7 member. 3. Call ZAPMBR for WRKDBT member. 4. Delete all file overrides (DLTOVR). |
| Programs Called | ZAPMBR |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Work File Isolation | Generate unique member and prepare work files for this user | User/job context | Unique member; overridden work files | MBRGET, ADDMBR, ADDLFMBR |
| Print Stage 1 | First section of payment/OS listing | Work file (member) | Spool file section 1 | SGM700, WRKDBT |
| Print Stage 2 | Second section of payment/OS listing | Work file (member) | Spool file section 2 | SGM702, WRKDBT |
| Print Stage 3 | Summary/totals of payment/OS listing | Work file (member) | Spool file section 3 | SGM701, WRKDBT |
| Cleanup | Remove work members and overrides | Member name | (none) | ZAPMBR |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SBMPGM submits SGM700JQ] --> B[Call MBRGET - get unique member name]
    B --> C[Call ADDMBR - add member to WRKDBT]
    C --> D[Call ADDLFMBR - add member to WRKDBTL5]
    D --> E[Call ADDLFMBR - add member to WRKDBTL7]
    E --> F[OVRDBF WRKDBT SHARE YES]
    F --> G[OVRDBF WRKDBTL5]
    G --> H[OVRDBF WRKDBTL7]
    H --> I[Call SGM700 - print stage 1]
    I --> J[Call SGM702 - print stage 2]
    J --> K[Call SGM701 - print stage 3 / summary]
    K --> L[ZAPMBR WRKDBTL5]
    L --> M[ZAPMBR WRKDBTL7]
    M --> N[ZAPMBR WRKDBT]
    N --> O[DLTOVR - delete file overrides]
    O --> P[Job complete]
```

### Process Flow Narrative

1. SBMPGM submits SGM700JQ as a batch job with parameter SGM700JQ.
2. MBRGET is called to generate a unique member name for this user's execution instance.
3. ADDMBR adds the generated member to WRKDBT (the base work file).
4. ADDLFMBR is called twice — once for WRKDBTL5 and once for WRKDBTL7 — to create corresponding logical file members.
5. File overrides are applied: WRKDBT is overridden with SHARE(*YES) to allow all three print programs to share the same open file. WRKDBTL5 and WRKDBTL7 are overridden to the user-specific member.
6. SGM700 is called to produce the first section of the payment/OS listing.
7. SGM702 is called to produce the second section.
8. SGM701 is called to produce the third section (summary/totals).
9. ZAPMBR is called for WRKDBTL5, then WRKDBTL7, then WRKDBT to remove the user-specific members.
10. File overrides are deleted (DLTOVR). Job completes.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Multiple concurrent users | Each user gets a unique work member (via MBRGET) — no interference |
| All three print programs called | ZAPMBR cleanup only after all three complete |
| SHARE(*YES) on WRKDBT | Allows SGM700, SGM702, SGM701 to share the same open file instance |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Submitted | SBMPGM | Initializing work file |
| Work file initialized | ADDMBR / ADDLFMBR complete | Overrides applied |
| Overrides applied | OVRDBF complete | Print stage 1 (SGM700) |
| Print stage 1 complete | SGM700 returns | Print stage 2 (SGM702) |
| Print stage 2 complete | SGM702 returns | Print stage 3 (SGM701) |
| Print stage 3 complete | SGM701 returns | Cleanup |
| Cleanup complete | ZAPMBR / DLTOVR | Job ends |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SGM700JQ-001 | Each execution uses a unique work member (MBRGET) to isolate concurrent users | SGM700JQ source |
| BR-SGM700JQ-002 | Print is produced in three sequential stages: SGM700, SGM702, SGM701 | SGM700JQ source |
| BR-SGM700JQ-003 | Work file members are removed by ZAPMBR after all three print programs complete | SGM700JQ source |
| BR-SGM700JQ-004 | WRKDBT overridden with SHARE(*YES) so all three print programs share the same open file | SGM700JQ source |

---

## Section 9: User Stories

### US-SGM700JQ-001: Generate Payment and Outstanding Balance Listing

**As a** user with access to the batch report menu option,
**I want to** trigger the Print New Fee Request Payment/OS List batch job,
**So that** I receive a printed report showing which course fee requests have been paid and which have outstanding balances.

**Acceptance Criteria:**
- The batch job SGM700JQ is submitted via SBMPGM.
- The report is produced in three sequential stages (SGM700, SGM702, SGM701).
- The completed report is available in the user's print queue.

---

### US-SGM700JQ-002: Work File Isolation Per Session

**As a** system administrator,
**I want to** ensure each user's batch print job uses an isolated work file member,
**So that** concurrent batch jobs do not interfere with each other's data.

**Acceptance Criteria:**
- MBRGET generates a unique member name for each job invocation.
- WRKDBT, WRKDBTL5, and WRKDBTL7 are overridden to use the unique member.
- After the job completes, all work members are removed by ZAPMBR.

---

### US-SGM700JQ-003: Automatic Cleanup After Print

**As a** system administrator,
**I want to** ensure the temporary work file members are always cleaned up after the job runs,
**So that** the system does not accumulate orphaned work members over time.

**Acceptance Criteria:**
- ZAPMBR is called for WRKDBTL5, WRKDBTL7, and WRKDBT regardless of whether the print succeeded.
- All file overrides are deleted at the end of the job.

---

### Validation Rules

No interactive validation. Work file operations (ADDMBR, ZAPMBR) are controlled at the CL level.

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Work Debit File | Temporary user-specific work data for print preparation | Work debit records | WRKDBT, WRKDBTL5, WRKDBTL7 |
| New Course Fee Request | Source of payment and OS status data for the listing | Fee amounts, payment status, OS status | Accessed via SGM700, SGM702, SGM701 (source not staged) |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| WRKDBT | PF | Yes | Yes | Yes | No | User-specific work file for print data |
| WRKDBTL5 | LF | Yes | No | No | No | Logical view of WRKDBT (access path 5) |
| WRKDBTL7 | LF | Yes | No | No | No | Logical view of WRKDBT (access path 7) |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | SBMPGM | SGM700JQ | Job submission |
| 2 | MBRGET | SGM700JQ | Unique member name |
| 3 | SGM700JQ | WRKDBT | New member added |
| 4 | SGM700JQ | WRKDBTL5, WRKDBTL7 | Logical file members added |
| 5 | SGM700JQ | SGM700 | Shared work file reference |
| 6 | SGM700 | WRKDBT | Print stage 1 data written |
| 7 | SGM700JQ | SGM702 | Shared work file reference |
| 8 | SGM702 | WRKDBT | Print stage 2 data |
| 9 | SGM700JQ | SGM701 | Shared work file reference |
| 10 | SGM701 | Spool file | Final report output |
| 11 | SGM700JQ | ZAPMBR | Member names for removal |

---

## Section 13: User Interface Analysis

No interactive screen. This is a batch-only program invoked via SBMPGM.

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Fee Request Payment/OS List (Part 1) | SGM700JQ calls SGM700 | SGM700 | First section of payment and OS data |
| Fee Request Payment/OS List (Part 2) | SGM700JQ calls SGM702 | SGM702 | Second section of payment data |
| Fee Request Payment/OS Summary | SGM700JQ calls SGM701 | SGM701 | Totals and summary section |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| MBRGET | SGM700JQ | Generate unique work member name | User/job context |
| ADDMBR | SGM700JQ | Add member to WRKDBT | Member name |
| ADDLFMBR | SGM700JQ | Add member to WRKDBTL5 and WRKDBTL7 | Member name |
| ZAPMBR | SGM700JQ | Remove member from work files | Member name, file name |
| SGM700 | SGM700JQ | First print stage | (none — uses shared work file) |
| SGM702 | SGM700JQ | Second print stage | (none — uses shared work file) |
| SGM701 | SGM700JQ | Third print stage / summary | (none — uses shared work file) |

---

## Section 16: Error Handling

No explicit MONMSG or error handling blocks identified in the supplied source. Work file operations are assumed to succeed; the job will abnormally terminate if MBRGET, ADDMBR, or ADDLFMBR fails.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | SBMPGM parameter | Only users with access to the SBMPGM menu option can submit this job |
| Work file isolation | MBRGET unique member | Prevents concurrent users from interfering with each other's print data |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | SBMPGM | Menu | SGM700JQ |
| 1 | SGM700JQ | SBMPGM | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SGM700, SGM702, SGM701 |
| 2 | SGM700 | SGM700JQ | (source not staged) |
| 2 | SGM702 | SGM700JQ | (source not staged) |
| 2 | SGM701 | SGM700JQ | (source not staged) |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    SBMPGM --> SGM700JQ
    SGM700JQ --> MBRGET
    SGM700JQ --> ADDMBR
    SGM700JQ --> ADDLFMBR
    SGM700JQ --> WRKDBT
    SGM700JQ --> WRKDBTL5
    SGM700JQ --> WRKDBTL7
    SGM700JQ --> SGM700
    SGM700JQ --> SGM702
    SGM700JQ --> SGM701
    SGM700JQ --> ZAPMBR
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SGM700JQ | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, WRKDBT, WRKDBTL5, WRKDBTL7, SGM700, SGM702, SGM701 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | None | Batch-only; no interactive screen |
| Business Logic | SGM700JQ (CL) | Work file orchestration; sequential print call management |
| Access Control | SBMPGM menu | Access at submission level only |
| Data Access | WRKDBT, WRKDBTL5, WRKDBTL7 | Temporary user-specific work files |
| External Services | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR | Work member lifecycle management |
| Print Programs | SGM700, SGM702, SGM701 | Actual report generation (source not staged) |

---

## Section 21: ERD

```mermaid
erDiagram
    WORK_DEBIT_FILE {
        string Member_Name PK
        int Record_Key
        decimal Amount
        string Status
    }
    WORK_DEBIT_L5 {
        string Member_Name PK
        int Record_Key
    }
    WORK_DEBIT_L7 {
        string Member_Name PK
        int Record_Key
    }

    WORK_DEBIT_FILE ||--o{ WORK_DEBIT_L5 : "logical view 5"
    WORK_DEBIT_FILE ||--o{ WORK_DEBIT_L7 : "logical view 7"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | CL (batch) | Simple sequential CL orchestrator |
| Interactive screens | 0 | Batch only |
| External programs | 7 | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SGM700, SGM702, SGM701 |

**Hard-coded Values:**
- SHARE(*YES) on WRKDBT override
- Three-stage print sequence (SGM700 -> SGM702 -> SGM701)

**Missing Documentation:**
- MBRGET, ADDMBR, ADDLFMBR, ZAPMBR source not found in BIBASSRC (library unknown — mark as Not found until confirmed)
- SGM700, SGM702, SGM701 source not staged; assumed available at runtime

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| WRKDBT | PF | Unable to determine | Work file; not in staged source |
| WRKDBTL5 | LF | Unable to determine | Logical view of WRKDBT |
| WRKDBTL7 | LF | Unable to determine | Logical view of WRKDBT |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| MBRGET | CL/RPG | Not found | Library unknown |
| ADDMBR | CL/RPG | Not found | Library unknown |
| ADDLFMBR | CL/RPG | Not found | Library unknown |
| ZAPMBR | CL/RPG | Not found | Library unknown |
| SGM700 | RPG | Not staged (assumed available) | First print stage |
| SGM702 | RPG | Not staged (assumed available) | Second print stage |
| SGM701 | RPG | Not staged (assumed available) | Third print stage |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 3 | 0 (work files not staged) | 3 |
| Programs | 7 | 0 confirmed | 7 |
| Display Files | 0 | 0 | 0 |
