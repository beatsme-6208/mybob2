# Functional Specification — STC676 View/Print Individual Teacher Payroll

**Document Version:** 1.0  
**Program:** STC676 / STC676CL  
**Menu S No:** 393  
**Module Title:** View/Print Individual Teacher Payroll  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC676 is an interactive prompt module that enables viewing and printing of an individual teacher's payroll records for a specified date range. It validates the teacher number and date range, checks authority for both YMS class commission (STCLPRL3) and Licensee/Satellite payroll (SFLPRDL7) records, then calls STC677 to present the detail view.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC676CL | CL Program | Controller: SGM580 auth check, calls STC676 with INNBR |
| STC676 | RPG Program | Interactive prompt: validates Teacher#, FRYM, TOYM, authority; calls STC677 |
| STC676FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Enquiry

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC676 |
| Title | Teacher Payroll Enquiry |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Teacher# (TNUM) | 5-digit numeric | Teacher identification number |
| From Payroll YYYYMM (FRYM) | 6-digit numeric | Start of payroll period range |
| To Payroll YYYYMM (TOYM) | 6-digit numeric | End of payroll period range |

**Output Fields:**

| Field | Description |
|-------|-------------|
| TNAME | Teacher name (40 chars) |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 03 (F3) | Search Teacher# (calls STC501) |
| Cmd 07 (F7) | Accept — trigger validations and call STC677 |

---

## 4. Processing Flow

### 4.1 CL Controller (STC676CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → authority check; exit on failure.
3. Call **STC676** with INNBR.
4. Exit.

### 4.2 RPG Interactive (STC676)

1. Open MENUCTL, chain key 1 → school name, close.
2. Call **DATE10** → SYSDAT; **DAT507** → CURDTE (YMD) → CURYM.
3. Chain SCHUALL1 by INNUMB + 'Y' (default school) → SCHALN (access level).
4. Set indicator 61 = off. Chain SCHPAL for 'STC677' → if SCHALN ≥ SCHPSL → set indicator 61 (franchise access).
5. Chain MKTSLP by INNUMB → if MKSTYP = 'C' → set indicator 61.
6. Display SCRN1; loop:
   - F1 (KA) → exit.
   - F3 (KC) → call **STC501** with TNUM; go to START.
   - F7 (KG) → call VALIDT.
7. **VALIDT subroutine:**
   a. TNUM = 0 → error 03.
   b. STCMST chain → error 04 if not found; call **SST508** for name.
   c. FRYM = 0 → error 01; date format via **SGM525** → error 08; range via **DAT506** → error.
   d. TOYM = 0 → error 02; date format via **SGM525** → error 09; range via **DAT506** → error.
   e. TOYM < FRYM → error 05.
   f. SETLL STCLPRL3 by TNUM+FRYM; READE loop:
      - If STCPYM > TOYM → exit.
      - Set indicator 10 (record found).
      - Call **SGM527** per record → if authorised → set indicator 11; leave.
   g. If indicator 10 = off (no YMS records):
      - Scan SFLPRDL7 by TNUM+FRYM; for each record with SFLSTS='P' and SFLTPY ≤ TOYM:
        - If indicator 61 = '0': chain SFRUAL; if found, set indicator 11.
        - Set indicator 12 (Licensee record found).
      - If indicator 12 = off → error 06 (no records).
   h. If indicator 11 = off AND indicator 61 = off → error 07 (not authorised).
8. All pass → call **STC677** (TNUM, FRYM, TOYM); go to START.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name |
| STCMST | Input (chain) | TNUM | Teacher Master — existence and name |
| STCLPRL3 | Input (read) | TNUM+FRYM | YMS payroll run detail — existence and authority |
| SFLPRDL7 | Input (read) | TNUM+FRYM | Franchise/Licensee payroll — fallback existence check |
| SFRUAL | Input (chain) | INNUMB+SFLLID | Franchise user access control |
| SCHPAL | Input (chain) | 'STC677' | School program access level table |
| MKTSLP | Input (chain) | INNUMB | Marketing slip — broad franchise access |
| SCHUALL1 | Input (chain) | INNUMB+'Y' | School-user link — access level |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC676CL | Authority check (level 1) |
| STC501 | STC676 | Teacher search |
| SST508 | STC676 | Retrieve teacher full name |
| STC677 | STC676 | Payroll detail/print view |
| SGM527 | STC676 | Per-school access check |
| DATE10 | STC676 | System date with century |
| DAT507 | STC676 | Date conversion |
| SGM525 | STC676 | Date validity |
| DAT506 | STC676 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Payroll YYYYMM From must not be blank! |
| 02 | Payroll YYYYMM To must not be blank! |
| 03 | Teacher Number must not be blank! |
| 04 | Teacher Not exist, please check! |
| 05 | Payroll YYYYMM To must not be earlier than YYYYMM From! |
| 06 | There is no payroll rec for this teacher. |
| 07 | You are not authorised to view this teacher payroll. |
| 08 | From YYYYMM must be in YYYYMM format. |
| 09 | To YYYYMM must be in YYYYMM format. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-676-001 | SGM580 level-1 authority is mandatory. |
| BR-676-002 | SGM527 per-YMS-record authority check. |
| BR-676-003 | Franchise access via SFRUAL if no broad authority. |
| BR-676-004 | MKTSLP type 'C' grants broad franchise access. |
| BR-676-005 | SCHPAL for STC677 sets broad access if level met. |
| BR-676-010 | Teacher# must not be blank and must exist in STCMST. |
| BR-676-020–021 | From YYYYMM: not blank, valid format. |
| BR-676-030–032 | To YYYYMM: not blank, valid format, not before From. |
| BR-676-040 | STCLPRL3 scanned for YMS records; per-record SGM527 check. |
| BR-676-042 | SFLPRDL7 scanned if no YMS records (status 'P' only). |
| BR-676-044 | No records of either type → error 06. |
| BR-676-045 | Records but no authority → error 07. |
| BR-676-050 | STC677 called with TNUM + FRYM + TOYM on successful validation. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC676CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Setup franchise flags\nSCHPAL + MKTSLP]
    C --> D[SCRN1 Teacher Payroll\nEnquiry prompt]
    D -- F1 --> Z
    D -- F3 --> E[STC501 Teacher Search]
    E --> D
    D -- F7 --> F{Teacher# / FRYM / TOYM\nValidation}
    F -- Error --> D
    F -- OK --> G[Scan STCLPRL3\nYMS records + SGM527]
    G -- Found+Auth --> I[Call STC677]
    G -- Not Found --> H[Scan SFLPRDL7\nLicensee records + SFRUAL]
    H -- Not Found --> D
    H -- Found+Auth --> I
    G -- Not Auth --> D
    H -- Not Auth --> D
    I --> D
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal TNUM PK "Teacher Number"
    }
    PayrollRunDetailL3_STCLPRL3 {
        decimal TNUM PK "Teacher#"
        decimal STCPYM PK "Yr/Mth"
        decimal STRNUM "School"
    }
    FranchisePayrollL7_SFLPRDL7 {
        decimal TNUM PK "Teacher#"
        char SFLLID "Licensee ID"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User#"
        char SFLLID PK "Licensee ID"
    }
    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "TNUM"
    TeacherMaster_STCMST ||--|{ FranchisePayrollL7_SFLPRDL7 : "TNUM"
    FranchisePayrollL7_SFLPRDL7 }|--|| FranchiseUserAccess_SFRUAL : "SFLLID"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC676CL
    STC676CL --> SGM580
    STC676CL --> STC676[STC676 RPG]
    STC676 --> STC501
    STC676 --> SST508
    STC676 --> SGM527
    STC676 --> STC677
    STC676 --> DATE10
    STC676 --> DAT507
    STC676 --> SGM525
    STC676 --> DAT506
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC676CL] --> RPG[STC676 RPG]
    RPG --> DSPF[STC676FM SCRN1]
    RPG --> STC501
    RPG --> SST508
    RPG --> SGM527
    RPG --> STC677[STC677 Detail View]
    RPG --> STCMST
    RPG --> STCLPRL3
    RPG --> SFLPRDL7
    RPG --> SFRUAL
    RPG --> SCHPAL
    RPG --> MKTSLP
    RPG --> SCHUALL1
    RPG --> MENUCTL
```

---

## Appendix E — User Stories

### US-676-001 — Access Control and Authority Setup
**As a** School Payroll Administrator, **I want** franchise access flags set at startup, **so that** I see correct data scope.

### US-676-002 — Enter or Search Teacher Number
**As a** School Payroll Administrator, **I want** to enter or search a teacher number, **so that** I retrieve the right teacher.

### US-676-003 — Enter Payroll Year/Month Date Range
**As a** School Payroll Administrator, **I want** to enter a From–To YYYYMM range, **so that** I see payroll for that period.

### US-676-004 — Authority Check on Payroll Records
**As a** School Payroll Administrator, **I want** authority checked for both YMS and Licensee records, **so that** I cannot see unauthorised data.

### US-676-005 — View Teacher Payroll Details
**As a** School Payroll Administrator, **I want** to press Cmd 07 and open STC677, **so that** I can view/print the teacher's full payroll.
