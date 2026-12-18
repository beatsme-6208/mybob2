# STC793 -- Teacher Adjustment Confirmation-HR
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Teacher Adjustment Confirmation-HR
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from authentication to sub-program invocation |
| Figure 2 | ERD | 11.x | Entity relationships for all 7 database files |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> called programs and sub-programs |
| Figure 4 | Component Dependency | 19 | All components, files, and utilities |

All figures: Embedded Mermaid block below -- renderable separately.

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. Validation Rules
10. Business Objects
11. Database Analysis
12. Data Flow
13. User Interface Analysis
14. Reports
15. External Interfaces
16. Error Handling
17. Security
18. Program Call Hierarchy
19. Component Dependency Diagram
20. Logical Architecture
21. Diagram Index
22. Technical Observations
- Appendix A: Dependency Inventory
- Appendix B: Source Code Index
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix
- Appendix E: User Stories and Business Rules

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC793.RPG | RPG/400 OPM fixed-format | 331 | BIBASSRC/SCSRC | Display program: payroll month calc, teacher/batch validation, Cmd 02/03 search, calls STC794/STC795 |
| STC793CL.CLP | CL Program | 29 | BIBASSRC/SCSRC | Controller: school auth (SGM580), call STC793 |
| STC793FM.DSPF | DDS Display File | 71 | BIBASSRC/SCSRC | SCRN1: search prompt with Teacher#, Payroll Yr/Mth, Payroll Batch# |

**AS/400 Files Downloaded:** None (all source pre-staged in 01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\)

### 1.2 Scope

STC793 is the HR confirmation/un-confirmation launcher for teacher, examiner, and
incentive payroll adjustments. It validates search criteria (teacher number or batch
number), determines the effective payroll month, then delegates actual
confirm/un-confirm processing to STC794 (un-confirm) or STC795 (confirm). The module
has been enhanced multiple times to support new adjustment types: Teacher Incentive Adj
(April 2023), Teacher Token Incentive Adj (October 2024), and Exam Grade Incentive Adj
(April 2026).

---

## 2. Program Overview

### 2.1 STC793CL.CLP -- Controller Program

| Attribute | Value |
|---|---|
| Program Name | STC793CL |
| Type | CL Program (Controller) |
| Library | BIBASSRC/SCSRC |
| Lines | 29 |
| Purpose | School user authority check; pass &INNBR to STC793 |
| Auth Check | SGM580 called with group 'SCH', minimum level 1; &CANCOD must equal 'OK' |
| Key Variables | &INNBR (user internal number, 5-digit decimal), &CANCOD, &ASUSR |

### 2.2 STC793.RPG -- Display Program

| Attribute | Value |
|---|---|
| Program Name | STC793 |
| Type | RPG/400 OPM fixed-format |
| Library | BIBASSRC/SCSRC |
| Lines | 331 |
| Purpose | Payroll month determination, teacher/batch validation, Cmd 02 (un-confirm search via STC794), Cmd 03 (confirm search via STC795) |
| Entry Parameters | INNUMB (5,0) -- user internal number from CLP |
| Subroutines | None (flat mainline with TAG/GOTO) |
| Files Accessed | STC793FM (WORKSTN), MENUCTL (IF), STCMST (IF K), SGMTRD (IF K), STCPRH (IF K), STCPRDL3 (IF K), STCPRD (IF K, conditional -- indicator 29010), STCLPR (IF K, conditional -- indicator 29010) |
| External Calls | DAT508, DAT507, SST508, STC794, STC795 |

### 2.3 STC793FM.DSPF -- Display File

| Attribute | Value |
|---|---|
| Member Name | STC793FM |
| Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 71 |
| Record Formats | SCRN1 (search prompt) |
| Screen Size | 24x80 (*DS3) |
| Scroll Keys | ROLLUP (*IN88), ROLLDOWN (*IN89) defined -- no subfile present |
| Message Location | Row 24 |

---

## 3. Functional Specification

### 3.1 Mainline -- Initialisation

| Attribute | Value |
|---|---|
| Function Name | Initialisation |
| Trigger | Program entry (*ENTRY PLIST) |
| Inputs | INNUMB (from CLP) |
| Processing | 1. Receive INNUMB. 2. CHAIN MENUCTL key=1 (session context). 3. CALL DAT508 -> SCDATE (8-digit date with century). 4. CALL DAT507 (DMY->YMD) -> CURDTE. 5. MOVEL CURDTE -> DAY (day part). 6. MOVEL CURDTE -> CURYM (YYYYMM). 7. TIME -> STIME. 8. CHAIN SGMTRD key=CURYM: if not found (*IN87=ON) -> ERR,4, *IN21/22=ON, GOTO START. 9. Z-ADD SGMPRD -> PDAY. 10. Z-ADD CURYM -> PYYMM. 11. (Conditional, *IN29010) SETLL/READE STCLPR by PYYMM: if any record has STCPRF='C', set *IN71. 12. (Conditional) If DAY >= PDAY AND *IN71=ON: PYYMM = PYYMM + 1; if month > 12: PYYMM + 88 (year rollover). |
| Outputs | PYYMM (effective payroll month), PDAY |
| Files Used | MENUCTL, SGMTRD, STCLPR (conditional) |
| Programs Called | DAT508, DAT507 |
| Error Codes | ERR,4 (SGMTRD not found) |

---

### 3.2 SCRN1 Processing -- Input and Command Dispatch

| Attribute | Value |
|---|---|
| Function Name | SCRN1 Input and Command Dispatch |
| Trigger | After initialisation; loops on TAG START |
| Inputs | MTCHR# (teacher number), WTPNUM (batch number), command key indicators (KA, KB, KC, KG) |
| Processing | 1. TAG START. 2. EXFMT SCRN1. 3. Clear indicators 21-27, clear ERROR. 4. If KA: GOTO END. 5. If MTCHR#=0 AND WTPNUM=0: ERR,8, *IN21/23=ON, GOTO START. 6. Validate MTCHR# (if <>0): CHAIN STCMST; if not found: ERR,2, *IN21=ON. Check quit date (STQDAT): if <>0 AND <= CURDTE: ERR,12, *IN21=ON. Build name via SST508. 7. Validate WTPNUM (if <>0): CHAIN STCPRH; if not found: ERR,7, *IN23=ON. Check STPTYP: if not in (2,3,4,5,7): ERR,5, *IN23=ON. Check STPMTH=PYYMM AND STPSTS='A': if not: ERR,6, *IN23=ON. 8. Additional batch-only check (MTCHR#=0, WTPNUM<>0, *IN14=ON): scan STCPRD for each teacher; validate each against STCMST; check quit date. 9. CMD 02 (KB): scan STCPRDL3 for un-confirmed approved records; if none: ERR,10, *IN21=ON; else CALL STC794 (PYYMM, MTCHR#, WTPNUM); GOTO START. 10. CMD 03 (KC): scan STCPRDL3 for confirmed records (STPAPP='C'); if none: ERR,11, *IN21=ON; else CALL STC795 (PYYMM, MTCHR#, WTPNUM); GOTO START. 11. If NKG: GOTO START. |
| Outputs | CMDKEY action; calls STC794 or STC795 |
| Files Used | STCMST, STCPRH, STCPRDL3, STCPRD |
| Programs Called | SST508, STC794, STC795 |
| Error Codes | ERR,2 ERR,5 ERR,6 ERR,7 ERR,8 ERR,9 ERR,10 ERR,11 ERR,12 ERR,13 ERR,14 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CLP Controller (STC793CL) | Auth check, program invocation | None | -- | SGM580, STC793 |
| Display Program (STC793) | Payroll month calc, teacher/batch validation, search dispatch | INNUMB | Calls STC794 or STC795 | DAT508, DAT507, SST508, MENUCTL, STCMST, SGMTRD, STCPRH, STCPRDL3, STCPRD, STCLPR |
| Un-confirm Sub-program (STC794) | Display and process un-confirmed records | PYYMM, MTCHR#, WTPNUM | Updates to adjustment records | Not staged |
| Confirm Sub-program (STC795) | Display and process confirmed records | PYYMM, MTCHR#, WTPNUM | Updates to adjustment records | Not staged |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects the module from the Music School Administration menu.
2. STC793CL: RTVUSRPRF -> SGM580 (SCH, level 1). If CANCOD <> 'OK': GOTO END.
3. STC793CL calls STC793 with &INNBR.
4. STC793: CHAIN MENUCTL key=1 for session context.
5. STC793: CALL DAT508 -> SCDATE; CALL DAT507 -> CURDTE (YMD); derive CURYM, DAY.
6. STC793: CHAIN SGMTRD key=CURYM. If not found: ERR,4 shown, START loop begins immediately.
7. STC793: Check STCLPR for processed records (conditional path). If day >= processing day AND payroll processed: advance PYYMM by 1 (with year rollover logic).
8. TAG START: EXFMT SCRN1. User enters Teacher# and/or Batch#.
9. If KA (F1): GOTO END.
10. Validate Teacher# (if entered): CHAIN STCMST; check quit date; build name via SST508.
11. Validate Batch# (if entered): CHAIN STCPRH; check type (must be 2/3/4/5/7); check month and status.
12. If Batch# only (Teacher#=0): scan STCPRD, validate each teacher in batch for quit status.
13. CMD 02 (KB): scan STCPRDL3 for un-confirmed approved records. If none: ERR,10. Else: CALL STC794(PYYMM, MTCHR#, WTPNUM). GOTO START.
14. CMD 03 (KC): scan STCPRDL3 for confirmed records (STPAPP='C'). If none: ERR,11. Else: CALL STC795(PYYMM, MTCHR#, WTPNUM). GOTO START.
15. TAG END: SETON LR. Program returns to CLP -> ENDPGM.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[User selects module] --> B[STC793CL: SGM580 auth SCH lvl 1]
    B --> C{CANCOD = OK}
    C -->|No| Z[END return to menu]
    C -->|Yes| D[STC793: CHAIN MENUCTL key=1]
    D --> E[DAT508 and DAT507: get CURDTE CURYM]
    E --> F[CHAIN SGMTRD for CURYM]
    F --> G{SGMTRD found}
    G -->|No ERR4| H[TAG START: EXFMT SCRN1]
    G -->|Yes| I[Calculate effective PYYMM]
    I --> H
    H --> J{KA pressed F1}
    J -->|Yes| Z
    J -->|No| K{MTCHR# and WTPNUM both zero}
    K -->|Yes ERR8| H
    K -->|No| L[Validate MTCHR# if entered]
    L --> M{Teacher valid and active}
    M -->|No ERR2 ERR12| H
    M -->|Yes| N[Validate WTPNUM if entered]
    N --> O{Batch valid type month status}
    O -->|No ERR5 ERR6 ERR7| H
    O -->|Yes| P{Command key}
    P -->|KB Cmd02 UnConfirm| Q[Scan STCPRDL3 unconfirmed records]
    Q --> R{Records found}
    R -->|No ERR10| H
    R -->|Yes| S[CALL STC794 PYYMM MTCHR# WTPNUM]
    S --> H
    P -->|KC Cmd03 Confirm| T[Scan STCPRDL3 confirmed records]
    T --> U{Records found}
    U -->|No ERR11| H
    U -->|Yes| V[CALL STC795 PYYMM MTCHR# WTPNUM]
    V --> H
    P -->|Other| H
```

---

## 6. Decision Logic

### 6.1 SGM580 Authority Check

| Condition | Action |
|---|---|
| &CANCOD = 'OK' | Call STC793 |
| &CANCOD <> 'OK' | GOTO END |

### 6.2 SGMTRD Lookup

| Condition | Action |
|---|---|
| CHAIN found (*IN87=OFF) | Store SGMPRD as PDAY; set PYYMM=CURYM |
| CHAIN not found (*IN87=ON) | ERR,4; *IN21/22=ON; fall through to START (screen shown with error) |

### 6.3 Payroll Month Rollover (conditional, *IN29010)

| Condition | Action |
|---|---|
| DAY >= PDAY AND *IN71=ON (STCLPR has processed record) | PYYMM + 1; if month > 12: PYYMM + 88 (advance to next year) |
| Otherwise | PYYMM = CURYM (current month) |

### 6.4 Teacher Validation

| Condition | Action |
|---|---|
| MTCHR#=0 | Skip teacher validation |
| CHAIN STCMST found | Retrieve name fields; check STQDAT |
| STQDAT <> 0 AND STQDAT <= CURDTE | ERR,12; *IN21=ON |
| CHAIN STCMST not found | ERR,2; *IN21=ON |

### 6.5 Batch Validation

| Condition | Action |
|---|---|
| WTPNUM=0 | Skip batch validation |
| CHAIN STCPRH not found | ERR,7; *IN23=ON |
| STPTYP not in (2,3,4,5,7) | ERR,5; *IN23=ON |
| STPMTH <> PYYMM OR STPSTS <> 'A' | ERR,6; *IN23=ON |

### 6.6 Cmd 02 / Cmd 03 Search

| Condition | Action |
|---|---|
| KB and un-confirmed records found (STCPRDL3) | CALL STC794(PYYMM, MTCHR#, WTPNUM) |
| KB and no un-confirmed records | ERR,10; *IN21=ON |
| KC and confirmed records found | CALL STC795(PYYMM, MTCHR#, WTPNUM) |
| KC and no confirmed records | ERR,11; *IN21=ON |

---

## 7. State Transitions

| State | Value/Indicator | Trigger | Next State |
|---|---|---|---|
| Initialising | -- | Program entry | Date/payroll month calculated |
| SGMTRD Missing | *IN87=ON | CHAIN SGMTRD fails | SCRN1 shown with ERR,4 |
| SCRN1 Active | -- | After init | Awaiting user input |
| Validation Error | *IN21 or *IN23=ON | Failed validation | Redisplay SCRN1 |
| Un-confirm Sub-program | -- | KB + valid records | CALL STC794; return to SCRN1 |
| Confirm Sub-program | -- | KC + valid records | CALL STC795; return to SCRN1 |
| Exit | KA | F1 pressed | SETON LR; return to CLP |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | SGM580 group SCH minimum level 1 required | STC793CL.CLP -- SGM580 CALL | 2016-05-13 |
| BR-002 | Teacher Number must exist in STCMST | STC793.RPG -- CHAIN STCMST | 2016-05-13 |
| BR-003 | Teacher quit date (STQDAT) must not be <= current date | STC793.RPG -- STQDAT IFNE 0 ANDLECURDTE | 2019-08-19 |
| BR-004 | At least one approved un-confirmed adjustment record must exist for teacher/month (Cmd 02) | STC793.RPG -- Cmd 02 STCPRDL3 scan: STPPCF=' ' AND STPAPP='A' or ' ' | 2016-05-13 |
| BR-005 | At least one confirmed adjustment record must exist for teacher/month (Cmd 03) | STC793.RPG -- Cmd 03 STCPRDL3 scan: STPAPP='C' | 2016-05-13 |
| BR-006 | Batch type must be 2, 3, 4, 5, or 7 | STC793.RPG -- STPTYP IFNE/ANDNE checks | 2016-05-13 (types 4/5/7 added later) |
| BR-007 | SGMTRD must have a processing date record for the current year/month | STC793.RPG -- CHAIN SGMTRD *IN87 | 2020-01-29 |
| BR-008 | At least one of Teacher# or Batch# must be entered | STC793.RPG -- MTCHR# IFEQ 0 ANDEQ WTPNUM | 2016-05-13 |
| BR-009 | Payroll batch header (STCPRH) must exist for entered batch number | STC793.RPG -- CHAIN STCPRH *IN56 | 2016-05-13 |
| BR-010 | When batch-only search, all teachers in batch must be active (not quit) | STC793.RPG -- STCPRD scan: STCNUM CHAIN STCMST; check STQDAT | 2019-08-19 |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | SGM580 returns CANCOD='OK' | &CANCOD *NE 'OK' | GOTO END in CLP |
| V-002 | SGMTRD has record for current CURYM | *IN87=ON | ERR,4; *IN21/22=ON; SCRN1 shown with error |
| V-003 | MTCHR# or WTPNUM not both zero | Both = 0 | ERR,8; *IN21/23=ON |
| V-004 | STCMST has record for MTCHR# | *IN94 not set (not found) | ERR,2; *IN21=ON |
| V-005 | STQDAT=0 or STQDAT > CURDTE | STQDAT <> 0 AND <= CURDTE | ERR,12; *IN21=ON |
| V-006 | STCPRH has record for WTPNUM | *IN56=ON (not found) | ERR,7; *IN23=ON |
| V-007 | STPTYP in (2,3,4,5,7) | Type not in list | ERR,5; *IN23=ON |
| V-008 | STPMTH=PYYMM AND STPSTS='A' | Either false | ERR,6; *IN23=ON |
| V-009 | Cmd 02: un-confirmed records exist | No records match criteria | ERR,10; *IN21=ON |
| V-010 | Cmd 03: confirmed records exist | No records with STPAPP='C' | ERR,11; *IN21=ON |
| V-011 | Batch-only: each teacher in batch exists and is not quit | Any teacher missing or quit | ERR,13 or ERR,14; *IN23=ON |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Session User | Current workstation user | INNUMB (from CLP) | MENUCTL | Display context |
| Teacher | Registered teacher with quit status | MTCHR#, STFNAM, STLNAM, STONAM, STQDAT | STCMST | Validation and name display |
| Payroll Month | Effective payroll year/month (may differ from calendar) | PYYMM, PDAY | SGMTRD, STCLPR | Controls which records are eligible |
| Adjustment Batch | Group of adjustment records | WTPNUM, STPTYP, STPMTH, STPSTS | STCPRH, STCPRD | Batch-level validation |
| Adjustment Detail | Individual pay adjustment line | STPPCF, STPAPP, STPNUM | STCPRDL3, STCPRD | Eligibility scan for Cmd 02/03 |

---

## 11. Database Analysis

### 11.1 MENUCTL

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed; provides session context |
| School Name | CTLCTR | Character(40) | -- | Ref field (REFFLD from MENUCTL) |

Access: IF (non-keyed). CHAIN key=1.

### 11.2 STCMST -- Teacher Master

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key) | Numeric(5) | PK | Entered by user |
| First Name | STFNAM | Character(12) | -- | Used by SST508 |
| Last Name | STLNAM | Character(16) | -- | Used by SST508 |
| Other Name | STONAM | Character(16) | -- | Used by SST508 |
| Quit Date | STQDAT | Numeric(8) | -- | YYYYMMDD; guard validation |

Access: IF keyed. CHAIN MTCHR#. Read-only.

### 11.3 SGMTRD -- Payroll Processing Date

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | CURYM | Numeric(6) | PK | YYYYMM |
| Processing Day | SGMPRD | Numeric(2) | -- | Day of month for rollover |

Access: IF keyed. CHAIN CURYM. Read-only.

### 11.4 STCPRH -- Payroll Batch Header

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK | Entered by user |
| Payroll Month | STPMTH | Numeric(6) | -- | Must = PYYMM |
| Batch Type | STPTYP | Character(1) | -- | Must be 2/3/4/5/7 |
| Batch Status | STPSTS | Character(1) | -- | Must be 'A' |

Access: IF keyed. CHAIN WTPNUM or STPNUM. Read-only.

### 11.5 STCPRDL3 -- Adjustment Detail (Logical by Teacher)

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key) | Numeric(5) | PK | SETLL/READE by MTCHR# |
| Batch Number | STPNUM | Numeric(8) | -- | Used to CHAIN STCPRH |
| Prior Confirm Flag | STPPCF | Character(1) | -- | Blank = eligible for Cmd 02 |
| HRD Approval Flag | STPAPP | Character(1) | -- | 'A'/'C'/blank |

Access: IF keyed. SETLL+READE loop by MTCHR#. Read-only.

### 11.6 STCPRD -- Adjustment Detail (Physical by Batch)

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (key) | Numeric(8) | PK | SETLL/READE by WTPNUM |
| Teacher Number | STCNUM | Numeric(5) | -- | Validated against STCMST in batch-only path |

Access: IF keyed (conditional, *IN29010). SETLL+READE by WTPNUM. Read-only.

### 11.7 STCLPR -- Class Payroll

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key) | Numeric(6) | PK | SETLL+READE by PYYMM |
| Processed Flag | STCPRF | Character(1) | -- | 'C' = processed; sets *IN71 |

Access: IF keyed (conditional, *IN29010). SETLL+READE. Read-only.

### 11.x ERD Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        int TeacherNumber PK
        string FirstName
        string LastName
        int QuitDate
    }
    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int PayrollMonth
        string BatchType
        string BatchStatus
    }
    AdjustmentDetail_STCPRD {
        int BatchNumber PK
        int LineNumber PK
        int TeacherNumber FK
        string ConfirmFlag
        string PriorConfirmFlag
    }
    PayrollProcessingDate_SGMTRD {
        int PayrollYearMonth PK
        int ProcessingDay
    }
    ClassPayroll_STCLPR {
        int PayrollYearMonth PK
        string ProcessedFlag
    }
    TeacherMaster_STCMST ||--o{ AdjustmentDetail_STCPRD : "teacher has adjustments"
    AdjustmentBatchHeader_STCPRH ||--o{ AdjustmentDetail_STCPRD : "batch contains details"
    PayrollProcessingDate_SGMTRD ||--o{ AdjustmentBatchHeader_STCPRH : "month controls batch validity"
```

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Auth | Current user profile | SGM580 SCH level 1 | INNBR, CANCOD |
| Session Init | Key=1 from MENUCTL | Read school name | CTLCTR for display |
| Date Init | System clock | DAT508 -> DAT507 | CURDTE (YMD), CURYM, DAY |
| Payroll Month | CURYM, SGMTRD, STCLPR | Determine effective PYYMM with rollover | PYYMM |
| Teacher Validation | MTCHR# | CHAIN STCMST; SST508 name build | MTCHNM, STQDAT check |
| Batch Validation | WTPNUM | CHAIN STCPRH; check type/month/status | Error or proceed |
| Cmd 02 Search | PYYMM, MTCHR# | SETLL/READE STCPRDL3: STPPCF=' ', STPAPP='A'/' ' | Record found flag -> CALL STC794 |
| Cmd 03 Search | PYYMM, MTCHR# | SETLL/READE STCPRDL3: STPAPP='C' | Record found flag -> CALL STC795 |
| Sub-program | PYYMM, MTCHR#, WTPNUM | STC794 or STC795 invoked | Records updated (STC794/STC795 not staged) |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Search and Action Prompt

| Attribute | Value |
|---|---|
| Screen ID | STC793 |
| DDS Record Format | SCRN1 |
| Green-screen Title | HR Confirm/Unconfirm Tchr/Examiner Adj |
| Screen Size | 24x80 |
| Mode | Search Prompt |

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC793' | Constant | White |
| 1 | 18 | CTLCTR (school name) | Output | Ref MENUCTL, reverse image, white |
| 1 | 65 | 'Date:' | Constant | White |
| 1 | 71 | SCDATE | Output | 8Y date, yellow, high intensity |
| 2 | 18 | 'HR Confirm/Unconfirm Tchr/Examiner Adj' | Constant | Reverse image, white |
| 2 | 65 | 'Time:' | Constant | White |
| 2 | 71 | TIME | Output | Yellow |
| 7 | 15 | 'Payroll Yr/Mth:' | Constant | White |
| 7 | 31 | PYYMM | Output | 6Y 0, yellow, edit code Z; *IN22 -> RI+PC |
| 9 | 15 | 'Teacher#......:' | Constant | White |
| 9 | 31 | MTCHR# | Input/Output | 5Y 0, cyan, edit code Z; *IN21 -> RI+PC |
| 9 | 37 | MTCHNM | Output | 40A (teacher name) |
| 11 | 15 | 'Payroll Batch#:' | Constant | White |
| 11 | 31 | WTPNUM | Input/Output | 8Y 0, cyan, edit code Z; *IN23 -> RI+PC |
| 19 | 11 | ERROR | Output | 60A, red |
| 21 | 2 | CTLSCR | Output | Ref MENUCTL, white, underline |
| 22 | 2 | 'Cmd 01 = Return' | Constant | White |
| 22 | 23 | 'Cmd 02=SrchUnConfirmRecords' | Constant | Blue, high intensity, reverse image |
| 22 | 55 | 'Cmd 03=SrchConfirmRecords' | Constant | Green, high intensity, reverse image |

**Function Keys -- SCRN1:**

| Key | Indicator | Action |
|---|---|---|
| CF01 (F1) | KA | Return / Exit module |
| CF02 (F2/Cmd 02) | KB | Search Un-confirmed Records |
| CF03 (F3/Cmd 03) | KC | Search Confirmed Records |
| CF07 (F7) | KG | Accept (used for batch search path) |

---

## 14. Reports

No printer file reports are generated by STC793 or STC793CL directly. STC794 and STC795 may produce reports -- unable to determine from source code (not staged).

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Parameters | Available |
|---|---|---|---|---|
| SGM580 | STC793CL | School user authority check | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | Available (MMSRC) |
| DAT508 | STC793 | Get current system date with century | SCDATE (out) | Available (CTLSRC) |
| DAT507 | STC793 | Date format conversion DMY->YMD | INDATE, 'DMY', 'YMD', OTDATE | Available (CTLSRC) |
| SST508 | STC793 | Build teacher full name from components | STFNAM(12), STLNAM(16), STONAM(16), TCHNAX(44) | Not staged |
| STC794 | STC793 | Display and process un-confirmed adj records | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |
| STC795 | STC793 | Display and process confirmed adj records | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |

### 15.2 Display Files

| File | Used By | Purpose |
|---|---|---|
| STC793FM | STC793 | WORKSTN display file; SCRN1 |

### 15.3 Printer Files

None in STC793 or STC793CL.

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Teacher# must not be BLANK." | Defined; code path not found in staged source | ERROR row 19 (if triggered) |
| ERR,2 | "Teacher is not exist, please check." | CHAIN STCMST not found | ERROR row 19; *IN21 |
| ERR,3 | "Teacher does not have teacher/examiner/Incentive Adj." | Defined; code path not found in staged source | ERROR row 19 (if triggered) |
| ERR,4 | "Teacher Payroll Processing Day not being set up." | CHAIN SGMTRD *IN87=ON | ERROR row 19; *IN21/22 |
| ERR,5 | "This is not teacher/examiner/Incentive Adj Batch." | STPTYP not in (2,3,4,5,7) | ERROR row 19; *IN23 |
| ERR,6 | "Payroll batch# not approved or not in payroll month." | STPMTH <> PYYMM or STPSTS <> 'A' | ERROR row 19; *IN23 |
| ERR,7 | "Payroll batch# not found. Pls check." | CHAIN STCPRH *IN56=ON | ERROR row 19; *IN23 |
| ERR,8 | "Please enter Teacher# or Payroll Batch#." | MTCHR#=0 AND WTPNUM=0 | ERROR row 19; *IN21/23 |
| ERR,9 | "Payroll batch# header not found.Pls check." | STCPRH not found in teacher-based scan | ERROR row 19; *IN21 |
| ERR,10 | "Teacher does not have any adj rec need to be Confirmed." | Cmd 02: no un-confirmed records found | ERROR row 19; *IN21 |
| ERR,11 | "Teacher does not have any confirmed rec." | Cmd 03: no confirmed records found | ERROR row 19; *IN21 |
| ERR,12 | "Teacher already quitted." | STQDAT <> 0 AND <= CURDTE | ERROR row 19; *IN21 |
| ERR,13 | "One of the teacher in batch missing.Pls check." | Batch-only: CHAIN STCMST *IN94 fails | ERROR row 19; *IN23 |
| ERR,14 | "One of the teacher quitted.Not allow by batch# only." | Batch-only: teacher STQDAT <= CURDTE | ERROR row 19; *IN23 |

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| School User Authority | SGM580 called by CLP with group='SCH', minimum level 1 | Standard school user auth |
| No HRD register check | Unlike STC662, there is no HRDUSR lookup | Any level-1 school user can access this module |
| No password prompt | No override or escalation mechanism | Access is role-based via SGM580 only |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu] --> STC793CL[STC793CL CLP Controller]
    STC793CL --> SGM580[SGM580 School Auth]
    STC793CL --> STC793[STC793 RPG Display]
    STC793 --> DAT508[DAT508 Get Date]
    STC793 --> DAT507[DAT507 Convert Date]
    STC793 --> SST508[SST508 Build Teacher Name]
    STC793 --> STC794[STC794 UnConfirm Sub-pgm]
    STC793 --> STC795[STC795 Confirm Sub-pgm]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| Menu | STC793CL | Invoke module | Menu selection |
| STC793CL | SGM580 | School user authority | Always at startup |
| STC793CL | STC793 | Display program | After SGM580 OK |
| STC793 | DAT508 | Get system date | Initialisation |
| STC793 | DAT507 | Date conversion | After DAT508 |
| STC793 | SST508 | Build teacher name | After STCMST lookup (teacher found) |
| STC793 | STC794 | Un-confirm processing | Cmd 02 + valid un-confirmed records |
| STC793 | STC795 | Confirm processing | Cmd 03 + valid confirmed records |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    STC793CL[STC793CL CLP] --> SGM580[SGM580 Auth]
    STC793CL --> STC793[STC793 RPG Display]
    STC793 --> STC793FM[(STC793FM Display File)]
    STC793 --> MENUCTL[(MENUCTL Session Control)]
    STC793 --> STCMST[(STCMST Teacher Master)]
    STC793 --> SGMTRD[(SGMTRD Payroll Process Date)]
    STC793 --> STCPRH[(STCPRH Adj Batch Header)]
    STC793 --> STCPRDL3[(STCPRDL3 Adj Detail by Tchr)]
    STC793 --> STCPRD[(STCPRD Adj Detail by Batch)]
    STC793 --> STCLPR[(STCLPR Class Payroll)]
    STC793 --> DAT508[DAT508 Date Utility]
    STC793 --> DAT507[DAT507 Date Convert]
    STC793 --> SST508[SST508 Name Builder]
    STC793 --> STC794[STC794 UnConfirm]
    STC793 --> STC795[STC795 Confirm]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC793CL | CLP Controller | Auth orchestration | Available (staged) |
| STC793 | RPG/400 Display | Validation, search, dispatch | Available (staged) |
| STC793FM | DDS Display File | SCRN1 layout | Available (staged) |
| SGM580 | RPG/400 | School user authority | Available (MMSRC) |
| DAT508 | Utility | Date retrieval | Available (CTLSRC) |
| DAT507 | Utility | Date conversion | Available (CTLSRC) |
| SST508 | RPG/400 | Teacher name builder | Not staged |
| STC794 | RPG/400 | Un-confirm sub-program | Not staged |
| STC795 | RPG/400 | Confirm sub-program | Not staged |
| MENUCTL | Database file | Session context | Not staged (source) |
| STCMST | Database file | Teacher master | Not staged (source) |
| SGMTRD | Database file | Payroll processing date | Not staged (source) |
| STCPRH | Database file | Adjustment batch header | Not staged (source) |
| STCPRDL3 | Logical file | Adjustment detail by teacher | Not staged (source) |
| STCPRD | Database file | Adjustment detail by batch | Not staged (source) |
| STCLPR | Database file | Class payroll | Not staged (source) |

---

## 20. Logical Architecture

**Tier 1 -- CL Controller (STC793CL):**
Minimal -- only performs SGM580 auth and passes &INNBR to STC793. No batch job submission in this module (unlike STC662CL).

**Tier 2 -- RPG Display Program (STC793):**
All business logic resides here: payroll month calculation, teacher validation, batch validation, approval status scanning, and sub-program dispatch.

**Tier 3 -- Sub-programs (STC794, STC795):**
Not staged. STC793 is a launcher; it delegates all actual confirmation/un-confirmation record updates to these sub-programs.

**Shared Utilities:**
SGM580 (school auth), DAT508/DAT507 (date handling), SST508 (name building) are shared infrastructure.

---

## 21. Diagram Index

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from auth to STC794/STC795 invocation |
| Figure 2 | ERD | 11.x | 5-entity diagram: STCMST, STCPRH, STCPRD, SGMTRD, STCLPR |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> DAT508/507/SST508/STC794/STC795 |
| Figure 4 | Component Dependency | 19 | All components and 7 database files |

---

## 22. Technical Observations

### 22.1 Code Complexity Metrics

| Metric | Value |
|---|---|
| Total source lines | ~431 (all 3 members) |
| RPG mainline complexity | Medium -- flat TAG/GOTO; no BEGSR/ENDSR; nested DO loops for record scanning |
| Number of decision points | ~18 |
| Number of external calls | 7 (DAT508, DAT507, SST508, STC794, STC795 from RPG; SGM580 from CLP) |
| Number of database files | 7 (MENUCTL, STCMST, SGMTRD, STCPRH, STCPRDL3, STCPRD, STCLPR) |
| Conditional F-specs | 2 (STCPRD and STCLPR conditionally included via indicator 29010) |

### 22.2 Notable Patterns

| Pattern | Notes |
|---|---|
| Conditional F-specs (*IN29010) | STCPRD and STCLPR are only included under indicator 29010 (added August 2019) -- legacy conditional compilation |
| KRENAMETCPRDL3 | STCPRD and STCPRDL3 are both open; STCPRD is renamed via KRENAME to avoid file conflict |
| Incremental adjustment types | Batch type list (2,3,4,5,7) has grown through 4 separate enhancements; type 7 as recently as April 2026 |
| Payroll month rollover | Non-trivial: combines SGMTRD processing day, STCLPR processed flag, and calendar arithmetic (month > 12 adds 88, not 100, for YYYYMM format) |
| ERR,1 and ERR,3 unused | Two error messages defined but no code path found in staged source -- possible dead code from earlier design |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| STC794 and STC795 | Not staged; confirmation/un-confirmation update logic unknown |
| SST508 | Not staged; teacher name building logic unknown |
| STCPRDL3 key structure | Logical file over STCPRD; exact key fields not stated in F-specs |
| STCPRD/STCPRH DDL | Not staged; derived from RPG usage only |
| ERR,1 and ERR,3 triggers | Code paths not found in staged RPG; may be dead code |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used By | Access | Available |
|---|---|---|---|---|
| MENUCTL | Physical | STC793 | Input key=1 | Not staged (source) |
| STCMST | Physical | STC793 | Input keyed | Not staged (source) |
| SGMTRD | Physical | STC793 | Input keyed | Not staged (source) |
| STCPRH | Physical | STC793 | Input keyed | Not staged (source) |
| STCPRDL3 | Logical (over STCPRD) | STC793 | Input keyed | Not staged (source) |
| STCPRD | Physical | STC793 (conditional) | Input keyed | Not staged (source) |
| STCLPR | Physical | STC793 (conditional) | Input keyed | Not staged (source) |

### A.2 Programs

| Program | Type | Called By | Purpose | Available |
|---|---|---|---|---|
| SGM580 | RPG/400 | STC793CL | School user authority | Available (MMSRC) |
| DAT508 | Utility | STC793 | Get system date | Available (CTLSRC) |
| DAT507 | Utility | STC793 | Date conversion | Available (CTLSRC) |
| SST508 | RPG/400 | STC793 | Teacher name builder | Not staged |
| STC794 | RPG/400 | STC793 | Un-confirm processing | Not staged |
| STC795 | RPG/400 | STC793 | Confirm processing | Not staged |

### A.3 Display Files

| File | Used By | Available |
|---|---|---|
| STC793FM | STC793 | Available (staged) |

### A.4 Printer Files

None.

### A.5 Copybooks/Members

None identified.

### A.6 Summary

| Category | Total | Available | Not Staged |
|---|---|---|---|
| Database files | 7 | 0 | 7 |
| Programs | 6 | 3 | 3 |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC793.RPG | RPG/400 OPM fixed-format | 331 |
| STC793CL.CLP | CL Program | 29 |
| STC793FM.DSPF | DDS Display File | 71 |

Full source listings are not embedded. Staged source in `01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\` is authoritative.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in STC793_Teacher_Adjustment_Confirmation_HRD\ |

---

## Appendix D: Program Call Matrix

### D.1 STC793CL (Calls)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | School user authority |
| 2 | STC793 | &INNBR | Display program |

### D.2 STC793 (Calls)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DAT508 | SCDATE | Get date with century |
| 2 | DAT507 | INDATE, 'DMY', 'YMD', OTDATE | Date conversion |
| 3 | SST508 | STFNAM(12), STLNAM(16), STONAM(16), TCHNAX(44) | Build teacher name |
| 4 | STC794 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Un-confirm sub-program |
| 5 | STC795 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Confirm sub-program |

### D.3 Summary Statistics

| Caller | Called Program Count |
|---|---|
| STC793CL | 2 |
| STC793 | 5 |
| **Total** | **7** |

### D.4 Unique Called Programs

SGM580, STC793, DAT508, DAT507, SST508, STC794, STC795

---

## Appendix E: User Stories and Business Rules

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Verify School User Authority | School admin user | P0 | High | Confirmed from source code |
| US-002 | Search Un-confirmed Adj Records by Teacher | HR administrator | P0 | High | Confirmed from source code |
| US-003 | Search Confirmed Adj Records by Teacher | HR administrator | P1 | High | Confirmed from source code |
| US-004 | Search Adjustments by Payroll Batch Number | HR administrator | P0 | High | Confirmed from source code |
| US-005 | Return to Menu | HR administrator | P0 | High | Confirmed from source code |

### E.2 User Stories Detail

**US-001 -- Verify School User Authority**
As a school administration system user, I want to be authenticated before the module loads, so that only authorised staff can access adjustment confirmation.
Acceptance Criteria: SGM580 called; &CANCOD must be 'OK'. BR-001. P0 High.

**US-002 -- Search Un-confirmed Adjustment Records by Teacher**
As an HR administrator, I want to find un-confirmed approved adjustments for a teacher, so that I can confirm them.
Acceptance Criteria: Teacher valid, not quit, has un-confirmed records; STC794 called. BR-002, BR-003, BR-004, BR-007. P0 High.

**US-003 -- Search Confirmed Adjustment Records by Teacher**
As an HR administrator, I want to find confirmed adjustments, so that I can review or un-confirm them.
Acceptance Criteria: Teacher valid; confirmed records exist; STC795 called. BR-002, BR-003, BR-005. P1 High.

**US-004 -- Search Adjustments by Payroll Batch Number**
As an HR administrator, I want to process a whole approved batch, so that all adjustments in the batch are handled together.
Acceptance Criteria: Batch exists; type valid (2/3/4/5/7); month and status correct; all teachers active. BR-006, BR-008, BR-009, BR-010. P0 High.

**US-005 -- Return to Menu**
As an HR administrator, I want to exit without changes.
Acceptance Criteria: F1 exits. BR-001 (exit path). P0 High.

### E.3 Business Rules Catalog

| ID | Rule (Business Language) | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | School user minimum level 1 required (SGM580 group SCH) | Security | P0 | Yes |
| BR-002 | Teacher Number must exist in teacher master | Mandatory Reference | P0 | Yes |
| BR-003 | Teacher must not have a quit date on or before today | Active Status | P0 | Yes |
| BR-004 | At least one approved un-confirmed record must exist for teacher/month (Cmd 02) | Search Guard | P0 | Yes |
| BR-005 | At least one confirmed record must exist for teacher/month (Cmd 03) | Search Guard | P1 | Yes |
| BR-006 | Batch type must be 2, 3, 4, 5, or 7 | Type Validation | P0 | Yes |
| BR-007 | SGMTRD must have a processing date for the current year/month | System Setup | P0 | Yes |
| BR-008 | At least one of Teacher# or Batch# must be entered | Mandatory Entry | P0 | Yes |
| BR-009 | Payroll batch header must exist | Reference Validation | P0 | Yes |
| BR-010 | Batch-only search: all teachers in batch must be active | Batch Integrity | P0 | Yes |

Full business-view documents: STC793-Business-Rules-Wiki.md and STC793-User-Stories.md in the same folder.

---

*End of STC793 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\*
