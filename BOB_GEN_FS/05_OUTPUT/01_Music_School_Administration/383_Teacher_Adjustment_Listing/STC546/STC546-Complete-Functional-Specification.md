# STC546 -- Teacher Adjustment Listing
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Teacher Adjustment Listing
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from authentication to report dispatch |
| Figure 2 | ERD | 11.x | Entity relationships for STCPRH and reference files |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> report programs |
| Figure 4 | Component Dependency | 19 | All components, files, and report programs |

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
| STC546.RPG | RPG/400 OPM fixed-format | 197 | BIBASSRC/SCSRC | Display program: batch lookup, header display, Cmd 02 (STC544 search), return batch# and type to CLP |
| STC546CL.CLP | CL Program | 109 | BIBASSRC/SCSRC | Controller: SGM580 auth, call STC546, MENU16, type-based report dispatch (7 types) |
| STC546FM.DSPF | DDS Display File | 90 | BIBASSRC/SCSRC | SCRN1: single-screen print prompt with batch header display fields |

**AS/400 Files Downloaded:** None (all source pre-staged in 01_SOURCE_FILE\STC546_Teacher_Adjustment_Listing\)

### 1.2 Scope

STC546 is a print parameter confirmation module for Teacher Adjustment Listings. It
validates the adjustment batch, displays its header details, and delegates report
generation to one of seven report programs (types 1-7). The module has been enhanced
six times between 2013 and 2026 to support new adjustment types. All report programs are
called by the CLP controller, not the RPG display program.

---

## 2. Program Overview

### 2.1 STC546CL.CLP -- Controller Program

| Attribute | Value |
|---|---|
| Program Name | STC546CL |
| Type | CL Program (Controller) |
| Library | BIBASSRC/SCSRC |
| Lines | 109 |
| Purpose | SGM580 auth; call STC546; MENU16 key 8228; type-based report dispatch |
| Auth Check | SGM580 group 'SCH', minimum level 1; &CANCOD must equal 'OK' |
| Key Variables | &INNBR, &KEY1, &BATCH(8,0), &TYPE(1A), &BATCHC(8A), &JOBQ |
| Report Dispatch | 7 IF blocks based on &TYPE ('1'-'7') |

### 2.2 STC546.RPG -- Display Program

| Attribute | Value |
|---|---|
| Program Name | STC546 |
| Type | RPG/400 OPM fixed-format |
| Library | BIBASSRC/SCSRC |
| Lines | 197 |
| Purpose | Batch lookup, header display, search (STC544), return XCMDKY/BATCH#/STPTYP |
| Entry Parameters | INNUMB(5,0), XCMDKY(2A), BATCH#(8,0), STPTYP(1A) |
| Subroutines | INIT (clear all display fields) |
| Files Accessed | STC546FM (WORKSTN), MENUCTL (IF), TBLSTR (IF K), TBLFLD (IF K), SCHUSR (IF K), STCPRH (IF K) |
| External Calls | DATE10, DAT507, STC544 |

### 2.3 STC546FM.DSPF -- Display File

| Attribute | Value |
|---|---|
| Member Name | STC546FM |
| Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 90 |
| Record Formats | SCRN1 (single screen) |
| Screen Size | 24x80 (*DS3) |
| Screen Title | 'Teacher Adjustment Printing' |

---

## 3. Functional Specification

### 3.1 Mainline -- Initialisation

| Attribute | Value |
|---|---|
| Function Name | Initialisation |
| Trigger | Program entry (*ENTRY PLIST) |
| Processing | 1. Receive INNUMB, XCMDKY, BATCH#, STPTYP. 2. OPEN MENUCTL; CHAIN key=1; CLOSE MENUCTL. 3. CALL DATE10 -> SYSDAT. 4. TIME -> TTIME. 5. CALL DAT507 (DMY->YMD) -> CURDTE. 6. MOVEL CURDTE -> CURYM. 7. EXSR INIT (clear all display fields). |
| Files Used | MENUCTL |
| Programs Called | DATE10, DAT507 |

### 3.2 INIT Subroutine

| Attribute | Value |
|---|---|
| Function Name | INIT |
| Description | Clears all batch header display fields (STRNUM, STSHRT, STPSTS, SDSC, STPBAM, STPCID, CRENAM, CREDTE, STPCTI, STPAID, APRNAM, APRDTE, STPATI) |
| Called By | Mainline at startup; called again when batch not found |

### 3.3 SCRN1 Processing -- Batch Entry and Display

| Attribute | Value |
|---|---|
| Function Name | SCRN1 Batch Entry and Display |
| Trigger | After INIT; loops on TAG START |
| Processing | 1. TAG START. EXFMT SCRN1. Clear indicators 21-26, clear ERROR. 2. KA -> MOVE 'KA' XCMDKY; GOTO END. 3. KB (Cmd 02) -> CALL STC544(BATCH#, CURYM, INNUMB). 4. CHAIN STCPRH with BATCH#: if not found (*IN99=ON) -> EXSR INIT; ERR,1; *IN22=ON; GOTO START. 5. If found: CHAIN TBLSTR (STRNUM). RTRSTS key (STPSTS table + STPSTS value) -> CHAIN TBLFLD -> SDSC. CHAIN SCHUSR (STPCID) -> CRENAM. CHAIN SCHUSR (STPAID) -> APRNAM. CALL DAT507 (STPCDT YMD->DMY) -> CREDTE. CALL DAT507 (STPADT YMD->DMY) -> APRDTE. Set DESC label based on STPTYP (1=ClsRelf, 2=Adjment, 3=ExamFee, 4=Inctive, 5=Token, 6=StdRelf, 7=GrdInct). 6. NKG -> GOTO START (Cmd 07 not pressed). 7. MOVE 'KG' XCMDKY. GOTO END. |
| Files Used | STCPRH, TBLSTR, TBLFLD, SCHUSR |
| Programs Called | STC544, DAT507 (x2) |
| Error Codes | ERR,1 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CLP Controller (STC546CL) | Auth, program invocation, MENU16, type-based report dispatch | None | Printed reports | SGM580, MENU16, 7 report programs |
| Display Program (STC546) | Batch lookup, header display, search dispatch | INNUMB, BATCH# | XCMDKY='KG'/'KA', BATCH#, STPTYP | DATE10, DAT507, STC544, 5 database files |
| Report Programs (type 1-7) | Print adjustment listings | &BATCHC | Printed output | Not staged |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects the module from the menu.
2. STC546CL: SGM580 auth (SCH, level 1). If not OK: GOTO END.
3. STC546CL calls STC546(&INNBR, &KEY1, &BATCH, &TYPE).
4. STC546: MENUCTL key=1; DATE10/DAT507 for CURDTE; EXSR INIT; EXFMT SCRN1.
5. User enters Batch Number or presses Cmd 02 -> STC544 (batch search) -> BATCH# populated.
6. CHAIN STCPRH (BATCH#). If not found: EXSR INIT; ERR,1; *IN22=ON; GOTO START.
7. If found: CHAIN TBLSTR, CHAIN TBLFLD (RTRSTS key), CHAIN SCHUSR (x2), DAT507 (x2). Set DESC. SCRN1 displayed with header.
8. NKG -> GOTO START (wait for Cmd 07).
9. KA -> XCMDKY='KA'; GOTO END -> CLP GOTO END.
10. KG -> XCMDKY='KG'; GOTO END -> return to CLP with &BATCH=BATCH# and &TYPE=STPTYP.
11. CLP: MENU16 key 8228 -> &JOBQ; CHGVAR &BATCHC=&BATCH.
12. CLP dispatches based on &TYPE:
    - '7': OVRPRTF SXM715RP; CALL SXM715(&BATCHC); OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - '6': OVRPRTF SST220RP; CALL SST220(&BATCHC); OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - '5': OVRPRTF STC547R2; CALL STC547(&BATCHC); CALL STC890CL(&BATCHC)
    - '4': OVRPRTF STC547R2; CALL STC547(&BATCHC); CALL STC876CL(&BATCHC)
    - '3': SBMJOB CMD(CALL SXM664CL(&BATCHC)) JOB(STC546) JOBQ(&JOBQ)
    - '2': OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - '1': OVRPRTF STC755RP; CALL STC755(&BATCHC)
13. CLP ENDPGM.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[User selects module] --> B[STC546CL: SGM580 auth]
    B --> C{CANCOD = OK}
    C -->|No| Z[END]
    C -->|Yes| D[STC546: init MENUCTL DATE10 DAT507]
    D --> E[EXSR INIT clear fields]
    E --> F[TAG START: EXFMT SCRN1]
    F --> G{KA F1}
    G -->|Yes| Z
    G -->|No| H{KB Cmd02}
    H -->|Yes| I[CALL STC544 batch search]
    I --> J[CHAIN STCPRH]
    H -->|No| J
    J --> K{Batch found}
    K -->|No ERR1| E
    K -->|Yes| L[Lookup TBLSTR TBLFLD SCHUSR x2 DAT507 x2 set DESC]
    L --> F
    F --> M{KG Cmd07}
    M -->|No| F
    M -->|Yes| N[Return XCMDKY=KG BATCH STPTYP to CLP]
    N --> O[CLP: MENU16 key 8228]
    O --> P{Batch type}
    P -->|1| Q[STC755]
    P -->|2| R[STC547]
    P -->|3| S[SBMJOB SXM664CL]
    P -->|4| T[STC547 + STC876CL]
    P -->|5| U[STC547 + STC890CL]
    P -->|6| V[SST220 + STC547]
    P -->|7| W[SXM715 + STC547]
    Q --> Z
    R --> Z
    S --> Z
    T --> Z
    U --> Z
    V --> Z
    W --> Z
```

---

## 6. Decision Logic

### 6.1 SGM580 Authority Check

| Condition | Action |
|---|---|
| &CANCOD = 'OK' | Call STC546 |
| &CANCOD <> 'OK' | GOTO END |

### 6.2 Batch Lookup

| Condition | Action |
|---|---|
| CHAIN STCPRH found | Display header; proceed |
| CHAIN STCPRH not found (*IN99=ON) | EXSR INIT; ERR,1; *IN22=ON; GOTO START |

### 6.3 Adjustment Type Dispatch (CLP)

| &TYPE | Report Programs Called | Method |
|---|---|---|
| '1' | STC755 (OVRPRTF STC755RP) | Interactive CALL |
| '2' | STC547 (OVRPRTF STC547R2) | Interactive CALL |
| '3' | SXM664CL | SBMJOB on &JOBQ |
| '4' | STC547 (OVRPRTF STC547R2) then STC876CL | Interactive CALL x2 |
| '5' | STC547 (OVRPRTF STC547R2) then STC890CL | Interactive CALL x2 |
| '6' | SST220 (OVRPRTF SST220RP) then STC547 (OVRPRTF STC547R2) | Interactive CALL x2 |
| '7' | SXM715 (OVRPRTF SXM715RP) then STC547 (OVRPRTF STC547R2) | Interactive CALL x2 |

### 6.4 Adjustment Type Label (RPG)

| STPTYP | DESC value |
|---|---|
| '7' | 'GrdInct' |
| '6' | 'StdRelf' |
| '5' | 'Token  ' |
| '4' | 'Inctive' |
| '3' | 'ExamFee' |
| '2' | 'Adjment' |
| '1' | 'ClsRelf' |

---

## 7. State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Initialising | -- | Program entry | Date init, INIT subroutine, SCRN1 displayed |
| Waiting for Entry | -- | EXFMT SCRN1 | User enters batch or presses key |
| Batch Not Found | *IN22=ON | CHAIN STCPRH fails | INIT called; redisplay SCRN1 with error |
| Batch Displayed | -- | CHAIN STCPRH success | Awaiting Cmd 07 |
| Return to CLP (KA) | XCMDKY='KA' | F1 pressed | CLP GOTO END |
| Return to CLP (KG) | XCMDKY='KG' | Cmd 07 pressed | CLP dispatches report program |
| Report Printed | -- | Report program returns | CLP ENDPGM |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | SGM580 group SCH minimum level 1 required | STC546CL.CLP | 2001-07-11 |
| BR-002 | Adjustment Batch Number must exist in STCPRH | STC546.RPG -- CHAIN STCPRH *IN99 | 2001-07-11 |
| BR-003 | Full batch header displayed (school, month, status, amount, type, creator, approver) before print accepted | STC546.RPG -- TBLSTR/TBLFLD/SCHUSR lookups + DAT507 | 2013-08-20 |
| BR-004 | Report program selected based on batch type (1-7) | STC546CL.CLP -- IF TYPE EQ blocks | 2001-07-11 (types 3-7 added 2015-2026) |
| BR-005 | Printer override applied before report programs (PAGESIZE 180, CPI 12, DUPLEX) | STC546CL.CLP -- OVRPRTF statements | 2001-07-11 |
| BR-006 | Type 3 (Exam Fee) submitted as background job | STC546CL.CLP -- SBMJOB SXM664CL | 2015-11-18 |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | SGM580 returns CANCOD='OK' | &CANCOD *NE 'OK' | GOTO END in CLP |
| V-002 | STCPRH has record for BATCH# | *IN99=ON | EXSR INIT; ERR,1; *IN22=ON; redisplay SCRN1 |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Adjustment Batch | The core entity -- a payroll adjustment batch | BATCH#, STRNUM, STPMTH, STPSTS, STPTYP, STPBAM, STPCID, STPCDT, STPCTI, STPAID, STPADT, STPATI | STCPRH | Validated and displayed; type drives report routing |
| School | The school associated with the batch | STRNUM, STSHRT | TBLSTR | Short name displayed |
| Batch Status | Approval/processing status | STPSTS, SDSC | TBLFLD (STPSTS) | Description displayed |
| Creator | The user who created the batch | STPCID, CRENAM, CREDTE | SCHUSR | Name and date displayed |
| Approver | The user who approved the batch | STPAID, APRNAM, APRDTE | SCHUSR | Name and date displayed |
| Adjustment Type | Category of the batch (1-7) | STPTYP, DESC | -- | Determines report program in CLP |

---

## 11. Database Analysis

### 11.1 MENUCTL

Access: IF (non-keyed). OPEN/CHAIN key=1/CLOSE. Read-only. School name only.

### 11.2 TBLSTR -- School/Store Table

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric(3) | PK | From STCPRH |
| School Short Name | STSHRT | Character(8) | -- | Displayed on SCRN1 |

Access: IF keyed. CHAIN STRNUM. Read-only.

### 11.3 TBLFLD -- Table Field Reference

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | FLD1 | Character(6) | PK | 'STPSTS' |
| Code Value | FLD2 | Character(6) | PK | STPSTS value |
| Description | TBLDSC | Character(35) | -- | Stored as SDSC |

Access: IF keyed. CHAIN RTRSTS (FLD1+FLD2). Read-only.

### 11.4 SCHUSR -- School User

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Internal Number | (key) | Numeric(5) | PK | STPCID or STPAID |
| User Name | SCHNAM | Character(40) | -- | Stored as CRENAM or APRNAM |

Access: IF keyed. CHAIN STPCID; CHAIN STPAID. Read-only. Two reads per batch.

### 11.5 STCPRH -- Adjustment Batch Header

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | BATCH# | Numeric(8) | PK | Entered by user |
| School Number | STRNUM | Numeric(3) | -- | FK to TBLSTR |
| Payroll Month | STPMTH | Numeric(6) | -- | Displayed YYYYMM |
| Batch Status | STPSTS | Character(1) | -- | FK to TBLFLD |
| Batch Type | STPTYP | Character(1) | -- | 1-7; drives report routing |
| Total Batch Amount | STPBAM | Numeric(9,2) | -- | Signed display |
| Creator User ID | STPCID | Numeric(5) | -- | FK to SCHUSR |
| Creation Date | STPCDT | Numeric(8) | -- | YMD |
| Creation Time | STPCTI | Numeric(6) | -- | HHMMSS |
| Approver User ID | STPAID | Numeric(5) | -- | FK to SCHUSR |
| Approval Date | STPADT | Numeric(8) | -- | YMD |
| Approval Time | STPATI | Numeric(6) | -- | HHMMSS |

Access: IF keyed. CHAIN BATCH#. Read-only.

### 11.x ERD Diagram

```mermaid
erDiagram
    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int SchoolNumber FK
        string BatchStatus FK
        string BatchType
        decimal TotalAmount
        int CreatorUserId FK
        int ApproverUserId FK
    }
    SchoolStore_TBLSTR {
        int SchoolNumber PK
        string SchoolShortName
    }
    TableField_TBLFLD {
        string TableName PK
        string CodeValue PK
        string Description
    }
    SchoolUser_SCHUSR {
        int UserNumber PK
        string UserName
    }
    AdjustmentBatchHeader_STCPRH }|--|| SchoolStore_TBLSTR : "school name"
    AdjustmentBatchHeader_STCPRH }|--o| TableField_TBLFLD : "status description"
    AdjustmentBatchHeader_STCPRH }|--o| SchoolUser_SCHUSR : "creator"
    AdjustmentBatchHeader_STCPRH }|--o| SchoolUser_SCHUSR : "approver"
```

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Auth | User profile | SGM580 SCH level 1 | INNBR, CANCOD |
| Init | Key=1, system clock | MENUCTL; DATE10/DAT507 | CTLCTR, CURDTE, CURYM |
| Batch Entry | BATCH# (user input or STC544) | CHAIN STCPRH | Batch header fields |
| Reference Lookup | STRNUM, STPSTS, STPCID, STPAID | TBLSTR, TBLFLD, SCHUSR x2, DAT507 x2 | STSHRT, SDSC, CRENAM, APRNAM, CREDTE, APRDTE |
| Print Dispatch | BATCH#, STPTYP | CLP IF blocks; MENU16; OVRPRTF; CALL/SBMJOB | Printed report(s) |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Print Prompt

| Attribute | Value |
|---|---|
| Screen ID | STC546 |
| DDS Record Format | SCRN1 |
| Green-screen Title | Teacher Adjustment Printing |
| Screen Size | 24x80 |

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | 'STC546' | Constant | White |
| 1 | 18 | CTLCTR | Output | 40A, reverse image, white |
| 1 | 63 | 'Date.:' | Constant | White |
| 1 | 70 | SYSDAT | Output | 8Y date, yellow, underline |
| 2 | 18 | 'Teacher Adjustment Printing' | Constant | Reverse image, white |
| 2 | 63 | 'Time.:' | Constant | White |
| 2 | 70 | TIME | Output | Yellow, underline |
| 5 | 12 | 'Adjustment Batch#.:' | Constant | White |
| 5 | 32 | BATCH# | Input/Output | 8Y 0, edit code Z; *IN22 -> RI+PC |
| 7 | 12 | 'Store / School.....:' | Constant | White |
| 7 | 32 | STRNUM | Output | 3Y 0, blue, edit code 4 |
| 7 | 36 | STSHRT | Output | 8A, pink (school short name) |
| 9 | 12 | 'Adjustment YYYYMM.:' | Constant | White |
| 9 | 32 | STPMTH | Output | 6,0, green, edit code Z |
| 9 | 40 | 'Status:' | Constant | White |
| 9 | 48 | STPSTS | Output | 1A, blue |
| 9 | 50 | SDSC | Output | 40A, pink (status description) |
| 10 | 12 | 'Adjustment Type....:' | Constant | White |
| 10 | 32 | DESC | Output | 8A, red, high intensity, reverse image |
| 10 | 41 | STPTYP | Output | 1A |
| 12 | 12 | 'Total Amount.......:' | Constant | White |
| 12 | 32 | STPBAM | Output | 9Y 2, blue, edit code L |
| 14 | 12 | 'Created By.........:' | Constant | White |
| 14 | 32 | STPCID | Output | 5,0, yellow, edit code Z |
| 14 | 38 | CRENAM | Output | 40A, pink |
| 15 | 12 | 'Created Date/Time..:' | Constant | White |
| 15 | 32 | CREDTE | Output | 8Y 0, blue, DD/MM/YYYY |
| 15 | 43 | STPCTI | Output | 6Y 0, green, HH:MM:SS |
| 17 | 12 | 'Approved By........:' | Constant | White |
| 17 | 32 | STPAID | Output | 5,0, yellow |
| 17 | 38 | APRNAM | Output | 40A, pink |
| 18 | 12 | 'Approved Date/Time.:' | Constant | White |
| 18 | 32 | APRDTE | Output | 8Y 0, blue, DD/MM/YYYY |
| 18 | 43 | STPATI | Output | 6Y 0, green, HH:MM:SS |
| 20 | 11 | ERROR | Output | 60A, high intensity, red |
| 21 | 2 | CTLSCR | Output | 78A, white |
| 22 | 2 | 'Cmd 01 = Return' | Constant | White |
| 22 | 29 | 'Cmd 02 = Srch Batch' | Constant | White |
| 22 | 59 | 'Cmd 07 = Accept Print' | Constant | Red |

**Function Keys:**

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return |
| CF02 | KB | Search Batch (STC544) |
| CF07 | KG | Accept Print |

---

## 14. Reports

| Report | Program | Trigger | Type | Notes |
|---|---|---|---|---|
| Class Relief Payout List | STC755 | Batch type 1 | Interactive | OVRPRTF STC755RP applied |
| Normal Adjustment Listing | STC547 | Batch types 2, 4, 5, 6, 7 | Interactive | OVRPRTF STC547R2 applied |
| Exam Fee Listing | SXM664CL | Batch type 3 | Background job | SBMJOB on &JOBQ |
| Fixed Pay Incentive Supplement | STC876CL | Batch type 4 (after STC547) | Interactive | No OVRPRTF; not staged |
| Token Payment Supplement | STC890CL | Batch type 5 (after STC547) | Interactive | No OVRPRTF; not staged |
| Student Medical Leave Relief | SST220 | Batch type 6 (before STC547) | Interactive | OVRPRTF SST220RP applied |
| Teacher Exam Grade Incentive | SXM715 | Batch type 7 (before STC547) | Interactive | OVRPRTF SXM715RP applied |

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Parameters | Available |
|---|---|---|---|---|
| SGM580 | STC546CL | School user authority | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | Available (MMSRC) |
| DATE10 | STC546 | Get current date | SYSDAT | Available (CTLSRC) |
| DAT507 | STC546 (x3) | Date conversions | INDATE, INFORM, OTFORM, OTDATE | Available (CTLSRC) |
| STC544 | STC546 | Batch search | BATCH#(8), CURYM(6), INNUMB(5) | Not staged |
| MENU16 | STC546CL | Job queue lookup (key 8228) | &CTLQS, &CTLQDS, ... &CTLQAL | Available (CTLSRC) |
| STC755 | STC546CL | Class Relief Payout List | &BATCHC(8) | Not staged |
| STC547 | STC546CL | Normal/multi-type listing | &BATCHC(8) | Not staged |
| SXM664CL | STC546CL (SBMJOB) | Exam Fee Listing | &BATCHC(8) | Not staged |
| STC876CL | STC546CL | Fixed Pay Incentive supplement | &BATCHC(8) | Not staged |
| STC890CL | STC546CL | Token Payment supplement | &BATCHC(8) | Not staged |
| SST220 | STC546CL | Student Medical Leave Relief | &BATCHC(8) | Not staged |
| SXM715 | STC546CL | Exam Grade Incentive | &BATCHC(8) | Not staged |

### 15.2 Display Files

| File | Used By | Purpose |
|---|---|---|
| STC546FM | STC546 | WORKSTN; SCRN1 |

### 15.3 Printer Files (Override Targets)

| Printer File | Type | Applied For |
|---|---|---|
| STC755RP | Printer file | Type 1 (OVRPRTF CPI=12 DUPLEX) |
| STC547R2 | Printer file | Types 2, 4, 5, 6, 7 (OVRPRTF CPI=12 DUPLEX) |
| SST220RP | Printer file | Type 6 (OVRPRTF CPI=12 DUPLEX) |
| SXM715RP | Printer file | Type 7 (OVRPRTF CPI=12 DUPLEX) |

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Adjustment Batch Not exist, please check !" | CHAIN STCPRH *IN99=ON | ERROR row 20; *IN22 highlights BATCH# |

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| School User Authority | SGM580, group='SCH', minimum level 1 | Checked by controller |
| No per-batch authority | No school-level check per batch | Any level-1 user can print any batch |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu] --> STC546CL[STC546CL CLP]
    STC546CL --> SGM580[SGM580 Auth]
    STC546CL --> STC546[STC546 RPG Display]
    STC546 --> DATE10[DATE10]
    STC546 --> DAT507[DAT507]
    STC546 --> STC544[STC544 Batch Search]
    STC546CL --> MENU16[MENU16 Job Queue]
    STC546CL --> STC755[STC755 Type1]
    STC546CL --> STC547[STC547 Types 2 4 5 6 7]
    STC546CL --> SXM664CL[SXM664CL Type3 SBMJOB]
    STC546CL --> STC876CL[STC876CL Type4]
    STC546CL --> STC890CL[STC890CL Type5]
    STC546CL --> SST220[SST220 Type6]
    STC546CL --> SXM715[SXM715 Type7]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| Menu | STC546CL | Invoke module | Menu selection |
| STC546CL | SGM580 | School auth | Always |
| STC546CL | STC546 | Display program | After SGM580 OK |
| STC546 | DATE10 | Current date | Initialisation |
| STC546 | DAT507 | Date conversions | Initialisation + batch display |
| STC546 | STC544 | Batch search | Cmd 02 (KB) |
| STC546CL | MENU16 | Job queue key 8228 | After KG returned |
| STC546CL | STC755 | Type 1 report | &TYPE='1' |
| STC546CL | STC547 | Types 2/4/5/6/7 report | &TYPE in (2,4,5,6,7) |
| STC546CL | SXM664CL (SBMJOB) | Type 3 exam fee (batch) | &TYPE='3' |
| STC546CL | STC876CL | Type 4 supplement | &TYPE='4' (after STC547) |
| STC546CL | STC890CL | Type 5 supplement | &TYPE='5' (after STC547) |
| STC546CL | SST220 | Type 6 primary | &TYPE='6' (before STC547) |
| STC546CL | SXM715 | Type 7 primary | &TYPE='7' (before STC547) |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    STC546CL[STC546CL CLP] --> SGM580[SGM580 Auth]
    STC546CL --> STC546[STC546 RPG]
    STC546CL --> MENU16[MENU16 Job Queue]
    STC546CL --> STC755[STC755 Rpt T1]
    STC546CL --> STC547[STC547 Rpt T2+]
    STC546CL --> SXM664CL[SXM664CL Rpt T3]
    STC546CL --> STC876CL[STC876CL Rpt T4]
    STC546CL --> STC890CL[STC890CL Rpt T5]
    STC546CL --> SST220[SST220 Rpt T6]
    STC546CL --> SXM715[SXM715 Rpt T7]
    STC546 --> STC546FM[(STC546FM Display)]
    STC546 --> MENUCTL[(MENUCTL Session)]
    STC546 --> TBLSTR[(TBLSTR School)]
    STC546 --> TBLFLD[(TBLFLD Status)]
    STC546 --> SCHUSR[(SCHUSR User)]
    STC546 --> STCPRH[(STCPRH Batch Header)]
    STC546 --> DATE10[DATE10]
    STC546 --> DAT507[DAT507]
    STC546 --> STC544[STC544 Batch Search]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC546CL | CLP | Auth and report dispatch | Available (staged) |
| STC546 | RPG/400 | Display and batch lookup | Available (staged) |
| STC546FM | DDS | SCRN1 | Available (staged) |
| SGM580/DATE10/DAT507/MENU16 | Utilities | Auth and date | Available |
| STC544 | RPG/400 | Batch search | Not staged |
| STC547/STC755/SXM664CL/STC876CL/STC890CL/SST220/SXM715 | Report programs | 7 report types | Not staged |
| MENUCTL/TBLSTR/TBLFLD/SCHUSR/STCPRH | Database files | Reference and batch header | Not staged (source) |

---

## 20. Logical Architecture

**Tier 1 -- CL Controller:** Auth + type-based report routing. All 7 report dispatch paths reside here. OVRPRTF applied before each interactive report call.

**Tier 2 -- RPG Display:** Batch selection, header display, search delegation to STC544. Returns XCMDKY='KG' + BATCH# + STPTYP to CLP.

**Tier 3 -- Report Programs:** 7 report programs (all not staged). STC547 is called for 5 of the 7 types (sometimes as primary, sometimes as supplement).

---

## 21. Diagram Index

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from auth to 7-way report dispatch |
| Figure 2 | ERD | 11.x | STCPRH + 3 reference files |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> STC544 + 7 report programs |
| Figure 4 | Component Dependency | 19 | Full dependency map |

---

## 22. Technical Observations

### 22.1 Code Complexity Metrics

| Metric | Value |
|---|---|
| Total source lines | ~396 (all 3 members) |
| RPG complexity | Low -- single SCRN1, INIT subroutine, flat mainline |
| CLP complexity | Medium -- 7 IF blocks for type dispatch |
| External calls (RPG) | 3 (DATE10, DAT507, STC544) |
| External calls (CLP) | 10+ (SGM580, MENU16, 7 report programs) |
| Database files (RPG) | 5 |

### 22.2 Notable Patterns

| Pattern | Notes |
|---|---|
| Type expansion over time | Originally types 1-2 (2001); type 3 added 2015; type 4 (2021); type 5 (2024); type 6 (2026-01); type 7 (2026-04) |
| STC547 used for 5 types | STC547 is the common listing program used for types 2, 4, 5, 6, 7; each time with different supplementary programs |
| MSGJOBQ commented out | Originally type 3 (SBMJOB SXM664CL) called MSGJOBQ; this was commented out -- no submission feedback now |
| Former SBMJOB for type 1 | Type 1 originally used SBMJOB for STC755; changed to interactive CALL (commented lines in CLP) |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| STC544, STC547, STC755, SXM664CL, STC876CL, STC890CL, SST220, SXM715 | Not staged |
| STCPRH/TBLSTR/TBLFLD/SCHUSR DDL | Not staged |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Available |
|---|---|---|
| MENUCTL | IF | Not staged (source) |
| TBLSTR | IF K | Not staged (source) |
| TBLFLD | IF K | Not staged (source) |
| SCHUSR | IF K | Not staged (source) |
| STCPRH | IF K | Not staged (source) |

### A.2 Programs

| Program | Purpose | Available |
|---|---|---|
| SGM580 | School auth | Available (MMSRC) |
| DATE10 | Current date | Available (CTLSRC) |
| DAT507 | Date convert | Available (CTLSRC) |
| STC544 | Batch search | Not staged |
| MENU16 | Job queue | Available (CTLSRC) |
| STC755 | Report type 1 | Not staged |
| STC547 | Report types 2/4/5/6/7 | Not staged |
| SXM664CL | Report type 3 (batch) | Not staged |
| STC876CL | Report type 4 supplement | Not staged |
| STC890CL | Report type 5 supplement | Not staged |
| SST220 | Report type 6 | Not staged |
| SXM715 | Report type 7 | Not staged |

### A.3 Display Files

| File | Available |
|---|---|
| STC546FM | Available (staged) |

### A.4 Printer Files (override targets only)

| File | Available |
|---|---|
| STC755RP | Not staged (source) |
| STC547R2 | Not staged (source) |
| SST220RP | Not staged (source) |
| SXM715RP | Not staged (source) |

### A.5 Copybooks

None identified.

### A.6 Summary

| Category | Total | Available | Not Staged |
|---|---|---|---|
| Database files | 5 | 0 | 5 |
| Programs | 12 | 4 | 8 |
| Display files | 1 | 1 | 0 |
| Printer files (overrides) | 4 | 0 | 4 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC546.RPG | RPG/400 OPM | 197 |
| STC546CL.CLP | CL Program | 109 |
| STC546FM.DSPF | DDS Display File | 90 |

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in STC546_Teacher_Adjustment_Listing\ |

---

## Appendix D: Program Call Matrix

### D.1 STC546CL

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | Auth |
| 2 | STC546 | &INNBR, &KEY1, &BATCH, &TYPE | Display program |
| 3 | MENU16 | &CTLQS(8228), ... &CTLQAL | Job queue |
| 4 | STC755 | &BATCHC | Type 1 report |
| 5 | STC547 | &BATCHC | Types 2/4/5/6/7 |
| 6 | SXM664CL (SBMJOB) | &BATCHC | Type 3 batch |
| 7 | STC876CL | &BATCHC | Type 4 supplement |
| 8 | STC890CL | &BATCHC | Type 5 supplement |
| 9 | SST220 | &BATCHC | Type 6 primary |
| 10 | SXM715 | &BATCHC | Type 7 primary |

### D.2 STC546

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DATE10 | SYSDAT | Current date |
| 2 | DAT507 (init) | SYSDAT, 'DMY', 'YMD', OTDATE | Current date YMD |
| 3 | STC544 | BATCH#(8), CURYM(6), INNUMB(5) | Batch search |
| 4 | DAT507 (STPCDT) | STPCDT, 'YMD', 'DMY', OTDATE | Creation date DMY |
| 5 | DAT507 (STPADT) | STPADT, 'YMD', 'DMY', OTDATE | Approval date DMY |

### D.3 Summary

| Caller | Count |
|---|---|
| STC546CL | 10 |
| STC546 | 5 |
| **Total** | **15** |

---

## Appendix E: User Stories and Business Rules

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Verify School User Authority | School admin | P0 | High | Confirmed |
| US-002 | Enter Adjustment Batch Number | Payroll administrator | P0 | High | Confirmed |
| US-003 | Search for Adjustment Batch | Payroll administrator | P1 | High | Confirmed (STC544 not staged) |
| US-004 | Print Adjustment Listing | Payroll administrator | P0 | High | Confirmed (report programs not staged) |

### E.2 User Stories Detail

**US-001:** As a school user, I want to be authenticated. BR-001. P0 High.
**US-002:** As a payroll administrator, I want to enter a batch number and see its details before printing. BR-002, BR-003. P0 High.
**US-003:** As a payroll administrator, I want to search for a batch. BR-002. P1 High.
**US-004:** As a payroll administrator, I want to print the adjustment listing. BR-004, BR-005, BR-006. P0 High.

### E.3 Business Rules Catalog

| ID | Rule | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | SGM580 group SCH level 1 required | Security | P0 | Yes |
| BR-002 | Adjustment Batch Number must exist in STCPRH | Reference | P0 | Yes |
| BR-003 | Full batch header displayed before Cmd 07 accepted | Confirmation | P0 | Yes |
| BR-004 | Report program selected based on batch type (1-7) | Business Logic | P0 | Yes |
| BR-005 | Printer override applied before report programs | Print Config | P0 | Yes |
| BR-006 | Type 3 submitted as background batch job | Batch Processing | P1 | Yes |

Full business-view documents: STC546-Business-Rules-Wiki.md and STC546-User-Stories.md in the same folder.

---

*End of STC546 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC546_Teacher_Adjustment_Listing\*
