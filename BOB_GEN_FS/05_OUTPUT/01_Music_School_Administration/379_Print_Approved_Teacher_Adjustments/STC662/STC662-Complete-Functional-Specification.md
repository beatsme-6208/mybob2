# STC662 -- Print Approved Teacher Adjustments
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Print Approved Teacher Adjustments
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | End-to-end flow from authentication to batch job submission |
| Figure 2 | ERD | 11.x | Entity relationships for MENUCTL, HRDUSR, TBLFLD, STCPRHL1 |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> called programs |
| Figure 4 | Component Dependency | 19 | All components and database files |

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
| STC662.RPG | RPG/400 (OPM fixed-format) | 191 | BIBASSRC/SCSRC | Display program: HRD check, parameter entry/validation, parameter passing to controller |
| STC662CL.CLP | CL Program | 57 | BIBASSRC/SCSRC | Controller: school auth (SGM580), call STC662, batch job submission (STC663) via SBMJOB |
| STC662FM.DSPF | DDS Display File | 88 | BIBASSRC/SCSRC | Two record formats: SCRN1 (HRD warning), SCRN2 (print prompt) |

**AS/400 Files Downloaded:** None (all source pre-staged in 01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\)

### 1.2 Scope

STC662 is a two-screen print-parameter module in the Teacher Payroll sub-system. Its
sole purpose is to collect and validate a Payment Year/Month and Adjustment Status, then
trigger background printing of the Approved Teacher Adjustments report (STC663). The
module enforces a secondary HRD-only access restriction in addition to standard school
user authority.

---

## 2. Program Overview

### 2.1 STC662CL.CLP -- Controller Program

| Attribute | Value |
|---|---|
| Program Name | STC662CL |
| Type | CL Program (Controller) |
| Library | BIBASSRC/SCSRC |
| Lines | 57 |
| Purpose | School user authority check, calls STC662 display program, retrieves job queue, submits STC663 batch print job, calls MSGJOBQ |
| Entry Parameters | None (called from menu) |
| Auth Check | SGM580 called with group 'SCH', minimum level 1; &CANCOD must equal 'OK' to proceed |
| Key Variables | &INNBR (user internal number), &KEY1 (command key return), &ADJYM (adjustment year/month), &STS (adjustment status), &JOBQ (job queue name) |

### 2.2 STC662.RPG -- Display Program

| Attribute | Value |
|---|---|
| Program Name | STC662 |
| Type | RPG/400 OPM fixed-format |
| Library | BIBASSRC/SCSRC |
| Lines | 191 |
| Purpose | HRD user access check, screen interaction (SCRN1/SCRN2), parameter validation, returns CMDKEY/PYYMM/ADJSTS to controller |
| Entry Parameters | INNUMB (5,0) -- user internal number; CMDKEY (2A) -- command key return; PYYMM (6,0) -- payment year/month; ADJSTS (1A) -- adjustment status |
| Subroutines | None (flat mainline with TAG/GOTO structure) |
| Files Accessed | STC662FM (WORKSTN), MENUCTL (IF), TBLFLD (IF keyed), HRDUSR (IF keyed), STCPRHL1 (IF keyed) |
| External Calls | DATE10, DAT507, TBLF03, TBLF04 |

### 2.3 STC662FM.DSPF -- Display File

| Attribute | Value |
|---|---|
| Member Name | STC662FM |
| Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 88 |
| Purpose | Defines two screen record formats: SCRN1 (HRD access warning) and SCRN2 (print parameter prompt) |
| Screen Size | 24x80 (*DS3) |
| Input Default | CS (Change input default) |
| Print | Enabled |

---

## 3. Functional Specification

### 3.1 Mainline -- Initialisation

| Attribute | Value |
|---|---|
| Function Name | Initialisation |
| Description | Receive entry parameters, open MENUCTL, read user internal number, get system date, convert date to YMD, set default PYYMM to current year/month, initialise ADJSTS to 'A' |
| Trigger | Program entry (*ENTRY PLIST) |
| Inputs | INNUMB (from CLP), CMDKEY, PYYMM, ADJSTS |
| Processing | 1. Receive INNUMB, CMDKEY, PYYMM, ADJSTS via *ENTRY PLIST. 2. MOVEL 'A' -> ADJSTS (default status). 3. OPEN MENUCTL. 4. CHAIN MENUCTL key=1 (read session control). 5. CLOSE MENUCTL. 6. CALL DATE10 to get SYSDAT (8-digit date with century). 7. CALL DAT507 to convert SYSDAT from DMY to YMD format -> OTDATE. 8. Z-ADD OTDATE -> CURDTE. 9. MOVEL CURDTE -> CURYM (extract YYYYMM). 10. Z-ADD CURYM -> PYYMM (default payment year/month). |
| Outputs | PYYMM set to current year/month, ADJSTS='A' |
| Files Used | MENUCTL |
| Programs Called | DATE10, DAT507 |
| Error Codes | None at this stage |

---

### 3.2 HRD User Check

| Attribute | Value |
|---|---|
| Function Name | HRD User Access Check |
| Description | Chain HRDUSR using INNUMB. If no record found (*IN99=ON), display SCRN1 (HRD warning loop) until user presses KA (F1). |
| Trigger | Immediately after initialisation |
| Inputs | INNUMB (from MENUCTL key=1 / entry parm) |
| Processing | 1. CHAIN HRDUSR key=INNUMB. 2. If *IN99=ON (not found): TAG TOP. 3. EXFMT SCRN1. 4. If KA: MOVEL 'KA' CMDKEY, GOTO END. 5. GOTO TOP (loop until KA). 6. If *IN99=OFF (found): fall through to SCRN2 processing. |
| Outputs | CMDKEY='KA' if user exits; otherwise continues |
| Files Used | HRDUSR |
| Programs Called | None |
| Error Codes | None -- SCRN1 is informational |

---

### 3.3 SCRN2 Processing -- Parameter Entry and Validation

| Attribute | Value |
|---|---|
| Function Name | Parameter Entry and Validation |
| Description | Display SCRN2 with default values, accept user input, validate Payment Year/Month and Adjustment Status, submit or loop on error |
| Trigger | HRDUSR chain found (HRD user confirmed) |
| Inputs | PYYMM (default=current YYYYMM), ADJSTS (default='A'), user keystrokes |
| Processing | 1. Look up ADJSTS in TBLFLD (STPSTS) to get initial description. 2. TAG START. 3. EXFMT SCRN2. 4. Clear indicators 21-26, clear ERROR. 5. If KA: MOVEL 'KA' CMDKEY, GOTO END. 6. If PYYMM=0: ERR,1, *IN21=ON, GOTO START. 7. If ADJSTS=blank: ERR,2, *IN22=ON, GOTO START. 8. CHAIN TBLFLD (STPSTS + ADJSTS): if found -> ADJDSC from TBLDSC; if not found: if ADJSTS='?': CALL TBLF03 (selection), then CALL TBLF04 (description); else ERR,3, *IN22=ON, GOTO START. 9. CHAIN STCPRHL1 key=PYYMM: if not found (*IN99=ON): ERR,5, *IN21=ON, GOTO START. 10. If KG not set: GOTO START (Cmd 07 not pressed). 11. MOVEL 'KG' CMDKEY. 12. GOTO END. |
| Outputs | CMDKEY ('KA' or 'KG'), PYYMM (validated), ADJSTS (validated) |
| Files Used | TBLFLD, STCPRHL1 |
| Programs Called | TBLF03, TBLF04 |
| Error Codes | ERR,1 ERR,2 ERR,3 ERR,5 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| CLP Controller (STC662CL) | Auth check, program invocation, job queue retrieval, SBMJOB, MSGJOBQ | None (called from menu) | Batch job STC663 submitted | SGM580, MENU16, MSGJOBQ, STC662 |
| Display Program (STC662) | HRD check, screen I/O, parameter validation | INNUMB, CMDKEY, PYYMM, ADJSTS | CMDKEY, PYYMM, ADJSTS (validated) | DATE10, DAT507, TBLF03, TBLF04, HRDUSR, TBLFLD, STCPRHL1 |
| Display File (STC662FM) | Screen layout: HRD warning (SCRN1), print prompt (SCRN2) | -- | -- | -- |
| Report Program (STC663) | Background print of approved adjustments | AYM (year/month), STS (status) | Printed report | Not staged |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects the module from the Music School Administration menu.
2. STC662CL executes: RTVUSRPRF to get &ASUSR.
3. STC662CL calls SGM580 with group='SCH', MINLVL=1, PRGNM='STC662'. If &CANCOD <> 'OK', GOTO END (silent exit).
4. STC662CL calls STC662 passing (&INNBR, &KEY1, &ADJYM, &STS).
5. STC662 opens MENUCTL, reads key=1 to get INNUMB, closes MENUCTL.
6. STC662 calls DATE10 to get current date; calls DAT507 to convert to YMD; sets PYYMM to current YYYYMM.
7. STC662 chains HRDUSR with INNUMB. If not found (*IN99): loops on SCRN1 until user presses KA (F1) -> returns CMDKEY='KA' to CLP -> CLP GOTO END.
8. If HRD user found: STC662 chains TBLFLD (STPSTS + ADJSTS='A') to get initial description.
9. STC662 displays SCRN2. User enters/confirms PYYMM and ADJSTS.
10. Validation: PYYMM not zero, ADJSTS not blank, ADJSTS valid in TBLFLD, STCPRHL1 has records for PYYMM.
11. Any validation failure: error message set, relevant field highlighted (*IN21 or *IN22), GOTO START (redisplay SCRN2).
12. If user presses KA (F1): CMDKEY='KA', GOTO END -> CLP GOTO END.
13. If user presses KG (F7, Cmd 07): CMDKEY='KG', GOTO END.
14. STC662 returns. CLP receives &KEY1='KG', &ADJYM=validated PYYMM, &STS=validated ADJSTS.
15. CLP calls MENU16 (&CTLQS=8228) to get job queue name -> &CTLQAL -> &JOBQ.
16. CLP converts &ADJYM to &AYM (char 6).
17. CLP executes SBMJOB CMD(CALL STC663 PARM(&AYM &STS)) JOB(STC663) JOBQ(&JOBQ).
18. CLP calls MSGJOBQ PARM('STC663') to display job queue message.
19. CLP ENDPGM (returns to menu).

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[User selects module from menu] --> B[STC662CL: RTVUSRPRF]
    B --> C[Call SGM580 auth check SCH lvl 1]
    C --> D{CANCOD = OK}
    D -->|No| Z[END: return to menu]
    D -->|Yes| E[Call STC662 display program]
    E --> F[Open MENUCTL key=1 get INNUMB]
    F --> G[Call DATE10 and DAT507 get current YYYYMM]
    G --> H[Chain HRDUSR with INNUMB]
    H --> I{HRD user found}
    I -->|No| J[Display SCRN1 HRD warning]
    J --> K{User presses KA F1}
    K -->|No F7| J
    K -->|Yes KA| Z
    I -->|Yes| L[Display SCRN2 print prompt]
    L --> M{User presses KA F1}
    M -->|Yes| Z
    M -->|No| N[Validate PYYMM not zero]
    N --> O{Valid}
    O -->|No ERR1| L
    O -->|Yes| P[Validate ADJSTS not blank and in TBLFLD]
    P --> Q{Valid}
    Q -->|No ERR2 ERR3| L
    Q -->|Yes| R[Chain STCPRHL1 for PYYMM]
    R --> S{Records found}
    S -->|No ERR5| L
    S -->|Yes| T{User presses KG F7}
    T -->|No| L
    T -->|Yes| U[Return CMDKEY=KG to CLP]
    U --> V[MENU16 key 8228 get job queue]
    V --> W[SBMJOB STC663 on job queue]
    W --> X[Call MSGJOBQ display submission msg]
    X --> Z
```

---

## 6. Decision Logic

### 6.1 SGM580 Authority Check

| Condition | Action |
|---|---|
| &CANCOD = 'OK' | Proceed to call STC662 |
| &CANCOD <> 'OK' | GOTO END (module exits) |

### 6.2 HRD User Check

| Condition | Action |
|---|---|
| HRDUSR CHAIN found (*IN99=OFF) | Proceed to SCRN2 |
| HRDUSR CHAIN not found (*IN99=ON) | Display SCRN1; loop until KA |

### 6.3 Command Key Processing

| Key | *IN | Action |
|---|---|---|
| CF01 (F1) | KA | MOVEL 'KA' CMDKEY; GOTO END |
| CF07 (F7) | KG | MOVEL 'KG' CMDKEY; GOTO END (after validation) |

### 6.4 Adjustment Status Validation

| Condition | Action |
|---|---|
| ADJSTS = *BLANK | ERR,2; *IN22=ON; GOTO START |
| ADJSTS found in TBLFLD | ADJDSC populated from TBLDSC; continue |
| ADJSTS = '?' | CALL TBLF03 (select); CALL TBLF04 (description); re-validate |
| ADJSTS not found, not '?' | ERR,3; *IN22=ON; GOTO START |

### 6.5 Payroll Year/Month Validation

| Condition | Action |
|---|---|
| PYYMM = 0 | ERR,1; *IN21=ON; GOTO START |
| CHAIN STCPRHL1 found (*IN99=OFF) | Proceed |
| CHAIN STCPRHL1 not found (*IN99=ON) | ERR,5; *IN21=ON; GOTO START |

---

## 7. State Transitions

| State | Value/Indicator | Trigger | Next State |
|---|---|---|---|
| Initialising | -- | Program entry | MENUCTL read, date set |
| HRD Check | *IN99 from HRDUSR CHAIN | After date init | HRD denied (SCRN1 loop) or HRD granted (SCRN2) |
| SCRN1 Loop | KA indicator | EXFMT SCRN1 | Exit (CMDKEY='KA') or loop |
| SCRN2 Active | -- | HRD granted | Awaiting user input |
| Validation Error | *IN21 or *IN22=ON | Failed validation | Redisplay SCRN2 |
| Accept | KG indicator + all validations pass | EXFMT SCRN2 | CMDKEY='KG'; return to CLP |
| Exit | CMDKEY='KA' or CLP END | KA pressed or auth fail | Program ends |
| Batch Submitted | -- | CLP SBMJOB | MSGJOBQ called; return to menu |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | School user authority at minimum level 1 is required (SGM580 group SCH) | STC662CL.CLP -- SGM580 CALL | 2006-04-21 |
| BR-002 | Current user must be in the HRD user register (HRDUSR); if not, SCRN1 is shown and no further action is possible | STC662.RPG -- CHAIN HRDUSR with INNUMB | 2006-04-21 |
| BR-003 | Payment Year/Month must not be zero | STC662.RPG -- PYYMM IFEQ 0 | 2006-04-21 |
| BR-004 | Adjustment Status must not be blank | STC662.RPG -- ADJSTS IFEQ *BLANK | 2006-04-21 |
| BR-005 | Adjustment Status must exist in TBLFLD table 'STPSTS'; '?' invokes guided lookup via TBLF03/TBLF04 | STC662.RPG -- CHAIN TBLFLD KEYFDS | 2006-04-21 |
| BR-006 | Payroll header records must exist in STCPRHL1 for the entered Payment Year/Month | STC662.RPG -- CHAIN STCPRHL1 PYYMM | 2006-04-21 |
| BR-007 | Batch print job STC663 submitted to job queue retrieved from MENU16 (key 8228); MSGJOBQ called after submission | STC662CL.CLP -- MENU16 CALL, SBMJOB, MSGJOBQ CALL | 2006-04-21 |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | SGM580 returns CANCOD='OK' | &CANCOD *NE 'OK' | GOTO END in CLP; module exits |
| V-002 | HRDUSR record found for INNUMB | *IN99=ON after CHAIN HRDUSR | SCRN1 displayed; user can only press KA to exit |
| V-003 | PYYMM not zero | PYYMM IFEQ 0 | ERR,1 set; *IN21=ON; EXFMT SCRN2 again |
| V-004 | ADJSTS not blank | ADJSTS IFEQ *BLANK | ERR,2 set; *IN22=ON; EXFMT SCRN2 again |
| V-005 | ADJSTS found in TBLFLD (STPSTS table) | CHAIN TBLFLD *IN99=ON AND ADJSTS <> '?' | ERR,3 set; *IN22=ON; EXFMT SCRN2 again |
| V-006 | STCPRHL1 has record for PYYMM | CHAIN STCPRHL1 *IN99=ON | ERR,5 set; *IN21=ON; EXFMT SCRN2 again |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Session User | The current workstation user, identified by internal number from MENUCTL | INNUMB (session user number) | MENUCTL, HRDUSR | Used for HRD check |
| HRD User | A user registered as HRD-authorised | INNUMB (key) | HRDUSR | Access gate for SCRN2 |
| Adjustment Status Code | Single-character code categorising the adjustment state; described in TBLFLD (STPSTS) | ADJSTS, ADJDSC | TBLFLD | Validated on SCRN2; passed to STC663 |
| Payroll Period | A year/month combination identifying a payroll run | PYYMM | STCPRHL1 | Validated against existing payroll header records |
| Print Job | The background STC663 batch job | AYM, STS, JOBQ | -- (SBMJOB) | Submitted after validation |

---

## 11. Database Analysis

### 11.1 MENUCTL -- Menu Control File

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed key; always read with key=1 |
| User Internal Number | (field accessed as INNUMB in RPG) | Numeric | -- | Provides current user number for HRDUSR lookup |
| Other fields | Unable to determine from source code | -- | -- | Not accessed in this module |

Access: IF (Input), opened and immediately closed. CHAIN key=1.

---

### 11.2 TBLFLD -- Table Field Reference

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Char(6) | PK | 'STPSTS' for adjustment status |
| Code Value | TBLVAL | Char(6) | PK | Entered adjustment status code |
| Code Description | TBLDSC | Char(35) | -- | Displayed on SCRN2 |

Access: IF keyed. CHAIN composite key (TBLNAM + TBLVAL). Read-only.

---

### 11.3 HRDUSR -- HRD User Register

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Internal Number | (key field) | Numeric(5) | PK | Matched to INNUMB from MENUCTL |
| Other fields | Unable to determine from source code | -- | -- | Not accessed in this module |

Access: IF keyed. CHAIN INNUMB. Read-only. Access gate.

---

### 11.4 STCPRHL1 -- Payroll Header Logical File

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payment Year/Month | PYYMM | Numeric(6) | PK | YYYYMM; keyed lookup |
| Other fields | Unable to determine from source code | -- | -- | Not accessed beyond key |

Access: IF keyed. CHAIN PYYMM. Read-only. Guard validation only.

---

### 11.x ERD Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        int UserInternalNumber PK
    }
    HRDUser_HRDUSR {
        int UserInternalNumber PK
    }
    TableField_TBLFLD {
        string TableName PK
        string CodeValue PK
        string CodeDescription
    }
    PayrollHeader_STCPRHL1 {
        int PaymentYearMonth PK
    }
    MenuControl_MENUCTL ||--o| HRDUser_HRDUSR : "user number checked against"
    TableField_TBLFLD ||--o{ PayrollHeader_STCPRHL1 : "status code validated via STPSTS"
```

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Auth Check | Current user profile | SGM580 validates school authority level 1 | CANCOD ('OK' or fail code) |
| Session Init | Key=1 from MENUCTL | Read session context; extract INNUMB | INNUMB |
| Date Init | System clock | DATE10 -> DAT507 | CURDTE (YYYYMMDD), CURYM (YYYYMM) -> PYYMM |
| HRD Gate | INNUMB | CHAIN HRDUSR | HRD access granted or SCRN1 shown |
| Status Default | ADJSTS='A' | CHAIN TBLFLD STPSTS+'A' | ADJDSC (initial description) |
| SCRN2 Input | PYYMM, ADJSTS (user entry) | Validate both fields; check STCPRHL1 | Validated PYYMM, ADJSTS, ADJDSC |
| Batch Submission | Validated PYYMM (as AYM char 6), ADJSTS (as STS) | MENU16 key 8228 -> JOBQ; SBMJOB STC663; MSGJOBQ | Print job queued; job queue message displayed |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- HRD Access Warning Screen

| Attribute | Value |
|---|---|
| Screen ID | STC662-1 |
| DDS Record Format | SCRN1 |
| Green-screen Title | Print Approved Teacher Adjustments |
| Screen Size | 24x80 |
| Mode | Access Warning / Read-only |

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | School name (CTLCTR) | Output | 40A, reverse image, white |
| 1 | 63 | 'Date.:' | Constant | White |
| 1 | 70 | SYSDAT | Output | 8Y date, underline, yellow, formatted DD/MM/YYYY |
| 2 | 2 | 'STC662-1' | Constant | White (screen ID) |
| 2 | 18 | 'Print Approved Teacher Adjustments' | Constant | Reverse image, white |
| 2 | 63 | 'Time.:' | Constant | White |
| 2 | 70 | TIME | Output | Underline, yellow |
| 6 | 11 | Border line (*) | Constant | Pink |
| 7 | 11 | '*' border | Constant | Pink |
| 7 | 16 | 'You must be a HRD user to access the program !' | Constant | Pink |
| 7 | 65 | '*' border | Constant | Pink |
| 8 | 11 | '*' border | Constant | Pink |
| 8 | 26 | 'Press <F1> to quit.' | Constant | Pink |
| 8 | 65 | '*' border | Constant | Pink |
| 9 | 11 | Border line (*) | Constant | Pink |
| 20 | 11 | ERROR | Output | 60A, high intensity, blink |
| 21 | 2 | CTLSCR | Output | 78A, white |
| 22 | 2 | 'Cmd 01 = Return' | Constant | White |

**Function Keys -- SCRN1:**

| Key | Indicator | Action |
|---|---|---|
| CF01 (F1) | KA | Return / Exit module |
| CF07 (F7) | KG | No action (loops back to SCRN1) |

---

### 13.2 SCRN2 -- Print Parameter Prompt Screen

| Attribute | Value |
|---|---|
| Screen ID | STC662-2 |
| DDS Record Format | SCRN2 |
| Green-screen Title | Print Approved Teacher Adjustments |
| Screen Size | 24x80 |
| Mode | Print Parameter Entry |

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR (school name) | Output | 40A, reverse image, white |
| 1 | 63 | 'Date.:' | Constant | White |
| 1 | 70 | SYSDAT | Output | Date, yellow, underline |
| 2 | 2 | 'STC662-2' | Constant | White |
| 2 | 18 | 'Print Approved Teacher Adjustments' | Constant | Reverse image, white |
| 2 | 63 | 'Time.:' | Constant | White |
| 2 | 70 | TIME | Output | Yellow, underline |
| 6 | 17 | 'Payment Yr/Mth.....:' | Constant | White |
| 6 | 37 | PYYMM | Input/Output | 6Y 0, edit code Z; *IN21 -> reverse image + position cursor |
| 8 | 17 | 'Adjustment Status.:' | Constant | White |
| 8 | 37 | ADJSTS | Output | 1A |
| 8 | 39 | '?' | Constant | Red (prompt indicator) |
| 8 | 41 | ADJDSC | Output | 35A, blue (status description) |
| 20 | 11 | ERROR | Output | 60A, high intensity, red |
| 21 | 2 | CTLSCR | Output | 78A, white |
| 22 | 2 | 'Cmd 01 = Return' | Constant | White |
| 22 | 59 | 'Cmd 07 = Accept Print' | Constant | Red |

**Function Keys -- SCRN2:**

| Key | Indicator | Action |
|---|---|---|
| CF01 (F1) | KA | Return / Exit module |
| CF07 (F7) | KG | Accept Print (triggers validation and batch submission) |

**Indicators -- SCRN2:**

| Indicator | Usage | Effect |
|---|---|---|
| *IN21 | Payment Year/Month error | Reverse image + position cursor on PYYMM field |
| *IN22 | Adjustment Status error | Reverse image + position cursor on ADJSTS field |

---

## 14. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Approved Teacher Adjustments | STC663 (batch) | SBMJOB from STC662CL after KG accepted | Batch print | Prints approved teacher payroll adjustments for the selected year/month and status. STC663 source not staged -- output format unable to determine from source code. |

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Parameters | Available |
|---|---|---|---|---|
| SGM580 | STC662CL | School user authority check | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | Available (MMSRC) |
| DATE10 | STC662 | Get current system date with century | SYSDAT (out) | Available (CTLSRC) |
| DAT507 | STC662 | Convert date DMY to YMD | INDATE, 'DMY', 'YMD', OTDATE | Available (CTLSRC) |
| TBLF03 | STC662 | Table field lookup selection (PLIST TBLF03) | TBLNAM(6), TBLVAL(6) | Available (MMSRC) |
| TBLF04 | STC662 | Get description for selected table field code (PLIST TBLF04) | TBLNAM, TBLVAL, TBLDSC(35), TBLYN(1) | Available (MMSRC) |
| MENU16 | STC662CL | Retrieve job queue name for key 8228 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Available (CTLSRC) |
| MSGJOBQ | STC662CL | Display job queue submission message | 'STC663' | Available (CTLSRC) |
| STC663 | STC662CL (SBMJOB) | Background report: Approved Teacher Adjustments | &AYM (char 6), &STS (char 1) | Not staged |

### 15.2 Display Files

| File | Used By | Purpose |
|---|---|---|
| STC662FM | STC662 | WORKSTN display file; SCRN1 and SCRN2 record formats |

### 15.3 Printer Files

None in STC662 or STC662CL. Printing is delegated to STC663 (batch job).

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Payment Yr/Mth must not be blank !" | PYYMM = 0 | ERROR field on SCRN2, row 20; *IN21 highlights PYYMM |
| ERR,2 | "Adjustment Status must not be blank !" | ADJSTS = *BLANK | ERROR field on SCRN2, row 20; *IN22 highlights ADJSTS |
| ERR,3 | "Adjustment Status not exist, please check !" | ADJSTS not found in TBLFLD STPSTS and ADJSTS <> '?' | ERROR field on SCRN2, row 20; *IN22 highlights ADJSTS |
| ERR,4 | "Adjustment not available for future month !" | Defined in source table but validation code path not found in RPG -- unable to determine from source code | -- |
| ERR,5 | "Payment Yr/Mth has no records, please check !" | CHAIN STCPRHL1 key=PYYMM not found | ERROR field on SCRN2, row 20; *IN21 highlights PYYMM |

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| School User Authority | SGM580 called by CLP with group='SCH', minimum level 1 | Standard school user auth; &CANCOD must equal 'OK' |
| HRD-Only Restriction | CHAIN HRDUSR with user internal number from MENUCTL | Secondary check in display program; non-HRD users cannot proceed past SCRN1 |
| Session User Identification | RTVUSRPRF in CLP; MENUCTL key=1 in RPG | Two methods of user identification used |
| No explicit password | No password prompt or override mechanism in this module | HRD access is data-driven via HRDUSR file |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu / Calling Program] --> STC662CL[STC662CL Controller CLP]
    STC662CL --> SGM580[SGM580 School Auth]
    STC662CL --> STC662[STC662 Display Program RPG]
    STC662 --> DATE10[DATE10 Get Date]
    STC662 --> DAT507[DAT507 Convert Date]
    STC662 --> TBLF03[TBLF03 Table Select]
    STC662 --> TBLF04[TBLF04 Table Desc]
    STC662CL --> MENU16[MENU16 Get Job Queue]
    STC662CL --> STC663[STC663 Batch Report SBMJOB]
    STC662CL --> MSGJOBQ[MSGJOBQ Job Queue Msg]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| Menu | STC662CL | Invoke module | Menu selection |
| STC662CL | SGM580 | School user authority check | Always at startup |
| STC662CL | STC662 | Display program invocation | After SGM580 OK |
| STC662CL | MENU16 | Retrieve job queue name (key 8228) | After STC662 returns KG |
| STC662CL | MSGJOBQ | Display submission message | After SBMJOB |
| STC662CL | STC663 (SBMJOB) | Background report print | After MENU16 returns job queue |
| STC662 | DATE10 | Get system date with century | Initialisation |
| STC662 | DAT507 | Date format conversion DMY->YMD | After DATE10 |
| STC662 | TBLF03 | Guided status code selection | ADJSTS='?' |
| STC662 | TBLF04 | Get status code description | After TBLF03 |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    STC662CL[STC662CL CLP Controller] --> SGM580[SGM580 Auth]
    STC662CL --> STC662[STC662 RPG Display]
    STC662CL --> MENU16[MENU16 Job Queue Ctrl]
    STC662CL --> MSGJOBQ[MSGJOBQ Msg Utility]
    STC662CL --> STC663[STC663 Batch Report]
    STC662 --> STC662FM[(STC662FM Display File)]
    STC662 --> MENUCTL[(MENUCTL Menu Control)]
    STC662 --> HRDUSR[(HRDUSR HRD Users)]
    STC662 --> TBLFLD[(TBLFLD Table Fields)]
    STC662 --> STCPRHL1[(STCPRHL1 Payroll Header)]
    STC662 --> DATE10[DATE10 Date Utility]
    STC662 --> DAT507[DAT507 Date Convert]
    STC662 --> TBLF03[TBLF03 Table Select]
    STC662 --> TBLF04[TBLF04 Table Desc]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC662CL | CLP Controller | Auth, job submission orchestration | Available (staged) |
| STC662 | RPG/400 Display | HRD check, screen I/O, parameter validation | Available (staged) |
| STC662FM | DDS Display File | SCRN1 and SCRN2 screen layouts | Available (staged) |
| SGM580 | RPG/400 | School user authority check | Available (MMSRC) |
| DATE10 | CL/RPG utility | System date retrieval with century | Available (CTLSRC) |
| DAT507 | CL/RPG utility | Date format conversion | Available (CTLSRC) |
| TBLF03 | RPG/400 | Table field lookup selection | Available (MMSRC) |
| TBLF04 | RPG/400 | Table field description retrieval | Available (MMSRC) |
| MENU16 | CL/RPG utility | Job queue control retrieval | Available (CTLSRC) |
| MSGJOBQ | CL/RPG utility | Job queue message display | Available (CTLSRC) |
| MENUCTL | Database file | Session/menu control | Not staged (source) |
| TBLFLD | Database file | General code reference | Not staged (source) |
| HRDUSR | Database file | HRD user register | Not staged (source) |
| STCPRHL1 | Logical file | Payroll header lookup | Not staged (source) |
| STC663 | RPG/400 Report | Background batch print | Not staged |

---

## 20. Logical Architecture

**Tier 1 -- CL Controller (STC662CL):**
Handles pre-call authority validation (SGM580), program invocation, post-call batch
orchestration (MENU16, SBMJOB, MSGJOBQ), and clean exit. The controller never interacts
with screens directly.

**Tier 2 -- RPG Display Program (STC662):**
Manages all screen interaction (SCRN1 HRD warning, SCRN2 parameter entry), performs
all field-level validations (PYYMM, ADJSTS), reads required reference data (MENUCTL,
HRDUSR, TBLFLD, STCPRHL1), and returns validated parameters plus a command key to the
controller.

**Supporting Programs:**
DATE10 and DAT507 handle date retrieval and formatting. TBLF03 and TBLF04 provide the
'?' guided lookup for Adjustment Status codes.

**Shared Utilities:**
SGM580 (school auth), MENU16 (job queue), MSGJOBQ (submission message) are shared
infrastructure utilities called from the controller.

---

## 21. Diagram Index

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full execution flow from menu to batch job submission |
| Figure 2 | ERD | 11.x | Database entity relationships (MENUCTL, HRDUSR, TBLFLD, STCPRHL1) |
| Figure 3 | Call Hierarchy | 18 | CLP -> RPG -> utility/batch call tree |
| Figure 4 | Component Dependency | 19 | All components, files, and utilities |

---

## 22. Technical Observations

### 22.1 Code Complexity Metrics

| Metric | Value |
|---|---|
| Total source lines | ~336 (all 3 members) |
| RPG mainline complexity | Low -- flat TAG/GOTO structure, no subroutines (BEGSR/ENDSR) |
| CLP complexity | Low -- linear: auth -> call -> SBMJOB -> MSGJOBQ |
| Number of decision points (RPG) | 7 |
| Number of external program calls | 9 total (across CLP + RPG) |
| Number of database files | 4 (MENUCTL, TBLFLD, HRDUSR, STCPRHL1) |
| Screen record formats | 2 (SCRN1, SCRN2) |

### 22.2 Notable Patterns

| Pattern | Notes |
|---|---|
| Two-stage access control | SGM580 (school level) + HRDUSR (HRD data register) -- unusual double gate |
| TAG/GOTO control flow | No BEGSR/ENDSR subroutines; uses TAG START / TAG TOP / TAG END with GOTO -- legacy flat RPG style |
| Default ADJSTS='A' | Program initialises Adjustment Status to 'A' (likely 'Approved') before SCRN2 is shown |
| Error message 04 unused | "Adjustment not available for future month!" is in the message table but no corresponding validation logic was found in the C-specs |
| MENUCTL opened and closed immediately | MENUCTL is used only to get a session-level user number; it is not held open during screen interaction |
| Job queue key 8228 hard-coded | The MENU16 control key for the print job queue is a hard-coded numeric constant in the CLP |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| STC663 report program | Not staged; output format and selection logic unknown |
| HRDUSR physical file DDL | Not staged; full field list unavailable |
| STCPRHL1 base physical file | Only the logical file name is known from F-specs |
| Error message 04 trigger | "Adjustment not available for future month!" -- validation code not found in staged RPG |
| MENUCTL full field list | Only key=1 access observed; other fields unknown |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used By | Access | Available |
|---|---|---|---|---|
| MENUCTL | Physical file (DISK) | STC662 | Input (key=1) | Not staged (source) |
| TBLFLD | Physical file (DISK) | STC662 | Input keyed | Not staged (source) |
| HRDUSR | Physical file (DISK) | STC662 | Input keyed | Not staged (source) |
| STCPRHL1 | Logical file (DISK) | STC662 | Input keyed | Not staged (source) |

### A.2 Programs

| Program | Type | Called By | Purpose | Available |
|---|---|---|---|---|
| SGM580 | RPG/400 | STC662CL | School user auth | Available (MMSRC) |
| DATE10 | Utility | STC662 | Get date with century | Available (CTLSRC) |
| DAT507 | Utility | STC662 | Date format DMY->YMD | Available (CTLSRC) |
| TBLF03 | RPG/400 | STC662 | Table field select | Available (MMSRC) |
| TBLF04 | RPG/400 | STC662 | Table field description | Available (MMSRC) |
| MENU16 | Utility | STC662CL | Job queue retrieval | Available (CTLSRC) |
| MSGJOBQ | Utility | STC662CL | Job queue message | Available (CTLSRC) |
| STC663 | RPG/400 | STC662CL (SBMJOB) | Batch print report | Not staged |

### A.3 Display Files

| File | Type | Used By | Available |
|---|---|---|---|
| STC662FM | DDS Display File (WORKSTN) | STC662 | Available (staged) |

### A.4 Printer Files

None in this module. Printing is performed by STC663.

### A.5 Copybooks/Members

None identified in staged source.

### A.6 Summary

| Category | Total | Available | Not Staged |
|---|---|---|---|
| Database files | 4 | 0 | 4 |
| Programs | 8 | 7 | 1 |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |
| Copybooks | 0 | 0 | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC662.RPG | RPG/400 OPM fixed-format | 191 |
| STC662CL.CLP | CL Program | 57 |
| STC662FM.DSPF | DDS Display File | 88 |

Full source listings are not embedded in this document. The staged source files in
`01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\` are the authoritative source.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in STC662_Print_Approved_Teacher_Adjustments\ |

---

## Appendix D: Program Call Matrix

### D.1 STC662CL (Calls)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL | School user authority |
| 2 | STC662 | &INNBR, &KEY1, &ADJYM, &STS | Display program |
| 3 | MENU16 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue lookup |
| 4 | MSGJOBQ | 'STC663' | Job queue message |
| 5 (SBMJOB) | STC663 | &AYM, &STS | Batch report print |

### D.2 STC662 (Calls)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DATE10 | SYSDAT | Get current date |
| 2 | DAT507 | INDATE, 'DMY', 'YMD', OTDATE | Convert date format |
| 3 | TBLF03 | TBLNAM(6), TBLVAL(6) | Guided status code select |
| 4 | TBLF04 | TBLNAM, TBLVAL, TBLDSC(35), TBLYN(1) | Get status description |

### D.3 Summary Statistics

| Caller | Called Program Count |
|---|---|
| STC662CL | 5 (including 1 SBMJOB) |
| STC662 | 4 |
| **Total** | **9** |

### D.4 Unique Called Programs

SGM580, STC662, DATE10, DAT507, TBLF03, TBLF04, MENU16, MSGJOBQ, STC663

---

## Appendix E: User Stories and Business Rules

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Verify School User Authority | School admin user | P0 | High | Confirmed from source code |
| US-002 | HRD-Only Access Warning | Non-HRD school user | P0 | High | Confirmed from source code |
| US-003 | Enter and Validate Print Parameters | HRD user | P0 | High | Confirmed from source code |
| US-004 | Submit Approved Adjustments Print Job | HRD user | P0 | High | Confirmed from source code (STC663 not staged) |

### E.2 User Stories Detail

**US-001 -- Verify School User Authority**
As a school administration system user,
I want to be authenticated as an authorised school user before the module loads,
so that only staff with a valid school user profile can attempt to access this function.
Acceptance Criteria: SGM580 called; &CANCOD must be 'OK'; otherwise module exits.
Business Rules Covered: BR-001. Priority: P0. Confidence: High.

**US-002 -- HRD-Only Access Warning**
As a school administration user who is NOT registered as an HRD user,
I want to see a clear warning message when I attempt to access this HRD-only module,
so that I understand why access is denied and can exit cleanly.
Acceptance Criteria: SCRN1 displayed if HRDUSR chain fails; only F1 available.
Business Rules Covered: BR-002. Priority: P0. Confidence: High.

**US-003 -- Enter and Validate Print Parameters**
As an HRD user,
I want to enter a Payment Year/Month and Adjustment Status before submitting the print job,
so that only the correct and validated set of approved adjustments is included.
Acceptance Criteria: PYYMM not zero; ADJSTS not blank; ADJSTS valid in TBLFLD; STCPRHL1 has records.
Business Rules Covered: BR-003, BR-004, BR-005, BR-006. Priority: P0. Confidence: High.

**US-004 -- Submit Approved Adjustments Print Job**
As an HRD user,
I want to submit the report as a background print job,
so that the report generates without occupying my workstation.
Acceptance Criteria: MENU16 key 8228 -> job queue; SBMJOB STC663; MSGJOBQ called.
Business Rules Covered: BR-007. Priority: P0. Confidence: High.

### E.3 Business Rules Catalog

| ID | Rule (Business Language) | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | School user minimum level 1 required (SGM580 group SCH) | Security | P0 | Yes |
| BR-002 | Current user must be in HRD user register (HRDUSR); if not, warning screen shown | Access Control | P0 | Yes |
| BR-003 | Payment Year/Month must not be zero | Mandatory Field | P0 | Yes |
| BR-004 | Adjustment Status must not be blank | Mandatory Field | P0 | Yes |
| BR-005 | Adjustment Status must exist in TBLFLD STPSTS table; '?' invokes guided lookup | Reference Validation | P0 | Yes |
| BR-006 | Payroll header records must exist in STCPRHL1 for the entered year/month | Data Guard | P0 | Yes |
| BR-007 | Batch job submitted via SBMJOB to job queue from MENU16 key 8228; MSGJOBQ displays confirmation | Batch Processing | P0 | Yes |

Full business-view documents: STC662-Business-Rules-Wiki.md and STC662-User-Stories.md in the same folder.

---

*End of STC662 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\*
