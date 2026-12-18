# STC751 -- Class Relief Payout Confirmation-HRD
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Class Relief Payout Confirmation-HRD
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from authentication to sub-program invocation |
| Figure 2 | ERD | 11.x | Entity relationships for all 7 database files |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> called programs |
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
| STC751.RPG | RPG/400 OPM fixed-format | 474 | BIBASSRC/SCSRC | Display program: payroll month calc, teacher/batch validation, Cmd 02/03 dispatch to SST221/222/STC791/792 |
| STC751CL.CLP | CL Program | 32 | BIBASSRC/SCSRC | Controller: school auth (SGM580), call STC751 |
| STC751FM.DSPF | DDS Display File | 71 | BIBASSRC/SCSRC | SCRN1: search prompt identical to STC793FM layout |

**AS/400 Files Downloaded:** None (all source pre-staged in 01_SOURCE_FILE\STC751_Class_Relief_Payout_Confirmation_HRD\)

### 1.2 Scope

STC751 is the HRD confirmation/un-confirmation launcher for Class Relief Payout and
Student Leave Application payroll batches. It validates search criteria, determines the
effective payroll month, and dispatches to four sub-programs: SST221 (un-confirm Class
Relief type 1), SST222 (confirm Class Relief type 1), STC791 (un-confirm Student Leave
type 6, added February 2026), STC792 (confirm Student Leave type 6).

The module is architecturally identical to STC793 but handles batch types 1 and 6
rather than types 2/3/4/5/7. The RPG source contains significant commented-out code
from earlier design iterations (STC754, STC763, STC764 call paths).

---

## 2. Program Overview

### 2.1 STC751CL.CLP -- Controller Program

| Attribute | Value |
|---|---|
| Program Name | STC751CL |
| Type | CL Program (Controller) |
| Library | BIBASSRC/SCSRC |
| Lines | 32 |
| Purpose | School user authority check; pass &INNBR to STC751 |
| Auth Check | SGM580 called with group 'SCH', minimum level 1; &CANCOD must equal 'OK' |
| Key Variables | &INNBR (user internal number), &CANCOD, &ASUSR |

### 2.2 STC751.RPG -- Display Program

| Attribute | Value |
|---|---|
| Program Name | STC751 |
| Type | RPG/400 OPM fixed-format |
| Library | BIBASSRC/SCSRC |
| Lines | 474 |
| Purpose | Payroll month determination, teacher/batch validation, Cmd 02 (un-confirm -> SST221/STC791), Cmd 03 (confirm -> SST222/STC792) |
| Entry Parameters | INNUMB (5,0) -- user internal number from CLP |
| Subroutines | None (flat mainline with TAG/GOTO; contains significant commented-out code blocks) |
| Files Accessed | STC751FM (WORKSTN), MENUCTL (IF), STCMST (IF K), SGMTRD (IF K), STCPRH (IF K, conditional 11056), STCPRDL3 (IF K, conditional 11056), STCPRD (IF K, conditional 19086), STCLPR (IF K, conditional 29010) |
| External Calls | DAT508, DAT507, SST508, STC791, STC792, SST221, SST222 |

### 2.3 STC751FM.DSPF -- Display File

| Attribute | Value |
|---|---|
| Member Name | STC751FM |
| Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 71 |
| Record Formats | SCRN1 (search prompt) |
| Screen Size | 24x80 (*DS3) |
| Screen Title | 'HR Confirmation Of ClassRelief Payout' |

---

## 3. Functional Specification

### 3.1 Mainline -- Initialisation

| Attribute | Value |
|---|---|
| Function Name | Initialisation |
| Trigger | Program entry (*ENTRY PLIST) |
| Processing | 1. Receive INNUMB. 2. CHAIN MENUCTL key=1. 3. CALL DAT508 -> SCDATE. 4. CALL DAT507 (DMY->YMD) -> CURDTE. 5. MOVEL CURDTE -> DAY; MOVEL -> CURYM. 6. CHAIN SGMTRD key=CURYM: if not found (*IN87=ON) -> ERR,04, *IN21/22=ON, GOTO START. 7. Z-ADD SGMPRD -> PDAY; Z-ADD CURYM -> PYYMM. 8. (Conditional 29010) SETLL/READE STCLPR by PYYMM: if STCPRF='C', set *IN71. 9. (Conditional 29010) If DAY >= PDAY AND *IN71=ON: PYYMM+1; if month>12: PYYMM+88. |
| Files Used | MENUCTL, SGMTRD, STCLPR (conditional) |
| Programs Called | DAT508, DAT507 |

### 3.2 SCRN1 Processing

| Attribute | Value |
|---|---|
| Function Name | SCRN1 Input and Command Dispatch |
| Trigger | After initialisation; loops on TAG START |
| Processing | 1. TAG START. EXFMT SCRN1. Clear indicators 21-23 and *IN15/*IN16. Clear ERROR. Set *IN15/*IN16=ON (default: call STC791/SST221). 2. KA -> GOTO END. 3. MTCHR#=0 AND WTPNUM=0 -> ERR,8, *IN21/23=ON. 4. Validate MTCHR# (if <>0): CHAIN STCMST; check quit date (STQDAT); SST508 name build. 5. Scan STCPRDL3 by MTCHR# for un-confirm eligibility check (pre-Cmd02 guard). 6. Validate WTPNUM (if <>0): CHAIN STCPRH; check STPTYP (must be '1' or '6'); set *IN15/*IN16 based on type. Check STPMTH=PYYMM AND STPSTS='A'. 7. Batch-only validation (*IN14=ON, MTCHR#=0): scan STCPRD, validate each teacher. 8. CMD 02 (KB): re-scan STCPRDL3 for un-confirmed records (STPPCF=' ', STPAPP='A'/' '); if none -> ERR,11. Batch-only Cmd02 logic using STCPRH to determine *IN15/*IN16. CALL STC791 (if *IN15=ON) or CALL SST221 (if *IN16=ON). 9. CMD 03 (KC): re-scan STCPRDL3 for confirmed records (STPAPP='C'); if none -> ERR,12. CALL STC792 (if *IN15=ON) or CALL SST222 (if *IN16=ON). 10. NKG -> GOTO START. |
| Files Used | STCMST, STCPRH, STCPRDL3, STCPRD |
| Programs Called | SST508, STC791, STC792, SST221, SST222 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CLP Controller (STC751CL) | Auth check, program invocation | None | -- | SGM580, STC751 |
| Display Program (STC751) | Payroll month calc, validation, search, sub-program dispatch | INNUMB | Calls SST221/222/STC791/792 | DAT508, DAT507, SST508, 7 database files |
| Sub-programs (STC791, STC792, SST221, SST222) | Confirm/un-confirm record updates | PYYMM, MTCHR#, WTPNUM | Records updated | Not staged |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects the module from the menu.
2. STC751CL: SGM580 auth (SCH, level 1). If CANCOD <> 'OK': GOTO END.
3. STC751CL calls STC751 with &INNBR.
4. STC751: CHAIN MENUCTL key=1; DAT508/DAT507 for CURDTE/CURYM; CHAIN SGMTRD.
5. If SGMTRD not found: ERR,04 shown at SCRN1.
6. Payroll month rollover check (STCLPR + SGMTRD, conditional).
7. TAG START: EXFMT SCRN1. User enters Teacher# and/or Batch#.
8. KA -> END. No entries -> ERR,8.
9. Validate Teacher#: STCMST lookup; quit check; name via SST508.
10. Scan STCPRDL3 for pre-validation (teacher has eligible records).
11. Validate Batch#: STCPRH lookup; type check (1 or 6); *IN15/*IN16 set for dispatch.
12. Batch-only: scan STCPRD, validate each teacher.
13. Cmd 02 (KB): re-scan STCPRDL3 for un-confirmed. If none: ERR,11. Batch-only: check STCPRH type -> set *IN15/*IN16. If *IN15=ON: CALL STC791; if *IN16=ON: CALL SST221.
14. Cmd 03 (KC): re-scan STCPRDL3 for confirmed. If none: ERR,12. If *IN15=ON: CALL STC792; if *IN16=ON: CALL SST222.
15. After sub-program returns: GOTO START (redisplay SCRN1).
16. TAG END: SETON LR. Return to CLP.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[User selects module] --> B[STC751CL: SGM580 auth]
    B --> C{CANCOD = OK}
    C -->|No| Z[END]
    C -->|Yes| D[STC751: init date CURYM payroll month]
    D --> E{SGMTRD found}
    E -->|No ERR04| F[TAG START: EXFMT SCRN1]
    E -->|Yes| G[Calculate effective PYYMM]
    G --> F
    F --> H{KA F1}
    H -->|Yes| Z
    H -->|No| I{Both Teacher# and Batch# zero}
    I -->|Yes ERR8| F
    I -->|No| J[Validate Teacher# if entered]
    J --> K{Teacher valid and active}
    K -->|No ERR| F
    K -->|Yes| L[Validate Batch# if entered]
    L --> M{Batch valid type 1 or 6}
    M -->|No ERR| F
    M -->|Yes| N{Command key}
    N -->|KB Cmd02| O[Scan STCPRDL3 unconfirmed]
    O --> P{Records found}
    P -->|No ERR11| F
    P -->|Yes| Q{Batch type}
    Q -->|Type 6| R[CALL STC791]
    Q -->|Type 1| S[CALL SST221]
    R --> F
    S --> F
    N -->|KC Cmd03| T[Scan STCPRDL3 confirmed]
    T --> U{Records found}
    U -->|No ERR12| F
    U -->|Yes| V{Batch type}
    V -->|Type 6| W[CALL STC792]
    V -->|Type 1| X[CALL SST222]
    W --> F
    X --> F
    N -->|Other| F
```

---

## 6. Decision Logic

### 6.1 SGM580 Authority Check

| Condition | Action |
|---|---|
| &CANCOD = 'OK' | Call STC751 |
| &CANCOD <> 'OK' | GOTO END |

### 6.2 Batch Type Dispatch Flags

| Condition | *IN15 | *IN16 | Sub-program |
|---|---|---|---|
| STPTYP = '6' (Student Leave) | ON | OFF | STC791 (Cmd02) / STC792 (Cmd03) |
| STPTYP = '1' (Class Relief) | OFF | ON | SST221 (Cmd02) / SST222 (Cmd03) |
| Default (no batch entered) | ON | ON | Determined at Cmd 02/03 time |

### 6.3 Teacher Validation

| Condition | Action |
|---|---|
| MTCHR# = 0 | Skip teacher validation |
| CHAIN STCMST found | Retrieve name; check STQDAT |
| STQDAT <> 0 AND <= CURDTE | ERR,14; *IN21=ON |
| CHAIN STCMST not found | ERR,02; *IN21=ON |

### 6.4 Batch Validation

| Condition | Action |
|---|---|
| WTPNUM = 0 | Skip batch validation |
| CHAIN STCPRH not found | ERR,7; *IN23=ON |
| STPTYP <> '1' AND <> '6' | ERR,13; *IN23=ON |
| STPMTH <> PYYMM OR STPSTS <> 'A' | ERR,6; *IN23=ON |

---

## 7. State Transitions

| State | Value/Indicator | Trigger | Next State |
|---|---|---|---|
| Initialising | -- | Program entry | Date/payroll month calculated |
| SGMTRD Missing | *IN87=ON | CHAIN SGMTRD fails | SCRN1 with ERR,04 |
| SCRN1 Active | -- | After init | Awaiting user input |
| Validation Error | *IN21 or *IN23=ON | Failed validation | Redisplay SCRN1 |
| Sub-program Active | *IN15 or *IN16 | Cmd 02/03 + valid records | CALL SST221/222/STC791/792; return to SCRN1 |
| Exit | KA | F1 pressed | SETON LR; return to CLP |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | SGM580 group SCH minimum level 1 required | STC751CL.CLP | 2016-05-11 |
| BR-002 | Teacher Number must exist in STCMST | STC751.RPG -- CHAIN STCMST | 2013-08-01 |
| BR-003 | Teacher quit date must not be <= current date | STC751.RPG -- STQDAT IFNE 0 ANDLECURDTE | 2019-08-19 |
| BR-004 | At least one approved un-confirmed record must exist for teacher/month (Cmd 02) | STC751.RPG -- Cmd 02 STCPRDL3 scan | 2014-02-12 |
| BR-005 | At least one confirmed record must exist for teacher/month (Cmd 03) | STC751.RPG -- Cmd 03 STCPRDL3 scan | 2014-02-12 |
| BR-006 | Batch type must be 1 or 6 | STC751.RPG -- STPTYP IFNE/ANDNE | 2016-05-11 (type 6 added 2026-02-04) |
| BR-007 | SGMTRD must have processing date for current year/month | STC751.RPG -- CHAIN SGMTRD *IN87 | 2020-01-29 |
| BR-008 | At least one of Teacher# or Batch# must be entered | STC751.RPG -- MTCHR# IFEQ 0 ANDEQ WTPNUM | 2016-05-11 |
| BR-009 | Payroll batch header must exist | STC751.RPG -- CHAIN STCPRH | 2016-05-11 |
| BR-010 | Batch-only: all teachers must be active and exist | STC751.RPG -- STCPRD scan + STCMST CHAIN | 2019-08-19 |
| BR-011 | Sub-program selection based on batch type | STC751.RPG -- *IN15/*IN16 flags | 2026-02-04 |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | SGM580 returns CANCOD='OK' | &CANCOD *NE 'OK' | GOTO END in CLP |
| V-002 | SGMTRD has record for current CURYM | *IN87=ON | ERR,04; *IN21/22=ON |
| V-003 | MTCHR# or WTPNUM not both zero | Both = 0 | ERR,8; *IN21/23=ON |
| V-004 | STCMST has record for MTCHR# | Not found | ERR,02; *IN21=ON |
| V-005 | STQDAT=0 or STQDAT > CURDTE | STQDAT <= CURDTE | ERR,14; *IN21=ON |
| V-006 | STCPRH has record for WTPNUM | *IN56=ON | ERR,7; *IN23=ON |
| V-007 | STPTYP = '1' or '6' | Type not in ('1','6') | ERR,13; *IN23=ON |
| V-008 | STPMTH=PYYMM AND STPSTS='A' | Either false | ERR,6; *IN23=ON |
| V-009 | Cmd 02: un-confirmed records exist | No matching records | ERR,11; *IN21=ON |
| V-010 | Cmd 03: confirmed records exist | No STPAPP='C' records | ERR,12; *IN21=ON |
| V-011 | Batch-only: each teacher exists and is not quit | Missing or quit | ERR,15 or ERR,16; *IN23=ON |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Session User | Current workstation user | INNUMB | MENUCTL | Display context |
| Teacher | Registered teacher | MTCHR#, STFNAM/STLNAM/STONAM, STQDAT | STCMST | Validation and name display |
| Payroll Month | Effective payroll year/month | PYYMM, PDAY | SGMTRD, STCLPR | Controls eligible records |
| Class Relief Batch | Group of class relief or student leave adjustment records | WTPNUM, STPTYP, STPMTH, STPSTS | STCPRH, STCPRD | Batch-level validation |
| Class Relief Detail | Individual payout line | STPPCF, STPAPP, STPNUM | STCPRDL3, STCPRD | Eligibility scan for Cmd 02/03 |

---

## 11. Database Analysis

### 11.1 MENUCTL

Access: IF (non-keyed). CHAIN key=1. Read-only.

### 11.2 STCMST -- Teacher Master

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key) | Numeric(5) | PK | Entered by user |
| First/Last/Other Name | STFNAM/STLNAM/STONAM | Character | -- | SST508 name build |
| Quit Date | STQDAT | Numeric(8) | -- | Guard validation |

Access: IF keyed. CHAIN MTCHR# or STCNUM.

### 11.3 SGMTRD -- Payroll Processing Date

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | CURYM | Numeric(6) | PK | YYYYMM |
| Processing Day | SGMPRD | Numeric(2) | -- | Day of month for rollover |

Access: IF keyed. CHAIN CURYM.

### 11.4 STCPRH -- Batch Header

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK | |
| Payroll Month | STPMTH | Numeric(6) | -- | |
| Batch Type | STPTYP | Character(1) | -- | '1' or '6' |
| Batch Status | STPSTS | Character(1) | -- | 'A' |

Access: IF keyed (conditional 11056). CHAIN WTPNUM or STPNUM.

### 11.5 STCPRDL3 / STCPRD -- Class Relief Detail

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key in STCPRDL3) | Numeric(5) | PK | SETLL+READE |
| Batch Number | STPNUM / (key in STCPRD) | Numeric(8) | PK | |
| Teacher Number (in STCPRD) | STCNUM | Numeric(5) | -- | Validated against STCMST |
| Prior Confirm Flag | STPPCF | Character(1) | -- | Blank = eligible |
| HRD Approval Flag | STPAPP | Character(1) | -- | 'A'/'C' |

Access: IF keyed. STCPRDL3 conditional 11056; STCPRD conditional 19086. KRENAME used.

### 11.6 STCLPR -- Class Payroll

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key) | Numeric(6) | PK | Conditional 29010 |
| Processed Flag | STCPRF | Character(1) | -- | 'C' = processed |

### 11.x ERD Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        int TeacherNumber PK
        string FirstName
        int QuitDate
    }
    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int PayrollMonth
        string BatchType
        string BatchStatus
    }
    ClassReliefDetail_STCPRD {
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
    TeacherMaster_STCMST ||--o{ ClassReliefDetail_STCPRD : "teacher has relief records"
    AdjustmentBatchHeader_STCPRH ||--o{ ClassReliefDetail_STCPRD : "batch contains details"
    PayrollProcessingDate_SGMTRD ||--o{ AdjustmentBatchHeader_STCPRH : "month controls batch validity"
```

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Auth | User profile | SGM580 SCH level 1 | INNBR, CANCOD |
| Init | Key=1, system clock, SGMTRD, STCLPR | Date; payroll month calculation | PYYMM |
| Teacher Validation | MTCHR# | STCMST; SST508 | MTCHNM, quit check |
| Batch Validation | WTPNUM | STCPRH; type/month/status | *IN15/*IN16 flags |
| Cmd 02 Search | PYYMM, MTCHR# | STCPRDL3 scan: STPPCF=' ', STPAPP='A'/' ' | Record found -> CALL STC791 or SST221 |
| Cmd 03 Search | PYYMM, MTCHR# | STCPRDL3 scan: STPAPP='C' | Record found -> CALL STC792 or SST222 |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Search and Action Prompt

| Attribute | Value |
|---|---|
| Screen ID | STC751 |
| DDS Record Format | SCRN1 |
| Green-screen Title | HR Confirmation Of ClassRelief Payout |
| Screen Size | 24x80 |

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | 'STC751' | Constant | White |
| 1 | 18 | CTLCTR (school name) | Output | Ref MENUCTL, reverse image, white |
| 1 | 65 | 'Date:' | Constant | White |
| 1 | 71 | SCDATE | Output | 8Y date, yellow, high intensity |
| 2 | 18 | 'HR Confirmation Of ClassRelief Payout' | Constant | Reverse image, white |
| 2 | 65 | 'Time:' | Constant | White |
| 2 | 71 | TIME | Output | Yellow |
| 7 | 15 | 'Payroll Yr/Mth:' | Constant | White |
| 7 | 31 | PYYMM | Output | 6Y 0, yellow, edit code Z; *IN22 -> RI+PC |
| 9 | 15 | 'Teacher#......:' | Constant | White |
| 9 | 31 | MTCHR# | Input/Output | 5Y 0, cyan; *IN21 -> RI+PC |
| 9 | 37 | MTCHNM | Output | 40A |
| 11 | 15 | 'Payroll Batch#:' | Constant | White |
| 11 | 31 | WTPNUM | Input/Output | 8Y 0, cyan; *IN23 -> RI+PC |
| 19 | 11 | ERROR | Output | 60A, red |
| 22 | 2 | 'Cmd 01 = Return' | Constant | White |
| 22 | 23 | 'Cmd 02=SrchUnConfirmRecords' | Constant | Blue, RI |
| 22 | 55 | 'Cmd 03=SrchConfirmRecords' | Constant | Green, RI |

**Function Keys -- SCRN1:**

| Key | Indicator | Action |
|---|---|---|
| CF01 (F1) | KA | Return / Exit |
| CF02 (Cmd 02) | KB | Search Un-confirm Records |
| CF03 (Cmd 03) | KC | Search Confirm Records |
| CF07 | KG | Accept (batch search path) |

---

## 14. Reports

No printer file reports generated by STC751 or STC751CL. Sub-programs may produce reports -- unable to determine from source code (not staged).

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Parameters | Available |
|---|---|---|---|---|
| SGM580 | STC751CL | School user authority | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | Available (MMSRC) |
| DAT508 | STC751 | Get system date | SCDATE | Available (CTLSRC) |
| DAT507 | STC751 | Date conversion | INDATE, 'DMY', 'YMD', OTDATE | Available (CTLSRC) |
| SST508 | STC751 | Build teacher name | STFNAM, STLNAM, STONAM, TCHNAX | Not staged |
| STC791 | STC751 | Un-confirm Student Leave (type 6) | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |
| STC792 | STC751 | Confirm Student Leave (type 6) | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |
| SST221 | STC751 | Un-confirm Class Relief (type 1) | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |
| SST222 | STC751 | Confirm Class Relief (type 1) | QYYMM(6), QTCHR#(5), QTPNUM(8) | Not staged |

### 15.2 Display Files

| File | Used By | Purpose |
|---|---|---|
| STC751FM | STC751 | WORKSTN; SCRN1 |

### 15.3 Printer Files

None.

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,01 | "Teacher# must not be BLANK !" | Defined; code path not found in staged source | ERROR row 19 |
| ERR,02 | "Teacher is not exist, please check !" | CHAIN STCMST not found | ERROR row 19; *IN21 |
| ERR,03 | "Teacher has no MC/HL/LV Leave records !" | Defined; code path not found | ERROR row 19 |
| ERR,04 | "Teacher Payroll Processing Day not being set up !" | CHAIN SGMTRD *IN87=ON | ERROR row 19; *IN21/22 |
| ERR,05 | "Teacher does not have MC/HL/LV adjustment rec." | Defined; code path not found | ERROR row 19 |
| ERR,06 | "Payroll batch# not approved or not in payroll month." | STPMTH <> PYYMM or STPSTS <> 'A' | ERROR row 19; *IN23 |
| ERR,07 | "Payroll batch# not found in leave adjustment." | CHAIN STCPRH *IN56=ON | ERROR row 19; *IN23 |
| ERR,08 | "Please enter Teacher# or Payroll Batch#." | MTCHR#=0 AND WTPNUM=0 | ERROR row 19; *IN21/23 |
| ERR,09 | "Payroll batch# header not found.Pls check." | STCPRH not found in teacher-based scan | ERROR row 19; *IN21 |
| ERR,10 | "Batch not in approved status or rec not found." | Defined; code path not found | ERROR row 19 |
| ERR,11 | "Teacher does not have any adj rec need to be Confirmed." | Cmd 02: no un-confirmed records | ERROR row 19; *IN21 |
| ERR,12 | "Teacher does not have any confirmed rec." | Cmd 03: no confirmed records | ERROR row 19; *IN21 |
| ERR,13 | "This is not Class Relief Adjustment batch." | STPTYP <> '1' AND <> '6' | ERROR row 19; *IN23 |
| ERR,14 | "Teacher already quitted." | STQDAT <> 0 AND <= CURDTE | ERROR row 19; *IN21 |
| ERR,15 | "One of the teacher in batch missing.Pls check." | Batch-only: CHAIN STCMST *IN94 fails | ERROR row 19; *IN23 |
| ERR,16 | "One of the teacher quitted.Not allow by batch# only." | Batch-only: STQDAT <= CURDTE | ERROR row 19; *IN23 |

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| School User Authority | SGM580, group='SCH', minimum level 1 | Checked by controller |
| No HRD register check | No HRDUSR lookup in this module | Any level-1 school user can access |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu] --> STC751CL[STC751CL CLP]
    STC751CL --> SGM580[SGM580 Auth]
    STC751CL --> STC751[STC751 RPG Display]
    STC751 --> DAT508[DAT508 Get Date]
    STC751 --> DAT507[DAT507 Convert Date]
    STC751 --> SST508[SST508 Build Name]
    STC751 --> STC791[STC791 UnConfirm Type6]
    STC751 --> STC792[STC792 Confirm Type6]
    STC751 --> SST221[SST221 UnConfirm Type1]
    STC751 --> SST222[SST222 Confirm Type1]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| Menu | STC751CL | Invoke module | Menu selection |
| STC751CL | SGM580 | School user authority | Always at startup |
| STC751CL | STC751 | Display program | After SGM580 OK |
| STC751 | DAT508 | Get system date | Initialisation |
| STC751 | DAT507 | Date conversion | After DAT508 |
| STC751 | SST508 | Build teacher name | After STCMST lookup |
| STC751 | STC791 | Un-confirm Student Leave (type 6) | Cmd 02 + *IN15=ON |
| STC751 | STC792 | Confirm Student Leave (type 6) | Cmd 03 + *IN15=ON |
| STC751 | SST221 | Un-confirm Class Relief (type 1) | Cmd 02 + *IN16=ON |
| STC751 | SST222 | Confirm Class Relief (type 1) | Cmd 03 + *IN16=ON |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    STC751CL[STC751CL CLP] --> SGM580[SGM580 Auth]
    STC751CL --> STC751[STC751 RPG Display]
    STC751 --> STC751FM[(STC751FM Display File)]
    STC751 --> MENUCTL[(MENUCTL Session)]
    STC751 --> STCMST[(STCMST Teacher Master)]
    STC751 --> SGMTRD[(SGMTRD Payroll Process Date)]
    STC751 --> STCPRH[(STCPRH Batch Header)]
    STC751 --> STCPRDL3[(STCPRDL3 Detail by Tchr)]
    STC751 --> STCPRD[(STCPRD Detail by Batch)]
    STC751 --> STCLPR[(STCLPR Class Payroll)]
    STC751 --> DAT508[DAT508]
    STC751 --> DAT507[DAT507]
    STC751 --> SST508[SST508 Name Builder]
    STC751 --> STC791[STC791 UnConfirm T6]
    STC751 --> STC792[STC792 Confirm T6]
    STC751 --> SST221[SST221 UnConfirm T1]
    STC751 --> SST222[SST222 Confirm T1]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC751CL | CLP | Auth orchestration | Available (staged) |
| STC751 | RPG/400 | Validation and dispatch | Available (staged) |
| STC751FM | DDS Display File | SCRN1 | Available (staged) |
| SGM580 | RPG/400 | School user authority | Available (MMSRC) |
| DAT508/DAT507 | Utility | Date handling | Available (CTLSRC) |
| SST508 | RPG/400 | Teacher name builder | Not staged |
| STC791 | RPG/400 | Un-confirm type 6 | Not staged |
| STC792 | RPG/400 | Confirm type 6 | Not staged |
| SST221 | RPG/400 | Un-confirm type 1 | Not staged |
| SST222 | RPG/400 | Confirm type 1 | Not staged |
| MENUCTL/STCMST/SGMTRD/STCPRH/STCPRDL3/STCPRD/STCLPR | Database files | Various | Not staged (source) |

---

## 20. Logical Architecture

**Tier 1 -- CL Controller (STC751CL):** Auth and invocation only. Identical structure to STC793CL.

**Tier 2 -- RPG Display Program (STC751):** All validation and dispatch logic. Architecturally identical to STC793 but handles batch types 1 and 6. Contains significant commented-out code from earlier designs (STC754/763/764 paths).

**Tier 3 -- Sub-programs:** Four sub-programs for two actions (confirm/un-confirm) across two batch types. None staged.

---

## 21. Diagram Index

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from auth to STC791/792/SST221/222 invocation |
| Figure 2 | ERD | 11.x | 5-entity diagram: STCMST, STCPRH, STCPRD, SGMTRD, STCLPR |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> 7 sub-programs |
| Figure 4 | Component Dependency | 19 | All components, 7 database files, 4 sub-programs |

---

## 22. Technical Observations

### 22.1 Code Complexity Metrics

| Metric | Value |
|---|---|
| Total source lines | ~577 (all 3 members) |
| RPG mainline complexity | Medium-High -- flat TAG/GOTO; heavy commented-out code blocks |
| Number of decision points | ~20 |
| Number of external calls | 9 (STC751 calls 7; CLP calls 2) |
| Number of database files | 7 |
| Conditional F-specs | 4 (STCPRH/STCPRDL3: 11056; STCPRD: 19086; STCLPR: 29010) |

### 22.2 Notable Patterns

| Pattern | Notes |
|---|---|
| *IN15/*IN16 dispatch flags | Type 6 -> *IN15=ON (STC791/792); Type 1 -> *IN16=ON (SST221/222); default both ON |
| Commented-out code (STC754/763/764) | Earlier design superseded but not removed; represents technical debt |
| *IN04026 conditional | February 2026 addition (type 6 path); 4 conditional blocks added |
| KRENAME (RSTCPRD) | Same pattern as STC793 -- both STCPRD and STCPRDL3 open simultaneously |
| ERR messages 01/03/05/10 | Defined but no code path found in staged source |
| Screen title outdated | "HR Confirmation Of ClassRelief Payout" does not reflect type 6 (Student Leave) |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| STC791/STC792/SST221/SST222 | Not staged |
| SST508 | Not staged |
| Old referenced programs (STC754/763/764) | Referenced in comments only; may be decommissioned |
| STCPRD/STCPRDL3/STCPRH DDL | Derived from RPG usage only |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used By | Conditional | Available |
|---|---|---|---|---|
| MENUCTL | Physical | STC751 | No | Not staged (source) |
| STCMST | Physical | STC751 | No | Not staged (source) |
| SGMTRD | Physical | STC751 | No | Not staged (source) |
| STCPRH | Physical | STC751 | 11056 | Not staged (source) |
| STCPRDL3 | Logical | STC751 | 11056 | Not staged (source) |
| STCPRD | Physical | STC751 | 19086 | Not staged (source) |
| STCLPR | Physical | STC751 | 29010 | Not staged (source) |

### A.2 Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC751CL | School auth | Available (MMSRC) |
| DAT508 | STC751 | Get date | Available (CTLSRC) |
| DAT507 | STC751 | Date convert | Available (CTLSRC) |
| SST508 | STC751 | Name builder | Not staged |
| STC791 | STC751 | Un-confirm type 6 | Not staged |
| STC792 | STC751 | Confirm type 6 | Not staged |
| SST221 | STC751 | Un-confirm type 1 | Not staged |
| SST222 | STC751 | Confirm type 1 | Not staged |

### A.3 Display Files

| File | Available |
|---|---|
| STC751FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Copybooks/Members

None identified.

### A.6 Summary

| Category | Total | Available | Not Staged |
|---|---|---|---|
| Database files | 7 | 0 | 7 |
| Programs | 8 | 3 | 5 |
| Display files | 1 | 1 | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC751.RPG | RPG/400 OPM fixed-format | 474 |
| STC751CL.CLP | CL Program | 32 |
| STC751FM.DSPF | DDS Display File | 71 |

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in STC751_Class_Relief_Payout_Confirmation_HRD\ |

---

## Appendix D: Program Call Matrix

### D.1 STC751CL

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | School user authority |
| 2 | STC751 | &INNBR | Display program |

### D.2 STC751

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DAT508 | SCDATE | Get date |
| 2 | DAT507 | INDATE, 'DMY', 'YMD', OTDATE | Date conversion |
| 3 | SST508 | STFNAM(12), STLNAM(16), STONAM(16), TCHNAX(44) | Teacher name |
| 4 | STC791 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Un-confirm type 6 |
| 5 | STC792 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Confirm type 6 |
| 6 | SST221 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Un-confirm type 1 |
| 7 | SST222 | QYYMM(6), QTCHR#(5), QTPNUM(8) | Confirm type 1 |

### D.3 Summary

| Caller | Called Count |
|---|---|
| STC751CL | 2 |
| STC751 | 7 |
| **Total** | **9** |

---

## Appendix E: User Stories and Business Rules

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Verify School User Authority | School admin | P0 | High | Confirmed |
| US-002 | Search Un-confirmed Class Relief Records by Teacher | HR administrator | P0 | High | Confirmed |
| US-003 | Search Confirmed Class Relief Records by Teacher | HR administrator | P1 | High | Confirmed |
| US-004 | Search Class Relief Records by Batch Number | HR administrator | P0 | High | Confirmed |
| US-005 | Return to Menu | HR administrator | P0 | High | Confirmed |

### E.2 User Stories Detail

**US-001:** As a school user, I want to be authenticated, so that only authorised staff access this module. BR-001. P0 High.
**US-002:** As an HR administrator, I want to find un-confirmed class relief records for a teacher, so that I can confirm them. BR-002, BR-003, BR-004, BR-007, BR-011. P0 High.
**US-003:** As an HR administrator, I want to find confirmed records, so that I can review or un-confirm them. BR-002, BR-003, BR-005, BR-011. P1 High.
**US-004:** As an HR administrator, I want to process a whole approved batch. BR-006, BR-008, BR-009, BR-010, BR-011. P0 High.
**US-005:** As an HR administrator, I want to exit without changes. P0 High.

### E.3 Business Rules Catalog

| ID | Rule | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | SGM580 group SCH level 1 required | Security | P0 | Yes |
| BR-002 | Teacher Number must exist in teacher master | Reference | P0 | Yes |
| BR-003 | Teacher must not have quit date on or before today | Active Status | P0 | Yes |
| BR-004 | At least one approved un-confirmed record must exist (Cmd 02) | Search Guard | P0 | Yes |
| BR-005 | At least one confirmed record must exist (Cmd 03) | Search Guard | P1 | Yes |
| BR-006 | Batch type must be 1 or 6 | Type Validation | P0 | Yes |
| BR-007 | SGMTRD must have processing date for current year/month | System Setup | P0 | Yes |
| BR-008 | At least Teacher# or Batch# must be entered | Mandatory Entry | P0 | Yes |
| BR-009 | Payroll batch header must exist | Reference | P0 | Yes |
| BR-010 | Batch-only: all teachers must be active | Batch Integrity | P0 | Yes |
| BR-011 | Sub-program selection based on batch type (1=SST221/222, 6=STC791/792) | Dispatch Rule | P0 | Yes |

Full business-view documents: STC751-Business-Rules-Wiki.md and STC751-User-Stories.md in the same folder.

---

*End of STC751 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC751_Class_Relief_Payout_Confirmation_HRD\*
