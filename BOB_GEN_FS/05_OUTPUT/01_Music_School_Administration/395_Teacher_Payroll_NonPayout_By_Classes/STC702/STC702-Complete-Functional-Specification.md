# Functional Specification — STC702 Teacher Payroll NonPayout By Classes

**Document Version:** 1.0  
**Program:** STC702 / STC702CL  
**Menu S No:** 395  
**Module Title:** Teacher Payroll NonPayout By Classes  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC702 is a subfile enquiry module that lists all active classes for a teacher where payroll has not yet been processed for the current payroll period. The user may select classes with 'X' to record them in the payroll control file (STCCLP), or drill into class details with 'L' or 'S'. The CL controller manages a temporary work-file member (WRKREG) for staging data.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC702CL | CL Program | Controller: SGM580 auth, MBRGET/ADDMBR for WRKREG, calls STC702, ZAPMBR cleanup |
| STC702 | RPG Program | Interactive subfile: PYYMM determination, teacher validation, class listing, STCCLP write |
| STC702FM | Display File | SCRN2 (SFL) + SCRN1 (SFLCTL) + SCRN3 (footer) + SCRN4 (pop-up) |

---

## 3. Screen Specifications

### SCRN1 — Subfile Control (Teacher Payroll NonPayout By Classes)

| Field | Description |
|-------|-------------|
| Teacher Number (ZTCNUM) | 5-digit teacher number; enterable when not locked |
| Payroll Yr/Mth (PYYMM) | Determined payroll period (output only) |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return |
| Cmd 02 (F2) | Search Teacher# (STC501) |
| Cmd 07 (F7) | Accept — process 'X' selections → STCCLP write |
| Change (02) | Reload subfile for current teacher |
| Roll Up | Load next page |

### SCRN2 — Subfile (Class Rows)

| Column | Description |
|--------|-------------|
| SEL | Selection: X=select, L=detail, S=students |
| Sch | School number |
| Number | Class number |
| Unit | Course name |
| Start Date | Class actual start date (DD/MM/YYYY) |
| Day | Class day code |
| Time | Start and end times |
| Sch (Studio) | Studio school number |
| No. | Student count |
| Max/Act/Res | Max, current, reserved class size |

### SCRN4 — Pop-up Window

Displayed when SGMTRD has no processing date for current Yr/Mth. Message: "Teacher Payroll Processing Date for {CURYM} is not being set up, please check with Education Department." — Cmd 01 to exit only.

---

## 4. Processing Flow

### 4.1 CL Controller (STC702CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → auth check; exit on failure.
3. Call **MBRGET** → allocate work member name (MBR1).
4. Call **ADDMBR** → add member to WRKREG; **ADDLFMBR** → add member to WRKREGL1.
5. OVRDBF WRKREG to member MBR1; OVRDBF WRKREGL1 to member MBR1.
6. Call **STC702** with INNBR, TCHR#, PAYYM, FLAG.
7. DLTOVR *ALL.
8. Call **ZAPMBR** WRKREGL1; call **ZAPMBR** WRKREG → clean up.
9. Exit.

### 4.2 RPG Interactive (STC702)

1. Open MENUCTL → school name, close.
2. Call **DATE10** → SCDATE; **DAT507** → SYSDAT (YMD) → CURYM (YYYYMM); derive DAY.
3. Chain SGMTRD by CURYM → PDAY.
4. If not found: display SCRN4 loop until F1 → exit.
5. If DAY ≥ PDAY: PYYMM = CURYM + 1; if month > 12: PYYMM += 88.
6. Else: PYYMM = CURYM.
7. Call NEWOPT subroutine → load subfile.
8. Main loop:
   - F1 (KA) → exit.
   - F2 (KB) → call **STC501** with ZTCNUM; set change indicator 02.
   - Validate ZTCNUM against STCMST → error 01 if not found; get name via **SST508**.
   - Indicator 02 → call NEWOPT; go to START.
   - Process subfile selections (READE SCRN2):
     - 'L' → call **SGM601** with YCLNUM.
     - 'S' → call **SST605** with YCLNUM.
   - F7 (KG) → process 'X' selections:
     - SCRN2 chain by XRRN; SEL = 'X' → chain STCCLP by RTRREC:
       - Found: update SFPSUH/SFPSUD/SFPSUM.
       - Not found: write new record.

### 4.3 NEWOPT Subroutine

1. Chain STCMST by ZTCNUM → get name via SST508.
2. SETLL SGMCLJL2 by ZTCNUM; reset RRN, SAVRRN.
3. Clear/write SCRN1 subfile; call LDSFLE.

### 4.4 LDSFLE Subroutine

1. Delete all WRKREG records.
2. READE SGMCLJL2 by ZTCNUM:
   - Chain SGMCLS; skip if status ≠ 'A'.
   - Chain SGMCCU → course name.
   - Scan SGMCLJL1 for the class and teacher → find schedule with valid dates.
   - If schedule found: write to WRKREG staging record.
3. Read WRKREGL1 for staged records; for each:
   - Chain STCCLP by RTRCLS → pre-mark SEL = 'X' if found, else blank.
   - Write SCRN2.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | School name |
| SGMCLS | Input (chain) | SCLNUM | Class master — active check |
| SGMCLJL1 | Input (chain/read) | SCLNUM | Class schedule details |
| SGMCLJL2 | Input (read) | ZTCNUM | Classes by teacher |
| SGMCCU | Input (chain) | SGUNUM | Course unit name |
| STCMST | Input (chain) | ZTCNUM | Teacher master |
| WRKREGL1 | Update (read/delete) | — | Work file logical — subfile staging |
| STCCLP | Update (chain/write) | PYYMM+SCLNUM+ZTCNUM | Payroll control — written on 'X' selection |
| SGMTRD | Input (chain) | CURYM | Processing date |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC702CL | Authority check |
| MBRGET | STC702CL | Allocate work member (not found in staged source) |
| ADDMBR | STC702CL | Add member to WRKREG (not found in staged source) |
| ZAPMBR | STC702CL | Clean up WRKREG (not found in staged source) |
| STC501 | STC702 | Teacher search |
| SST508 | STC702 | Teacher full name |
| SGM601 | STC702 | Class detail view |
| SST605 | STC702 | Class student listing |
| DATE10 | STC702 | System date |
| DAT507 | STC702 | Date conversion |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Please enter valid teacher number. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-702-001 | SGM580 level-1 authority is mandatory. |
| BR-702-010 | SGMTRD PDAY required for PYYMM determination. |
| BR-702-011 | No SGMTRD record → SCRN4 pop-up and exit. |
| BR-702-012 | Day ≥ PDAY → PYYMM = next month. |
| BR-702-013 | Day < PDAY → PYYMM = current month. |
| BR-702-020 | Teacher# must exist in STCMST. |
| BR-702-030 | SGMCLJL2 read for teacher; only active (SGMCLS status 'A') classes included. |
| BR-702-034 | Pre-mark 'X' for classes already in STCCLP for PYYMM. |
| BR-702-040–042 | 'X' selection writes/updates STCCLP payroll control record. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[STC702CL: SGM580 + WRKREG setup] --> B[STC702 Startup\nGet PDAY from SGMTRD]
    B -- Not Found --> C[SCRN4 Pop-up\nExit]
    B -- Found --> D[Determine PYYMM\nDay vs PDAY]
    D --> E[SCRN1+SCRN2 Teacher\nPayroll NonPayout screen]
    E -- F1 --> Z[Exit + ZAPMBR]
    E -- F2 Search --> F[STC501]
    F --> E
    E -- Change --> G[Reload subfile SGMCLJL2]
    G --> E
    E -- L --> H[SGM601 Class Detail]
    E -- S --> I[SST605 Students]
    H --> E
    I --> E
    E -- X + F7 --> J[Write/Update STCCLP]
    J --> E
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal ZTCNUM PK "Teacher#"
    }
    ClassJournalL2_SGMCLJL2 {
        decimal ZTCNUM PK "Teacher#"
        decimal SCLNUM "Class#"
    }
    ClassMaster_SGMCLS {
        decimal SCLNUM PK "Class#"
        char SCLSTS "Status"
    }
    PayrollControlFile_STCCLP {
        decimal SFPPYM PK "PYYMM"
        decimal SFPCLS PK "Class#"
        decimal SFPTCH PK "Teacher#"
    }
    TransactionDate_SGMTRD {
        decimal CURYM PK "Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    TeacherMaster_STCMST ||--|{ ClassJournalL2_SGMCLJL2 : "ZTCNUM"
    ClassJournalL2_SGMCLJL2 ||--|{ ClassMaster_SGMCLS : "SCLNUM"
    ClassJournalL2_SGMCLJL2 ||--o| PayrollControlFile_STCCLP : "PYYMM+SCLNUM+ZTCNUM"
    TransactionDate_SGMTRD ||--o{ PayrollControlFile_STCCLP : "PYYMM"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC702CL
    STC702CL --> SGM580
    STC702CL --> MBRGET_ADDMBR[MBRGET / ADDMBR\nNot Found]
    STC702CL --> STC702[STC702 RPG]
    STC702 --> STC501
    STC702 --> SST508
    STC702 --> SGM601
    STC702 --> SST605
    STC702 --> DATE10
    STC702 --> DAT507
    STC702CL --> ZAPMBR[ZAPMBR Not Found]
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC702CL] --> RPG[STC702 RPG]
    RPG --> DSPF[STC702FM\nSCRN1 SCRN2 SCRN3 SCRN4]
    RPG --> STC501
    RPG --> SST508
    RPG --> SGM601
    RPG --> SST605
    RPG --> SGMCLJL2
    RPG --> SGMCLS
    RPG --> SGMCLJL1
    RPG --> SGMCCU
    RPG --> STCMST
    RPG --> STCCLP
    RPG --> SGMTRD
    RPG --> WRKREGL1
    CL --> MBRGET_ADDMBR_ZAPMBR[MBRGET/ADDMBR/ZAPMBR]
```

---

## Appendix E — User Stories

### US-702-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced, **so that** only authorised users can view/update teacher payroll classes.

### US-702-002 — Determine Payroll Year/Month
**As a** School Payroll Administrator, **I want** PYYMM determined from SGMTRD, **so that** I am always working with the correct period.

### US-702-003 — Select Teacher and View Non-Paid Classes
**As a** School Payroll Administrator, **I want** to select a teacher and see their unpaid classes, **so that** I can identify missing payroll entries.

### US-702-004 — Drill Down to Class Details
**As a** School Payroll Administrator, **I want** to use 'L' or 'S' to view class details or students, **so that** I can verify before adding to payroll.

### US-702-005 — Add Classes to Payroll Processing
**As a** School Payroll Administrator, **I want** to select 'X' and press Cmd 07 to write STCCLP records, **so that** missing classes are added to the teacher's payroll.
