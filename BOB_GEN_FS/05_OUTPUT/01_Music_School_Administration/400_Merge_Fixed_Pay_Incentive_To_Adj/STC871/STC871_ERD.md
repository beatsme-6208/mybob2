# ERD — STC871 Merge Fixed Pay Incentive To Adj

**Module:** STC871  
**Menu Title:** Merge Fixed Pay Incentive To Adj  
**Menu Number:** S400  
**Last Updated:** 2026-12-17  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SystemMaster_SGMTRD {
        string RECORD_KEY PK
        date PDAY "Active payroll day"
        string PAYROLL_YM "Derived PYYMM"
    }

    PayrollHeader_STCPRH {
        string BATCH_NBR PK
        string SCHOOL_CODE
        string STATUS "N=New"
        string BATCH_TYPE "4=Incentive Adj"
        string PAYROLL_YM
    }

    IncentiveSource_ITMRECORDS {
        string INSTALL_NBR PK
        string INCENTIVE_YM PK
        string TEACHER_ID
        decimal INCENTIVE_AMT
    }

    MergeTarget_STC872 {
        string INSTALL_NBR
        string PAYROLL_YM
        string INCENTIVE_YM
        string BATCH_NBR
    }

    SystemMaster_SGMTRD ||--|| PayrollHeader_STCPRH : "PYYMM must match"
    PayrollHeader_STCPRH ||--o{ IncentiveSource_ITMRECORDS : "batch receives merged incentives"
    PayrollHeader_STCPRH ||--|| MergeTarget_STC872 : "passed to STC872 for merge"
    IncentiveSource_ITMRECORDS ||--o{ MergeTarget_STC872 : "merged by ITMYM"
```

---

## Entity Descriptions

### SystemMaster_SGMTRD
System-level master record that holds the active payroll processing date (PDAY). STC871 reads this on startup to determine the current PYYMM. If the record is not found, the screen cannot proceed.

| Attribute | Description |
|-----------|-------------|
| RECORD_KEY | Key to the system master record (PK) |
| PDAY | Payroll day — used to derive PYYMM |
| PAYROLL_YM | Derived payroll period (YYYYMM) |

---

### PayrollHeader_STCPRH
Payroll batch header table. STC871 validates that the entered batch number exists here, has status `N` (New), is of type `4` (Incentive Adjustment), matches the current PYYMM, and that the user holds school authority.

| Attribute | Description |
|-----------|-------------|
| BATCH_NBR | Unique batch number (PK) |
| SCHOOL_CODE | School associated with the batch |
| STATUS | Batch status — `N` = New (only New batches accepted) |
| BATCH_TYPE | Batch type — `4` = Incentive Adjustment |
| PAYROLL_YM | Payroll period of the batch |

---

### IncentiveSource_ITMRECORDS
Represents the fixed-pay incentive records that are merged into the adjustment batch. These are identified by Installation Number and Incentive Item Month (ITMYM).

| Attribute | Description |
|-----------|-------------|
| INSTALL_NBR | Installation number (PK, composite) |
| INCENTIVE_YM | Incentive item month YYYYMM (PK, composite) |
| TEACHER_ID | Identifier of the teacher |
| INCENTIVE_AMT | Incentive amount to merge |

---

### MergeTarget_STC872
Represents the parameters passed to STC872 to execute the merge. STC872 receives these from STC871 upon successful validation.

| Attribute | Description |
|-----------|-------------|
| INSTALL_NBR | Installation number |
| PAYROLL_YM | Current active payroll period |
| INCENTIVE_YM | Incentive Item Month (ITMYM) |
| BATCH_NBR | Target adjustment batch number |

---

## Process Flow Diagram

```mermaid
flowchart TD
    A([Start: User Opens STC871]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Read SGMTRD — Get PDAY / PYYMM]
    C -->|Not Found| E05[Error 05 — Cannot Proceed]
    C -->|Found| D[Display SCRN1]
    D --> E{User Action}
    E -->|F1 Return| Z2([Exit to Menu])
    E -->|F3 Search| F[STC544 Batch Search]
    F --> D
    E -->|F9 Create Batch| G[STC543 Create Adj Batch Type 4]
    G --> H[SCRN2 Show New Batch Number]
    H --> D
    E -->|F7 Accept| I[Validate PBTH# not blank]
    I -->|Blank| Err01[Error 01 — Return to SCRN1]
    Err01 --> D
    I -->|Not Blank| J[Check STCPRH — Batch Exists]
    J -->|Not Found| Err08[Error 08 — Batch not exist]
    Err08 --> D
    J -->|Found| K[Check Status = N]
    K -->|Not N| Err02[Error 02 — Not New batch]
    Err02 --> D
    K -->|N| L[SGM527 School Authority Check]
    L -->|Not Auth| Err03[Error 03 — Not Authorised]
    Err03 --> D
    L -->|Auth| M[Check Batch PYYMM matches current]
    M -->|Mismatch| Err04[Error 04 — Wrong period]
    Err04 --> D
    M -->|Match| N[Check Batch Type = 4]
    N -->|Not 4| Err05b[Error 05 — Not incentive type]
    Err05b --> D
    N -->|Type 4| O[Validate ITMYM not blank]
    O -->|Blank| Err06[Error 06 — ITMYM blank]
    Err06 --> D
    O -->|Not Blank| P[Validate ITMYM format]
    P -->|Invalid| Err07[Error 07 — Invalid format]
    Err07 --> D
    P -->|Valid| Q[Call STC872 INNUMB PYYMM ITMYM PBTH#]
    Q --> Z3([Return to Menu])
```

---

## Call Hierarchy Diagram

```mermaid
flowchart LR
    STC871CL --> SGM580
    STC871CL --> STC871
    STC871 --> MENUCTL[(MENUCTL)]
    STC871 --> SGMTRD[(SGMTRD)]
    STC871 --> STCPRH[(STCPRH)]
    STC871 --> SGM527
    STC871 --> STC544
    STC871 --> STC543
    STC871 --> STC872
    STC871CL --> DAT507
    STC871CL --> DAT508
    STC871CL --> SGM525
    STC871CL --> DAT506
```

---

## Component Graph

```mermaid
graph TD
    UI1[SCRN1 Merge Prompt\nSTC871FM]
    UI2[SCRN2 New Batch Pop-up\nSTC871FM]
    CL[CL Controller\nSTC871CL]
    RPG[RPG Interactive\nSTC871]
    AUTH[Authority Check\nSGM580]
    SYSM[(System Master\nSGMTRD)]
    PRHHDR[(Payroll Header\nSTCPRH)]
    MENUC[(Menu Control\nMENUCTL)]
    SCHAUTH[School Authority\nSGM527]
    SRCH[Batch Search\nSTC544]
    CREATE[Create Batch\nSTC543]
    MERGE[Merge Processor\nSTC872]
    DATEUTIL[Date Utilities\nDAT507/DAT508/DAT506]
    SESSION[Session Params\nSGM525]

    CL --> AUTH
    CL --> RPG
    CL --> DATEUTIL
    CL --> SESSION
    RPG --> UI1
    RPG --> UI2
    RPG --> SYSM
    RPG --> MENUC
    RPG --> PRHHDR
    RPG --> SCHAUTH
    RPG --> SRCH
    RPG --> CREATE
    RPG --> MERGE
```
