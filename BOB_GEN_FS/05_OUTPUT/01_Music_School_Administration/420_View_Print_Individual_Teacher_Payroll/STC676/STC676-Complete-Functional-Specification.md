# Functional Specification — STC676 View/Print Individual Teacher Payroll

**Document Version:** 1.0  
**Program:** STC676 / STC676CL  
**Menu S No:** 420  
**Module Title:** View/Print Individual Teacher Payroll  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-18 (copied+adapted from S393 set per rule 10.1; spot-checked against staged STC676CL.CLP and STC676.RPG)  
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

## 9. User Stories

### Epic

As a **School Payroll Administrator**, I need to view or print the full payroll details for an individual teacher over a date range, including both YMS class commission and Licensee/Satellite payroll records, so that I can review and verify the teacher's payroll history.

### US-676-001 - Access Control and Authority Setup

**As a** School Payroll Administrator,  
**I want** school-level authority checked and my franchise access level determined at startup,  
**So that** I only see payroll records for schools and licensees I am authorised for.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without showing any screen.
- AC2: School program access level (SCHPAL) for STC677 is checked at startup to set the franchise view authority flag.
- AC3: MKTSLP is checked; if the user has type 'C', the franchise view authority flag is set.

### US-676-002 - Enter or Search Teacher Number

**As a** School Payroll Administrator,  
**I want** to enter or search for a teacher number,  
**So that** I retrieve the specific teacher's payroll history.

**Acceptance Criteria:**
- AC1: Blank Teacher# triggers "Teacher Number must not be blank!" and returns.
- AC2: Non-existent Teacher# triggers "Teacher Not exist, please check!" and returns.
- AC3: Cmd 03 (F3) opens teacher search (STC501).
- AC4: Teacher name is displayed when Teacher# is validated.

### US-676-003 - Enter Payroll Year/Month Date Range

**As a** School Payroll Administrator,  
**I want** to enter a From and To payroll year/month range,  
**So that** I see the teacher's complete payroll history for that period.

**Acceptance Criteria:**
- AC1: Blank From YYYYMM triggers "Payroll YYYYMM From must not be blank!" and returns.
- AC2: Invalid From format triggers "From YYYYMM must be in YYYYMM format." and returns.
- AC3: Blank To YYYYMM triggers "Payroll YYYYMM To must not be blank!" and returns.
- AC4: Invalid To format triggers "To YYYYMM must be in YYYYMM format." and returns.
- AC5: To YYYYMM earlier than From YYYYMM triggers "Payroll YYYYMM To must not be earlier than YYYYMM From!" and returns.

### US-676-004 - Authority Check on Payroll Records

**As a** School Payroll Administrator,  
**I want** the system to verify I have authority to view the teacher's payroll data before showing it,  
**So that** I cannot access records for schools or licensees I am not permitted to see.

**Acceptance Criteria:**
- AC1: STCLPRL3 is scanned for YMS class commission records within the date range; per record SGM527 is called to verify school authority.
- AC2: If no YMS records are found, SFLPRDL7 is scanned for Licensee/Satellite payroll records (status 'P') within the range.
- AC3: For SFLPRDL7 records, the user's franchise access is checked via SFRUAL if broad authority is not set.
- AC4: If neither type of record is found - "There is no payroll rec for this teacher."
- AC5: If records exist but user has no authority - "You are not authorised to view this teacher payroll."

### US-676-005 - View Teacher Payroll Details

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) and see the teacher's payroll details,  
**So that** I can review and optionally print the full payroll breakdown.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 calls STC677 with Teacher#, From YYYYMM, and To YYYYMM.
- AC2: After returning from STC677, the prompt screen is redisplayed for further queries.

---

## 9A. Embedded ERD (Business View)

### Entity Overview

The module reads payroll history for one teacher from two alternative sources and gates everything behind user authority:

| Entity | Physical Table | Role in Module |
|--------|---------------|----------------|
| TeacherMaster_STCMST | STCMST | Validates teacher number; provides name |
| PayrollRunDetailL3_STCLPRL3 | STCLPRL3 | YMS payroll records - scanned for existence and authority |
| FranchisePayrollL7_SFLPRDL7 | SFLPRDL7 | Licensee/Satellite payroll - fallback if no YMS records |
| FranchiseUserAccess_SFRUAL | SFRUAL | Controls which Licensee IDs the user may access |
| SchoolProgramAccess_SCHPAL | SCHPAL | Determines if user's school level meets STC677 requirement |
| MarketingSlip_MKTSLP | MKTSLP | Broad franchise access check (type C = full access) |
| SchoolUserLink_SCHUALL1 | SCHUALL1 | Provides user's school access level |
| MenuControl_MENUCTL | MENUCTL | Screen header |

### Entity Definitions

- **TeacherMaster_STCMST** - PK: TNUM (Teacher Number). Attributes: STFNAM (First Name), STLNAM (Last Name).
- **PayrollRunDetailL3_STCLPRL3** - Composite PK: TNUM (Teacher#) + STCPYM (Payroll Yr/Mth). Attributes: STRNUM (School Number), STCAPA (Amount).
- **FranchisePayrollL7_SFLPRDL7** - Composite PK: TNUM (Teacher#) + SFLTPY (Payroll Yr/Mth). Attributes: SFLLID (Franchise Licensee ID), SFLSTS (Status, P = Processed).
- **FranchiseUserAccess_SFRUAL** - Composite PK: INNUMB (User Internal#) + SFLLID (Franchise Licensee ID).
- **SchoolProgramAccess_SCHPAL** - PK: SCHPGM (Program Name). Attributes: SCHPSL (Required Access Level).
- **MarketingSlip_MKTSLP** - PK: INNUMB (User Internal#). Attributes: MKSTYP (Type, C = Full Access).
- **SchoolUserLink_SCHUALL1** - PK: INNUMB (User Internal#). Attributes: XSCDFS (Default Flag), SCHALN (School Access Level).
- **MenuControl_MENUCTL** - PK: CTLKEY (Key = 1). Attributes: CTLCTR (School Name).

### Relationships

| Relationship | Cardinality | Meaning |
|--------------|-------------|---------|
| TeacherMaster_STCMST to PayrollRunDetailL3_STCLPRL3 | one-to-many (TNUM) | A teacher has many YMS payroll period records |
| TeacherMaster_STCMST to FranchisePayrollL7_SFLPRDL7 | one-to-many (TNUM) | A teacher has many Licensee payroll period records |
| FranchisePayrollL7_SFLPRDL7 to FranchiseUserAccess_SFRUAL | many-to-one (SFLLID) | Each Licensee payroll record belongs to a Licensee ID the user may or may not access |
| SchoolProgramAccess_SCHPAL to SchoolUserLink_SCHUALL1 | one-to-many (program STC677) | Program access level feeds the user's school access evaluation |
| MarketingSlip_MKTSLP to FranchisePayrollL7_SFLPRDL7 | one-to-many (type C auth) | Type 'C' slip grants broad franchise viewing |
| MenuControl_MENUCTL to PayrollRunDetailL3_STCLPRL3 | one-to-many (screen header) | Control table supplies the school name shown on the screen header |

### Key Design Notes

1. Dual-source payroll model: YMS records (STCLPRL3) are preferred; the Licensee/Satellite source (SFLPRDL7, status 'P' only) is a fallback only when no YMS records exist in the range.
2. Authority is layered: SGM580 gate at CLP level, SCHPAL/MKTSLP franchise flags at startup, and per-record SGM527 school checks during the YMS scan.
3. Entity names are business terms (UPPER_SNAKE); physical table names appear only in the mapping column above and in metadata.
4. The module is strictly read-only; the only write-side effect is the hand-off to STC677 (not staged) for detail view/print.

### Figure 4 - ERD Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal TNUM PK "Teacher Number"
        char STFNAM "First Name"
        char STLNAM "Last Name"
    }
    PayrollRunDetailL3_STCLPRL3 {
        decimal TNUM PK "Teacher#"
        decimal STCPYM PK "Payroll Yr/Mth"
        decimal STRNUM "School Number"
        decimal STCAPA "Amount"
    }
    FranchisePayrollL7_SFLPRDL7 {
        decimal TNUM PK "Teacher#"
        decimal SFLTPY PK "Payroll Yr/Mth"
        char SFLLID "Franchise Licensee ID"
        char SFLSTS "Status (P=Processed)"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User Internal#"
        char SFLLID PK "Franchise Licensee ID"
    }
    SchoolProgramAccess_SCHPAL {
        char SCHPGM PK "Program Name"
        decimal SCHPSL "Required Access Level"
    }
    MarketingSlip_MKTSLP {
        decimal INNUMB PK "User Internal#"
        char MKSTYP "Type (C=Full Access)"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User Internal#"
        char XSCDFS "Default Flag"
        decimal SCHALN "School Access Level"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "TNUM"
    TeacherMaster_STCMST ||--|{ FranchisePayrollL7_SFLPRDL7 : "TNUM"
    FranchisePayrollL7_SFLPRDL7 }|--|| FranchiseUserAccess_SFRUAL : "SFLLID"
    SchoolProgramAccess_SCHPAL ||--o{ SchoolUserLink_SCHUALL1 : "SCHPGM STC677"
    MarketingSlip_MKTSLP ||--o{ FranchisePayrollL7_SFLPRDL7 : "type C auth"
    MenuControl_MENUCTL ||--o{ PayrollRunDetailL3_STCLPRL3 : "screen header"
```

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
