# STC812 -- Class Relief Special Approval
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Class Relief Special Approval
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from startup to approval and reload |
| Figure 2 | ERD | 11.x | Entity relationships for all 9 database files |
| Figure 3 | Call Hierarchy | 18 | RPG direct call -> called programs |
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
| STC812.RPG | RPG/400 OPM fixed-format | 443 | BIBASSRC/SCSRC | Subfile display program: load eligible relief records, school filter, detail view, approval stamping |
| STC812FM.DSPF | DDS Display File | 105 | BIBASSRC/SCSRC | SCRN2 (subfile), SCRN1 (subfile control), SCRN3 (footer) |

**AS/400 Files Downloaded:** None (all source pre-staged in 01_SOURCE_FILE\STC812_Class_Relief_Special_Approval\)

### 1.2 Scope

STC812 is a subfile-based approval module. It presents a filtered list of class relief
records where the relief teacher's rate exceeds the teacher on leave's approved rate, or
where a fixed-pay teacher on leave scenario triggers mandatory approval (HRD + EDU, from
June 2017). Administrators select records with 'X' and press Cmd 07 to stamp the approval.
The module calculates an eligibility date window using OPTION 8310 and the current date.

There is no CL controller. The module has no programmatic authentication call.

---

## 2. Program Overview

### 2.1 STC812.RPG -- Display Program (no CL controller)

| Attribute | Value |
|---|---|
| Program Name | STC812 |
| Type | RPG/400 OPM fixed-format |
| Library | BIBASSRC/SCSRC |
| Lines | 443 |
| Purpose | Subfile: load eligible class relief approval records; filter by school; detail view (STC732); approve (STCREX update) |
| Entry Parameters | None (called directly from menu) |
| Subroutines | NEWOPT (clear subfile, reset, call LDSFLE), LDSFLE (load subfile from STCRELL4), CHKTCT (check relief teacher contract type), CHKMTC (check on-leave teacher contract type) |
| Files Accessed | STC812FM (WORKSTN), OPTIONS (IF K), MENUCTL (IF), MENUPRF (IF K), SGMTRD (IF K), STCRELL4 (IF K), STCMST (IF K), STCAPL (IF K), STCCNT (IF K), STCREX (UF K) |
| External Calls | GETDAT, DATE05, DAT505, DAT507, DATE10, SGM527, TBL009, SST508, STC732 |
| Auth Check | None (no SGM580 or equivalent) |

### 2.2 STC812FM.DSPF -- Display File

| Attribute | Value |
|---|---|
| Member Name | STC812FM |
| Type | DDS Display File |
| Library | BIBASSRC/SCSRC |
| Lines | 105 |
| Record Formats | SCRN2 (SFL -- subfile rows), SCRN1 (SFLCTL -- subfile control), SCRN3 (footer) |
| Screen Size | 24x80 (*DS3) |
| Subfile Size | 13 records (page size 12) |
| Screen Title | 'Class Relief Special Approval' |

---

## 3. Functional Specification

### 3.1 Mainline -- Initialisation

| Attribute | Value |
|---|---|
| Function Name | Initialisation |
| Trigger | Program start (no *ENTRY PLIST -- called from menu, no parameters) |
| Processing | 1. OPEN MENUCTL; CHAIN key=1; CLOSE MENUCTL (school name). 2. CHAIN MENUPRF with QUSER (from SDS) -> INUSR#. 3. OPEN OPTIONS; CHAIN key=8310 -> WBDAY (days backward); if not found (*IN99=ON): GOTO END. CLOSE OPTIONS. 4. CALL GETDAT -> SYSDT6 (current date, no century). 5. CALL DATE05 (SYSDT6, WBDAY, 'DMY') -> BCKDT6 (date WBDAY days ago, DMY). 6. CALL DAT505 (BCKDT6) -> BCKDMY (8-digit DMY with century). 7. CALL DAT507 (BCKDMY, DMY->YMD) -> WBYMD8 (earliest eligible date, YMD). 8. CALL DATE10 -> SCDATE (current date with century). 9. CALL DAT507 (SCDATE, DMY->YMD) -> CURDTE (current date YMD 8-digit). 10. CURDTE DIV 100 -> CURYM. 11. CHAIN SGMTRD key=CURYM: if found -> WLYMD8 = CURYM*100 + SGMPRD; else WLYMD8 = CURYM*100 + 31. 12. WLYMD8 IFLT CURDTE: WLYMD8 = CURYM*100 + 31. |
| Outputs | INUSR#, WBDAY, WBYMD8 (earliest date), CURDTE, CURYM, WLYMD8 (period end) |
| Files Used | MENUCTL, MENUPRF, OPTIONS, SGMTRD |
| Programs Called | GETDAT, DATE05, DAT505, DAT507, DATE10 |

---

### 3.2 NEWOPT Subroutine -- Clear and Reload Subfile

| Attribute | Value |
|---|---|
| Function Name | NEWOPT |
| Description | Sets status filter to 'C', clears subfile, resets RRN and SAVRRN, calls LDSFLE |
| Processing | MOVEL 'C' RELSTS. SETLL STCRELL4 by RELSTS. Z-ADD 0 RRN. Z-ADD 0 SAVRRN. SETON *IN50 (SFLCLR). WRITE SCRN1 (clears subfile). SETOF *IN50/51/55. EXSR LDSFLE. |
| Called By | Mainline at RESTR; mainline when school search result (*IN02=ON) |

---

### 3.3 LDSFLE Subroutine -- Load Subfile Records

| Attribute | Value |
|---|---|
| Function Name | LDSFLE (Load Subfile) |
| Description | Reads STCRELL4 (status 'C') and applies all filters; for eligible records, retrieves teacher names, approval type, contract status, prior approval data, rate comparison; writes to SCRN2 subfile |
| Filters | 1. SCRSTS must = 'C'. 2. SCLADT >= WBYMD8 (not too old). 3. SCRDTE <= WLYMD8 (within payroll period). 4. SCRPAY <> 'N'. 5. WTRNUM = 0 or WTRNUM = SCCSTR (school filter). 6. SGM527 returns OUTCD1 = 'Y' (user authorised for school). 7. *IN14 = ON (special approval criteria met). |
| Special Approval Criteria (*IN14) | Set ON if: (a) SCRRER > SXRRER (relief rate > approved rate); OR (b) on-leave teacher is fixed-pay AND relief teacher is not fixed-pay (from June 2017); THEN cleared if approval already stamped (SXPADT > SCPUDT, or same day and SXPATI > SCPUTI). |
| Sub-subroutines | CHKTCT (check relief teacher SCRTC# contract on SCRDTE); CHKMTC (check on-leave teacher SCMTC# contract on SCLADT) |
| Output | WRITE SCRN2 for each eligible record; sets *IN51 (SFLDSP) when first record written |

---

### 3.4 CHKTCT Subroutine -- Check Relief Teacher Contract Type

| Attribute | Value |
|---|---|
| Function Name | CHKTCT |
| Description | SETLL+READE STCCNT by SCRTC#. For each contract: skip if STNSDT = STNEDT (zero-length). Treat STNEDT=0 as open-ended (set to 99999999). If SCRDTE >= STNSDT AND <= STNEDT: set WRTCTF='Y' (is fixed-pay), LEAVE. |
| Output | WRTCTF (1A): 'Y' if relief teacher is on a fixed-pay contract on the relief date |

---

### 3.5 CHKMTC Subroutine -- Check On-Leave Teacher Contract Type

| Attribute | Value |
|---|---|
| Function Name | CHKMTC |
| Description | Identical to CHKTCT but uses SCMTC# and SCLADT (leave application date). |
| Output | WMTCTF (1A): 'Y' if on-leave teacher is on a fixed-pay contract on the leave date |

---

### 3.6 Main Loop -- Screen Display and Approval Processing

| Attribute | Value |
|---|---|
| Function Name | Main Screen Loop |
| Trigger | After NEWOPT; loops on TAG START |
| Processing | 1. TAG RESTR: EXSR NEWOPT; Z-ADD 1 SFSTRT. 2. TAG START: WRITE SCRN3; EXFMT SCRN1. 3. KA -> GOTO END. 4. KB (Cmd 02): CALL TBL009 to select school -> WTRNUM; if changed, SETON *IN02; re-run NEWOPT. 5. *IN02 -> EXSR NEWOPT. 6. N51 -> GOTO START (no subfile records). 7. Scan subfile rows 1..SAVRRN: for SEL=' ': SETOF *IN21; UPDATE SCRN2. For SEL='I': CALL STC732(INNUMB, YCAPP#, YCASQ#). For SEL='X': SETON *IN18. For SEL <> blank/'X': clear SEL, UPDATE SCRN2. 8. NKG -> GOTO START (Cmd 07 not pressed). 9. If *IN18=OFF: ERR,3 (no X selected). 10. Scan subfile rows 1..SAVRRN: for SEL='X': CHAIN STCREX (KREX=YCAPP#+YCASQ#); if N92 (found, not approved): Z-ADD CURDTE SXPADT; Z-ADD STIME SXPATI; Z-ADD INUSR# SXPAID; UPDATE RSTCREX. 11. GOTO RESTR. |
| Files Used | STCREX (chain + update) |
| Programs Called | TBL009, STC732 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Initialisation | Option lookup, date calc, payroll period end | None | WBDAY, WBYMD8, WLYMD8, INUSR# | OPTIONS, MENUPRF, SGMTRD, date utilities |
| NEWOPT | Clear and reload subfile | WTRNUM (school filter) | Subfile loaded | LDSFLE |
| LDSFLE | Filter and load eligible records | STCRELL4, WBYMD8, WLYMD8 | SCRN2 rows written | STCMST, STCAPL, STCCNT, STCREX, SGM527, SST508, DAT507 |
| CHKTCT/CHKMTC | Fixed-pay contract check | SCRTC#/SCMTC#, SCRDTE/SCLADT | WRTCTF/WMTCTF | STCCNT |
| Main Loop | Screen display, school search, detail view, approval | User input | STCREX updated | TBL009, STC732, STCREX |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC812 starts (no CL controller). MENUCTL opened/read/closed. MENUPRF read for INUSR#.
2. OPTIONS key 8310 read. If not found: GOTO END.
3. Date utilities called: GETDAT, DATE05, DAT505, DAT507 -> WBYMD8 (earliest eligible date, YMD). DATE10, DAT507 -> CURDTE (today, YMD). CURYM derived.
4. SGMTRD read for CURYM -> WLYMD8 (payroll period end). Fallback to CURYM*100+31 if SGMTRD missing or period already passed.
5. TAG RESTR: EXSR NEWOPT (clears subfile, calls LDSFLE).
6. LDSFLE: SETLL/READE STCRELL4 by status 'C'. For each record: apply filters 1-6. If passes all: call CHKTCT (relief teacher fixed-pay flag), CHKMTC (on-leave teacher fixed-pay flag). Check rate comparison and fixed-pay rules -> *IN14. If STCREX already has a later or same-time approval: SETOF *IN14. If *IN14=ON: WRITE SCRN2.
7. TAG START: WRITE SCRN3; EXFMT SCRN1 (displays subfile).
8. KA -> END. KB -> TBL009 school search -> reload. No records -> GOTO START.
9. Scan subfile: 'I' -> CALL STC732. 'X' -> set *IN18. Other -> clear.
10. NKG -> GOTO START (Cmd 07 not pressed).
11. If *IN18=OFF: ERR,3 shown; GOTO START.
12. Scan subfile: 'X' -> CHAIN STCREX; if found and not yet approved: UPDATE with CURDTE/STIME/INUSR#.
13. GOTO RESTR (reload subfile to reflect approvals).
14. TAG END: SETON LR. RETRN.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[STC812 starts no CL] --> B[MENUCTL MENUPRF OPTIONS]
    B --> C{OPTIONS 8310 found}
    C -->|No| Z[END]
    C -->|Yes| D[Date calc: WBYMD8 earliest date WLYMD8 period end]
    D --> E[TAG RESTR: EXSR NEWOPT clear and load subfile]
    E --> F[TAG START: WRITE SCRN3 EXFMT SCRN1]
    F --> G{KA F1}
    G -->|Yes| Z
    G -->|No| H{KB Cmd02 school search}
    H -->|Yes| I[TBL009 school select reload subfile]
    I --> E
    H -->|No| J{Subfile has records}
    J -->|No| F
    J -->|Yes| K[Scan subfile rows]
    K --> L{SEL = I}
    L -->|Yes| M[CALL STC732 view detail]
    M --> F
    L -->|No| N{KG Cmd07 pressed}
    N -->|No| F
    N -->|Yes| O{Any X selected}
    O -->|No ERR3| F
    O -->|Yes| P[Scan X rows: CHAIN STCREX UPDATE approval]
    P --> E
```

---

## 6. Decision Logic

### 6.1 OPTIONS 8310 Check

| Condition | Action |
|---|---|
| OPTIONS key 8310 found | WBDAY = CTLQNV; continue |
| Not found | GOTO END |

### 6.2 LDSFLE Filter Logic

| Condition | Action |
|---|---|
| SCRSTS <> 'C' | GOTO READER (skip) |
| SCLADT < WBYMD8 | GOTO READER (too old) |
| SCRDTE > WLYMD8 | GOTO READER (future period) |
| SCRPAY = 'N' | GOTO READER (not payable) |
| WTRNUM <> 0 AND WTRNUM <> SCCSTR | GOTO READER (school filter) |
| SGM527 returns OUTCD1 <> 'Y' | GOTO READER (not authorised) |
| *IN14 = OFF after rate/contract checks | GOTO READER (approval not required) |

### 6.3 Special Approval Trigger (*IN14)

| Condition | *IN14 | Notes |
|---|---|---|
| SCRRER > SXRRER (relief rate > approved rate) | ON | Core rate comparison |
| WMTCTF='Y' AND WRTCTF<>'Y' (MC=fixed pay, relief=not) | ON | Added June 2017 |
| SXPADT > SCPUDT (already approved after publish date) | OFF | Reset -- already approved |
| SXPADT = SCPUDT AND SXPATI > SCPUTI | OFF | Reset -- same-day later approval |

### 6.4 Approval Processing

| Condition | Action |
|---|---|
| *IN18=OFF after scan (no X selected) | ERR,3 shown |
| CHAIN STCREX found, not approved (N92) | Z-ADD CURDTE SXPADT; UPDATE RSTCREX |

---

## 7. State Transitions

| State | Indicator/Value | Trigger | Next State |
|---|---|---|---|
| Starting | -- | Program entry | Init: load MENUCTL, MENUPRF, OPTIONS, dates |
| Init Failed | *IN99=ON | OPTIONS 8310 not found | END |
| Subfile Loading | *IN50=ON | NEWOPT called | LDSFLE reading STCRELL4 |
| Subfile Empty | *IN51=OFF | LDSFLE found no eligible records | SCRN1 displayed, no rows |
| Subfile Active | *IN51=ON | LDSFLE found records | SCRN1/SCRN2 displayed |
| School Filter | KB | Cmd 02 pressed | TBL009 -> reload |
| Detail View | SEL='I' | 'I' entered | CALL STC732 -> return |
| Approving | KG + *IN18=ON | Cmd 07 + 'X' records found | STCREX updated -> reload |
| Error | ERR,3 | No X selection | Redisplay SCRN1 |
| Exit | KA | F1 pressed | SETON LR |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | OPTIONS key 8310 must exist | STC812.RPG -- CHAIN OPTIONS 8310 | 2016-11-09 |
| BR-002 | Leave application date >= earliest eligible date (WBYMD8) | STC812.RPG -- LDSFLE: SCLADT IFLT WBYMD8 | 2016-11-09 |
| BR-003 | Relief date <= payroll period end date (WLYMD8) | STC812.RPG -- LDSFLE: SCRDTE IFGT WLYMD8 | 2016-11-09 |
| BR-004 | Relief must be payable (SCRPAY <> 'N') | STC812.RPG -- LDSFLE: SCRPAY IFEQ 'N' | 2016-11-09 |
| BR-005 | User must be authorised for the school (SGM527 OUTCD1='Y') | STC812.RPG -- LDSFLE: CALL SGM527 | 2016-11-09 |
| BR-006 | Special approval required when relief rate > approved rate | STC812.RPG -- LDSFLE: SCRRER IFGT SXRRER | 2016-11-09 |
| BR-007 | Special approval (HRD+EDU) required when MC teacher=fixed pay, relief=not fixed pay | STC812.RPG -- LDSFLE: WMTCTF IFEQ 'Y' ANDNE WRTCTF -> SETON 14 | 2017-06-21 |
| BR-008 | Approval stamped with date, time, user; only records not already approved are updated | STC812.RPG -- main loop: CHAIN STCREX; Z-ADD CURDTE/STIME/INUSR#; UPDATE RSTCREX | 2016-11-09 |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | OPTIONS 8310 exists | *IN99=ON after CHAIN | GOTO END immediately |
| V-002 | SCLADT >= WBYMD8 | SCLADT < WBYMD8 | Record excluded from subfile |
| V-003 | SCRDTE <= WLYMD8 | SCRDTE > WLYMD8 | Record excluded |
| V-004 | SCRPAY <> 'N' | SCRPAY = 'N' | Record excluded |
| V-005 | SGM527 returns OUTCD1='Y' | OUTCD1 <> 'Y' | Record excluded |
| V-006 | Special approval criteria met (*IN14=ON) | *IN14=OFF | Record excluded |
| V-007 | At least one 'X' selection before Cmd 07 | *IN18=OFF | ERR,3 shown; redisplay |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Session User | Current user (by OS profile + internal number) | QUSER, INUSR# | MENUPRF | Authority checks, approval stamping |
| Eligibility Window | Date range (earliest date to payroll end) | WBYMD8, WLYMD8 | OPTIONS, SGMTRD | Record filtering |
| Class Relief Record | A relief episode requiring potential approval | SCAPP#, SCASEQ, SCCSTR, SCCCS#, SCRSTE, SCLADT, SCRDTE, SCRRER | STCRELL4 | Subfile population |
| Teacher on Leave | The absent teacher | SCMTC#, MTCHNM, WMTCTF | STCMST, STCCNT | Fixed-pay check and name display |
| Relief Teacher | The covering teacher | SCRTC#, RTCHNM, WRTCTF, SCRRER | STCMST, STCCNT | Fixed-pay check, rate comparison, name display |
| Approval Record | The approval stamp for a relief record | YCAPP#, YCASQ#, SXPADT, SXPATI, SXPAID, SXRRER | STCREX | Read for prior approval and rate; updated at approval |

---

## 11. Database Analysis

### 11.1 OPTIONS

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Key | Key=8310 | Numeric | PK | Fixed |
| Days Backward | CTLQNV | Numeric(10,3) | -- | Eligibility window |

Access: IF keyed. CHAIN 8310. Read-only.

### 11.2 MENUCTL

Access: IF (non-keyed). OPEN/CHAIN key=1/CLOSE. Read-only.

### 11.3 MENUPRF

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| OS User Profile | QUSER | Character(10) | PK | From SDS |
| Internal User Number | MENUSR | Numeric(5) | -- | Stored as INUSR# |

Access: IF keyed. CHAIN QUSER. Read-only.

### 11.4 SGMTRD

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | CURYM | Numeric(6) | PK | YYYYMM |
| Processing Day | SGMPRD | Numeric(2) | -- | Period end calculation |

Access: IF keyed. CHAIN CURYM. Read-only.

### 11.5 STCRELL4 -- Class Relief (Logical)

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Record Status | SCRSTS | Character(1) | PK (lead key = RELSTS='C') | Only 'C' records read |
| Application Number | SCAPP# | Numeric(8) | -- | Composite key to STCAPL, STCREX |
| Sequence Number | SCASEQ | Numeric(3) | -- | |
| School Number | SCCSTR | Numeric(3) | -- | School filter |
| Course Unit | SCCCS# | Numeric(6) | -- | Displayed |
| Absence Type | SCRSC | Character(8) | -- | Displayed |
| Leave Application Date | SCLADT | Numeric(8) | -- | YMD; eligibility filter |
| Relief Date | SCRDTE | Numeric(8) | -- | YMD; period filter |
| Relief Pay Flag | SCRPAY | Character(1) | -- | 'N' = excluded |
| On-Leave Teacher | SCMTC# | Numeric(5) | -- | FK to STCMST |
| Relief Teacher | SCRTC# | Numeric(5) | -- | FK to STCMST, STCCNT |
| Relief Teacher Rate | SCRRER | Decimal(2,0) | -- | Compared to SXRRER |
| Relief Day | SCRDAY | Character(1) | -- | Displayed |
| Publish Date/Time | SCPUDT/SCPUTI | Numeric(8/6) | -- | Used to check if already approved after publish |

Access: IF keyed. SETLL/READE by RELSTS='C'. Read-only.

### 11.6 STCMST -- Teacher Master

Access: IF keyed. CHAIN SCMTC# and SCRTC#. Read-only. (Two separate lookups per subfile row.)

### 11.7 STCAPL -- Leave Application

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SCAPP# | Numeric(8) | PK | |
| Approval Level Type | SAPLVT | Character(2) | -- | Displayed in YAPLVT column |

Access: IF keyed. CHAIN SCAPP#. Read-only.

### 11.8 STCCNT -- Teacher Contract

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SCRTC# / SCMTC# | Numeric(5) | PK | Scanned twice per row |
| Contract Start Date | STNSDT | Numeric(8) | -- | YMD |
| Contract End Date | STNEDT | Numeric(8) | -- | YMD; 0 = open-ended (99999999) |

Access: IF keyed. SETLL+READE by teacher number. Read-only.

### 11.9 STCREX -- Class Relief Approval

| Business Field | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | YCAPP# | Numeric(8) | PK | Composite key (KREX) |
| Sequence Number | YCASQ# | Numeric(3) | PK | |
| Approved Rate | SXRRER | Decimal(2,0) | -- | Read for rate comparison |
| Approval Date | SXPADT | Numeric(8) | -- | Stamped at approval |
| Approval Time | SXPATI | Numeric(6) | -- | Stamped at approval |
| Approver User Number | SXPAID | Numeric(5) | -- | Stamped at approval |

Access: UF keyed. CHAIN (KREX = YCAPP#+YCASQ#); UPDATE RSTCREX. Read and update.

### 11.x ERD Diagram

```mermaid
erDiagram
    ClassReliefRecord_STCRELL4 {
        int ApplicationNumber PK
        int SequenceNumber PK
        int SchoolNumber
        int OnLeaveTeacherNumber FK
        int ReliefTeacherNumber FK
        decimal ReliefTeacherRate
        int LeaveApplicationDate
        int ReliefDate
    }
    TeacherMaster_STCMST {
        int TeacherNumber PK
        string FirstName
        string LastName
    }
    TeacherContract_STCCNT {
        int TeacherNumber PK
        int ContractStart PK
        int ContractEnd
    }
    LeaveApplication_STCAPL {
        int ApplicationNumber PK
        string ApprovalLevelType
    }
    ClassReliefApproval_STCREX {
        int ApplicationNumber PK
        int SequenceNumber PK
        decimal ApprovedRate
        int ApprovalDate
        int ApproverUser
    }
    ClassReliefRecord_STCRELL4 ||--o| ClassReliefApproval_STCREX : "approval stamped on"
    ClassReliefRecord_STCRELL4 }|--|| TeacherMaster_STCMST : "on-leave teacher"
    ClassReliefRecord_STCRELL4 }|--|| TeacherMaster_STCMST : "relief teacher"
    ClassReliefRecord_STCRELL4 ||--o| LeaveApplication_STCAPL : "leave application type"
    TeacherMaster_STCMST ||--o{ TeacherContract_STCCNT : "teacher has contracts"
```

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | QUSER, OPTIONS 8310, SGMTRD | MENUPRF lookup; date utilities; period calc | INUSR#, WBYMD8, WLYMD8, WBDAY |
| LDSFLE | STCRELL4 records | Filter (date/payable/school/authority/rate/contract) | SCRN2 subfile rows |
| School Search | WTRNUM from TBL009 | Reload subfile with new school filter | Updated subfile |
| Detail View | YCAPP#, YCASQ# from subfile | CALL STC732 | Display (STC732 not staged) |
| Approval | 'X' selections, STCREX chain | UPDATE STCREX with CURDTE/STIME/INUSR# | STCREX updated records |

---

## 13. User Interface Analysis

### 13.1 SCRN2 -- Subfile Row

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 8 | 2 | SEL | Input (1A) | 'I' = view, 'X' = approve; *IN21 -> RI+PC |
| 8 | 4 | YCCSTR | Output (3,0) | School number, blue, edit code Z |
| 8 | 8 | YCCRSC | Output (8A) | Absence type, pink |
| 8 | 17 | YAPLVT | Output (2A) | Approval level type, white |
| 8 | 20 | YCLADT | Output (8,0) | Leave application date, green, DD/MM/YYYY |
| 8 | 31 | YCCDAY | Output (1) | Leave day, pink |
| 8 | 33 | MTCHNM | Output (10) | On-leave teacher name, blue |
| 8 | 44 | MFIXED | Output (1A) | Fixed pay flag for on-leave teacher, red |
| 8 | 46 | YXRRER | Output (2,0) | On-leave teacher rate, yellow, '  %' edit |
| 8 | 50 | YCRDTE | Output (8,0) | Relief date, green, DD/MM/YYYY |
| 8 | 61 | YCRDAY | Output (1) | Relief day, pink |
| 8 | 63 | RTCHNM | Output (12) | Relief teacher name, blue |
| 8 | 76 | RFIXED | Output (1A) | Fixed pay flag for relief teacher, red |
| 8 | 78 | YCRRER | Output (2,0) | Relief teacher rate, yellow, '  %' edit |

Hidden fields in SCRN2: YCAPP# (8S), YCASQ# (3S), YCCCS# (6S) -- used for STC732 and STCREX chain.

### 13.2 SCRN1 -- Subfile Control

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC812-1' | Constant | White |
| 1 | 19 | CTLCTR | Output | School name, reverse image, white |
| 1 | 65 | 'Date:' | Constant | White |
| 1 | 71 | SCDATE | Output | 8Y date, yellow |
| 2 | 19 | 'Class Relief Special Approval' | Constant | Reverse image, white |
| 2 | 65 | 'Time:' | Constant | White |
| 2 | 71 | TIME | Output | Yellow |
| 4 | 2 | 'School :' | Constant | White |
| 4 | 11 | WTRNUM | Input/Output | 3Y 0, cyan, underline; *IN21 -> RI+PC |
| 4 | 16 | '(Blank for all authorised schools)' | Constant | Blue |
| 5 | 2 | 'Earliest Leave Application Date For Approval:' | Constant | Green |
| 5 | 48 | BCKDMY | Output | 8,0 date, pink, DD/MM/YYYY |
| 6 | 2 | Column header line 1 | Constant | White |
| 7 | 2 | 'Sel # Unit   Type  Date...' | Constant | White, underline |

**Function Keys -- SCRN1:**

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return |
| CF02 | KB | Search School (Cmd 02) |
| CF07 | KG | Accept (Cmd 07) |
| CHANGE | *IN02 | Triggers subfile reload when WTRNUM changes |

### 13.3 SCRN3 -- Footer

| Row | Column | Field | Notes |
|---|---|---|---|
| 20 | 9 | ERROR | 60A, red |
| 21 | 2 | CTLSCR | Ref MENUCTL, white |
| 22 | 2 | 'Cmd 01 = Return' | White |
| 22 | 30 | 'I = View Details' | -- |
| 23 | 2 | 'Cmd 02 = Search Sch' | White |
| 23 | 30 | '"X" + Cmd 07 = Accept Rec' | Pink |

---

## 14. Reports

No printer file reports generated by STC812.

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Parameters | Available |
|---|---|---|---|---|
| GETDAT | STC812 | Get current date (6-digit, no century) | SYSDT6 (out) | Available (CTLSRC) |
| DATE05 | STC812 | Subtract days from a date | INDAT6, OTDAT6 (out), WBDAY, 'DMY' | Available (CTLSRC) |
| DAT505 | STC812 | Reformat date with century | OUTCEN(1), OTDAT6, BCKDMY (out 8-digit) | Available (CTLSRC) |
| DAT507 | STC812 | Date format conversion | INDATE, 'DMY'/'YMD', OTFORM, OTDATE | Available (CTLSRC) |
| DATE10 | STC812 | Get current date with century | SCDATE (out) | Available (CTLSRC) |
| SGM527 | STC812 (LDSFLE) | Check user authority for school | OUTNM1(user#), OUTNM2(school#), OUTCD1(out 1A) | Not staged |
| TBL009 | STC812 | School lookup screen | OUTNM2(30) in/out | Not staged |
| SST508 | STC812 (LDSFLE) | Build teacher name | STFNAM(12), STLNAM(16), STONAM(16), TCHNAX(44 out) | Not staged |
| STC732 | STC812 | View class relief record details | INNUMB(5), YCAPP#(8), YCASQ#(3) | Not staged |

### 15.2 Display Files

| File | Used By | Purpose |
|---|---|---|
| STC812FM | STC812 | WORKSTN; SCRN2 (subfile), SCRN1 (SFL control), SCRN3 (footer) |

### 15.3 Printer Files

None.

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Please select by 'X' the records." | Defined; no code path found in staged source | ERROR SCRN3 row 20 |
| ERR,2 | "This rec require approval from EDU." | Defined; trigger condition unable to determine from source code | ERROR SCRN3 row 20 |
| ERR,3 | "Please select at least one record for payment process." | Cmd 07 pressed but no 'X' selections (*IN18=OFF) | ERROR SCRN3 row 20 |

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Module access | Menu-level authority only | No SGM580 or authentication program called |
| Per-record school authority | SGM527 called per record in LDSFLE | Records for unauthorised schools silently excluded |
| Approval stamping | INUSR# from MENUPRF | Full audit trail: user, date, time |

**Risk:** No programmatic authentication. If STC812 is invoked directly (bypassing the menu), all class relief records visible to the user's QSYS profile may be accessible.

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu calls STC812 directly] --> STC812[STC812 RPG Display]
    STC812 --> GETDAT[GETDAT Current Date]
    STC812 --> DATE05[DATE05 Date Subtract]
    STC812 --> DAT505[DAT505 Date Reformat]
    STC812 --> DAT507[DAT507 Date Convert]
    STC812 --> DATE10[DATE10 Date with Century]
    STC812 --> SGM527[SGM527 School Authority]
    STC812 --> TBL009[TBL009 School Lookup]
    STC812 --> SST508[SST508 Build Name]
    STC812 --> STC732[STC732 Detail View]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| Menu | STC812 | Invoke module | Menu selection |
| STC812 | GETDAT | Current date (no century) | Initialisation |
| STC812 | DATE05 | Subtract WBDAY days | Eligibility date calc |
| STC812 | DAT505 | Add century to date | After DATE05 |
| STC812 | DAT507 (x3) | Date conversions | Various |
| STC812 | DATE10 | Current date with century | CURDTE init |
| STC812 | SGM527 | Per-school authority check | LDSFLE per record |
| STC812 | TBL009 | School lookup | Cmd 02 (KB) |
| STC812 | SST508 | Teacher name building | LDSFLE per record (x2) |
| STC812 | STC732 | Record detail view | SEL='I' |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    STC812[STC812 RPG no CL] --> STC812FM[(STC812FM Display File)]
    STC812 --> OPTIONS[(OPTIONS System Options)]
    STC812 --> MENUCTL[(MENUCTL Session)]
    STC812 --> MENUPRF[(MENUPRF User Profile)]
    STC812 --> SGMTRD[(SGMTRD Payroll Period)]
    STC812 --> STCRELL4[(STCRELL4 Relief Records)]
    STC812 --> STCMST[(STCMST Teacher Master)]
    STC812 --> STCAPL[(STCAPL Leave Application)]
    STC812 --> STCCNT[(STCCNT Teacher Contract)]
    STC812 --> STCREX[(STCREX Approval Update)]
    STC812 --> GETDAT[GETDAT]
    STC812 --> DATE05[DATE05]
    STC812 --> DAT505[DAT505]
    STC812 --> DAT507[DAT507]
    STC812 --> DATE10[DATE10]
    STC812 --> SGM527[SGM527 School Auth]
    STC812 --> TBL009[TBL009 School Lookup]
    STC812 --> SST508[SST508 Name Builder]
    STC812 --> STC732[STC732 Detail View]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC812 | RPG/400 | Main program | Available (staged) |
| STC812FM | DDS Display File | SCRN2/SCRN1/SCRN3 | Available (staged) |
| GETDAT/DATE05/DAT505/DAT507/DATE10 | Utilities | Date handling | Available (CTLSRC) |
| SGM527 | RPG/400 | Per-school authority | Not staged |
| TBL009 | RPG/400 | School lookup | Not staged |
| SST508 | RPG/400 | Teacher name | Not staged |
| STC732 | RPG/400 | Detail view | Not staged |
| OPTIONS/MENUCTL/MENUPRF/SGMTRD/STCRELL4/STCMST/STCAPL/STCCNT | Database files | Various read | Not staged (source) |
| STCREX | Database file | Approval update | Not staged (source) |

---

## 20. Logical Architecture

**Single-Tier RPG:** No CL controller. STC812 handles all logic directly: startup, date calculations, subfile loading, filtering, approval stamping.

**Subroutines:** NEWOPT (subfile management), LDSFLE (record filtering and loading), CHKTCT (relief teacher contract), CHKMTC (on-leave teacher contract).

**External dependencies (not staged):** SGM527, TBL009, SST508, STC732. These represent significant gaps for modernisation planning.

---

## 21. Diagram Index

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Main Process Flow | 5.2 | Full flow from start to approval loop |
| Figure 2 | ERD | 11.x | 5-entity ERD: STCRELL4, STCMST, STCCNT, STCAPL, STCREX |
| Figure 3 | Call Hierarchy | 18 | Direct menu call -> RPG -> 9 called programs |
| Figure 4 | Component Dependency | 19 | All components, 10 database files, 4 external programs |

---

## 22. Technical Observations

### 22.1 Code Complexity Metrics

| Metric | Value |
|---|---|
| Total source lines | ~548 (RPG + DDS) |
| RPG complexity | Medium-High -- subfile with INFDS, 4 subroutines, 5+ date utilities |
| External calls | 9 (5 date utilities + SGM527, TBL009, SST508, STC732) |
| Database files | 10 (9 read + 1 update) |
| Subfile size | 13 records, page 12 |

### 22.2 Notable Patterns

| Pattern | Notes |
|---|---|
| No CL controller | Unusual -- called directly from menu; no authentication program |
| INFDS for SFLLOC | Scroll position preserved via INFDS data structure |
| Dual teacher lookup per row | STCMST and STCCNT both read twice per subfile row (on-leave + relief teacher) |
| June 2017 rule reversal | Earlier code excluded fixed-pay teacher scenarios (commented-out SETOF 14); June 2017 changed this to require approval (SETON 14) |
| OPTION 8310 hard dependency | Module silently exits if this option is missing |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| SGM527, TBL009, STC732, SST508 | Not staged |
| STCRELL4 base physical file | Logical file; base PF unknown |
| STCREX DDL | Approval table; derived from RPG usage |
| ERR,1 and ERR,2 triggers | Defined but code paths not found in staged source |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Conditional | Available |
|---|---|---|---|
| OPTIONS | IF K | No | Not staged (source) |
| MENUCTL | IF | No | Not staged (source) |
| MENUPRF | IF K | No | Not staged (source) |
| SGMTRD | IF K | No | Not staged (source) |
| STCRELL4 | IF K | No | Not staged (source) |
| STCMST | IF K | No | Not staged (source) |
| STCAPL | IF K | No | Not staged (source) |
| STCCNT | IF K | No | Not staged (source) |
| STCREX | UF K | No | Not staged (source) |

### A.2 Programs

| Program | Purpose | Available |
|---|---|---|
| GETDAT | Current date | Available (CTLSRC) |
| DATE05 | Date subtraction | Available (CTLSRC) |
| DAT505 | Date reformat | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| SGM527 | School authority | Not staged |
| TBL009 | School lookup | Not staged |
| SST508 | Teacher name | Not staged |
| STC732 | Detail view | Not staged |

### A.3 Display Files

| File | Available |
|---|---|
| STC812FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Copybooks

None identified.

### A.6 Summary

| Category | Total | Available | Not Staged |
|---|---|---|---|
| Database files | 9 | 0 | 9 |
| Programs | 9 | 5 | 4 |
| Display files | 1 | 1 | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC812.RPG | RPG/400 OPM fixed-format | 443 |
| STC812FM.DSPF | DDS Display File | 105 |

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in STC812_Class_Relief_Special_Approval\ |

---

## Appendix D: Program Call Matrix

### D.1 STC812 (Calls)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | GETDAT | SYSDT6 | Current date no century |
| 2 | DATE05 | INDAT6, BCKDT6(out), WBDAY, 'DMY' | Subtract days |
| 3 | DAT505 | OUTCEN(1), BCKDT6, BCKDMY(out 8) | Add century |
| 4 | DAT507 (1) | BCKDMY, 'DMY', 'YMD', WBYMD8(out) | Convert earliest date to YMD |
| 5 | DATE10 | SCDATE(out) | Current date with century |
| 6 | DAT507 (2) | SCDATE, 'DMY', 'YMD', CURDTE(out) | Convert current date to YMD |
| 7 | DAT507 (3) | SCLADT/SCRDTE, 'YMD', 'DMY', OTDATE | Convert dates for display |
| 8 | SGM527 | INUSR#, SCCSTR, OUTCD1(out) | Per-record school authority |
| 9 | TBL009 | OUTNM2(30) | School lookup |
| 10 | SST508 | STFNAM(12), STLNAM(16), STONAM(16), TCHNAX(44 out) | Teacher name (x2 per row) |
| 11 | STC732 | INNUMB(5), YCAPP#(8), YCASQ#(3) | Detail view |

### D.2 Summary

| Caller | Called Count |
|---|---|
| STC812 | 11 (including 2 SST508 calls per row and 3 DAT507 calls) |

---

## Appendix E: User Stories and Business Rules

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Browse Class Relief Records Requiring Special Approval | HR/EDU admin | P0 | High | Confirmed |
| US-002 | Filter Records by School | HR/EDU admin | P1 | High | Confirmed |
| US-003 | View Relief Record Details | HR/EDU admin | P1 | High | Confirmed (STC732 not staged) |
| US-004 | Approve Selected Records | HR/EDU admin | P0 | High | Confirmed |
| US-005 | Return to Menu | HR/EDU admin | P0 | High | Confirmed |

### E.2 User Stories Detail

**US-001:** As an HR/EDU admin, I want to see relief records requiring approval, so I can identify what needs authorisation. BR-001 through BR-007. P0 High.
**US-002:** As an HR/EDU admin, I want to filter by school. BR-005. P1 High.
**US-003:** As an HR/EDU admin, I want to view full record details. BR-006. P1 High.
**US-004:** As an HR/EDU admin, I want to approve selected records. BR-007, BR-008. P0 High.
**US-005:** Exit. P0 High.

### E.3 Business Rules Catalog

| ID | Rule | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | OPTION 8310 must be configured | System Setup | P0 | Yes |
| BR-002 | Leave date must be within eligibility window | Date Filter | P0 | Yes |
| BR-003 | Relief date must be within payroll period | Date Filter | P0 | Yes |
| BR-004 | Relief must be payable | Record Filter | P0 | Yes |
| BR-005 | User must be authorised for the school | Access Control | P0 | Yes (requires SGM527) |
| BR-006 | Special approval required when relief rate > approved rate | Business Rule | P0 | Yes |
| BR-007 | Special approval (HRD+EDU) required for fixed-pay MC teacher with non-fixed-pay relief | Business Rule | P0 | Yes |
| BR-008 | Approval stamped with date, time, user; only unapproved records updated | Audit | P0 | Yes |

Full business-view documents: STC812-Business-Rules-Wiki.md and STC812-User-Stories.md in the same folder.

---

*End of STC812 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC812_Class_Relief_Special_Approval\*
