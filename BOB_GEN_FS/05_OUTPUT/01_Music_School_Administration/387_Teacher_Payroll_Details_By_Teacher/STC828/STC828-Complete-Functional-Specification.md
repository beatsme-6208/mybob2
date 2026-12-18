# Functional Specification — STC828 Teacher Payroll Details By Teacher

**Document Version:** 1.0  
**Program:** STC828 / STC828CL  
**Menu S No:** 387  
**Module Title:** Teacher Payroll Details By Teacher  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## Table of Contents

1. Overview  
2. Program Components  
3. Screen Specifications  
4. Processing Flow  
5. Database Files  
6. Called Programs & Utilities  
7. Error Messages  
8. Business Rules  
9. Appendix A — Process Flow Diagram  
10. Appendix B — Entity Relationship Diagram  
11. Appendix C — Call Hierarchy  
12. Appendix D — Component Graph  
13. Appendix E — User Stories

---

## 1. Overview

STC828 is a print-dispatch module that accepts a Payroll Yr/Mth and Teacher# and then generates all relevant payroll detail reports for that teacher. It scans YMS and Franchise payroll records, accumulates amounts by type (commission, adjustment, franchise), and calls a set of sub-report programs based on what amounts are found.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC828CL | CL Program | Controller: SGM580 auth check, calls STC828 |
| STC828 | RPG Program | Interactive prompt: validates Yr/Mth and Teacher#, accumulates amounts, dispatches to sub-reports |
| STC828FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Details List By Teacher#

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC828 |
| Title | Teacher Payroll Details List By Teacher# |
| Purpose | User enters Payroll Yr/Mth and Teacher# to trigger report generation |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Payroll Yr/Mth | 6-digit numeric | Payroll period to report on |
| Teacher# | 5-digit numeric | Teacher identification number |

**Output Fields:**

| Field | Description |
|-------|-------------|
| MTCHNM | Teacher name (40 chars) — displayed when Teacher# is validated |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 02 (F2) | Search Teacher# (calls STC501) |
| Cmd 07 (F7) | Accept — trigger validations and report dispatch |

---

## 4. Processing Flow

### 4.1 CL Controller (STC828CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 — authority check; exit on failure.
3. Call **STC828** with INNBR.
4. Exit.

### 4.2 RPG Interactive (STC828)

1. Chain MENUCTL key 1 → school name for header.
2. Call **DAT508** → SCDATE (current date with century); **DAT507** → CURDTE (YMD) and CURYM (YYYYMM).
3. Pre-fill PYYMM with CURYM.
4. Display SCRN1; loop:
   - F1 (KA) → exit.
   - F2 (KB) → call **STC501** with MTCHR# to search teacher; populate MTCHR#.
   - F7 (KG) → validations.
5. **Payroll Yr/Mth validation:**
   a. PYYMM = 0 → error 01.
   b. Date format via **SGM525** → error 02.
   c. Date range via **DAT506** → error.
   d. SGMTRD chain on PYYMM:
      - Not found AND PYYMM > CURYM → error 07 (future month).
      - Found AND (PYYMM × 100 + SGMPRD) > CURDTE → error 03 (not yet released).
6. **Teacher validation:**
   a. MTCHR# = 0 → error 04.
   b. STCMST chain on MTCHR# → error 05 if not found.
   c. Call **SST508** → TCHNAX (teacher full name) → MTCHNM.
   d. Call **SGM527** for INNUMB + teacher base school (STCSTR) → set indicator 61 (all-school authority).
7. **Accumulate YMS amounts** (BEGSR YMS):
   - SETLL STCLPRL3 by MTCHR# + PYYMM; READE loop:
     - If *IN61 = '0': call SGM527 for INNUMB + STRNUM; skip if not authorised.
     - COLAMT += STCCOA; if SCLNUM ≠ 0 AND STCTYP = 'C' → COMAMT += STCAPA; else ADJAMT += STCAPA.
     - If STCPRF = 'C' → PDAMT += STCAPA.
8. **Accumulate Franchise amounts** (BEGSR CRH):
   - SETLL SFLPRDL7 by MTCHR# + PYYMM; READE loop:
     - Skip if SFLSTS ≠ 'P'.
     - If *IN61 = '0': SFRUAL chain by INNUMB + SFLLID; skip if not found.
     - FRCAMT += SFLPCM; FRTAMT += SFLPTT.
     - If SFLPRF = 'C' → PDAMT += SFLPCM.
9. **Existence check:** if COMAMT = 0 AND FRCAMT = 0 AND ADJAMT = 0 → error 06.
10. **Report dispatch:**
    - COMAMT ≠ 0 → call **STC679JQ** (PYYMMC, TNUMC); call **STC680JQ** (PYYMMC, TNUMC).
    - ADJAMT ≠ 0 → call **STC821** (PYYMM, MTCHR#, WTYP1–WTYP10, WTYPM):
      - WTYPM = 'Y' → call **STC799CL**
      - WTYP1 = 'Y' → call **STC819CL**
      - WTYP2 = 'Y' → call **STC820CL**
      - WTYP3 = 'Y' → call **SXM689CL**
      - WTYP4 = 'Y' → call **STC903**
      - WTYP5 = 'Y' → call **STC890C2**
      - WTYP6 = 'Y' → call **SST223**
      - WTYP7 = 'Y' → call **SXM717**
    - FRCAMT ≠ 0 → call **SFC704CL** (school range 1–999, PYYMM, MTCHR#).
11. Exit (LR on).

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name |
| STCMST | Input (chain) | MTCHR# | Teacher Master — existence check, name, base school |
| STCLPRL3 | Input (read) | MTCHR#+PYYMM | YMS payroll detail — accumulate amounts |
| SFLPRDL7 | Input (read) | MTCHR#+PYYMM | Franchise payroll detail — accumulate amounts |
| SFRUAL | Input (chain) | INNUMB+SFLLID | Franchise user access — authority check |
| SGMTRD | Input (chain) | PYYMM | Transaction date — processing date for Yr/Mth |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC828CL | School authority check (level 1) |
| STC828 | STC828CL | Interactive prompt and dispatch |
| STC501 | STC828 | Teacher search |
| SST508 | STC828 | Retrieve teacher full name |
| SGM527 | STC828 | Per-school authority check |
| STC821 | STC828 | Classify adjustment types |
| STC679JQ | STC828 | Print commission detail |
| STC680JQ | STC828 | Print payroll additional detail |
| STC799CL | STC828 | Print mixed adjustment |
| STC819CL | STC828 | Print adjustment type 1 |
| STC820CL | STC828 | Print adjustment type 2 |
| SXM689CL | STC828 | Print adjustment type 3 |
| STC903 | STC828 | Print adjustment type 4 |
| STC890C2 | STC828 | Print adjustment type 5 |
| SST223 | STC828 | Print adjustment type 6 |
| SXM717 | STC828 | Print adjustment type 7 |
| SFC704CL | STC828 | Print Franchise payroll |
| DAT508 | STC828 | Retrieve system date |
| DAT507 | STC828 | Date conversion |
| SGM525 | STC828 | Date validity |
| DAT506 | STC828 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Payroll Yr/Mth must not be blank. |
| 02 | Payroll Yr/Mth must be in YYYYMM format. |
| 03 | Payroll Yr/Mth not process yet. Not allow to print. |
| 04 | Teacher# must not be blank. |
| 05 | Teacher does not exist, please check. |
| 06 | No payment rec for the payroll yr/month. |
| 07 | Payroll Yr/Mth > Current Yr/Mth. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-828-001 | SGM580 level-1 authority is mandatory. |
| BR-828-002 | Per-school access via SGM527 for teacher's base school sets the authority flag. |
| BR-828-003 | YMS records from schools the user is not authorised for are skipped. |
| BR-828-004 | Franchise records with Licensee IDs not in SFRUAL are skipped. |
| BR-828-010 | Payroll Yr/Mth must not be blank. |
| BR-828-011 | Payroll Yr/Mth must be a valid calendar month. |
| BR-828-012 | If SGMTRD exists, processing date must be reached before viewing. |
| BR-828-013 | If SGMTRD absent, Yr/Mth must not be future. |
| BR-828-020 | Teacher# must not be blank. |
| BR-828-021 | Teacher# must exist in STCMST. |
| BR-828-022 | Teacher name is retrieved via SST508. |
| BR-828-030 | Zero COMAMT + FRCAMT + ADJAMT blocks report generation. |
| BR-828-040–044 | YMS accumulation logic (COLAMT, COMAMT, ADJAMT, PDAMT). |
| BR-828-050–053 | Franchise accumulation logic (FRCAMT, FRTAMT, PDAMT). |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC828CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Payroll Yr/Mth\nand Teacher# prompt]
    C -- F1 --> Z
    C -- F2 --> D[STC501 Teacher Search]
    D --> C
    C -- F7 --> E{Yr/Mth Valid?}
    E -- Error --> C
    E -- OK --> F{SGMTRD Check\nProcessing Date}
    F -- Error --> C
    F -- OK --> G{Teacher# Valid?\nSTCMST check}
    G -- Error --> C
    G -- OK --> H[Accumulate YMS\nSTCLPRL3]
    H --> I[Accumulate Franchise\nSFLPRDL7]
    I --> J{Any Amounts?}
    J -- None --> C
    J -- Found --> K{COMAMT > 0}
    K -- Yes --> L[STC679JQ + STC680JQ]
    K --> M{ADJAMT > 0}
    M -- Yes --> N[STC821 → Type Programs]
    M --> O{FRCAMT > 0}
    O -- Yes --> P[SFC704CL]
    L --> M
    N --> O
    P --> Z
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal MTCHR# PK "Teacher Number"
        char STFNAM "First Name"
        char STLNAM "Last Name"
        decimal STCSTR "Base School"
    }
    PayrollRunDetailL3_STCLPRL3 {
        decimal MTCHR# PK "Teacher#"
        decimal PYYMM PK "Payroll Yr/Mth"
        char STCTYP "Type"
        decimal STCAPA "Amount"
        char STCPRF "Process Flag"
    }
    FranchisePayrollL7_SFLPRDL7 {
        decimal MTCHR# PK "Teacher#"
        decimal PYYMM PK "Payroll Yr/Mth"
        decimal SFLPCM "Commission"
        char SFLPRF "Process Flag"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User#"
        char SFLLID PK "Franchise ID"
    }
    TransactionDate_SGMTRD {
        decimal PYYMM PK "Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "MTCHR#"
    TeacherMaster_STCMST ||--|{ FranchisePayrollL7_SFLPRDL7 : "MTCHR#"
    FranchisePayrollL7_SFLPRDL7 }|--|| FranchiseUserAccess_SFRUAL : "SFLLID"
    TransactionDate_SGMTRD ||--o{ PayrollRunDetailL3_STCLPRL3 : "PYYMM"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC828CL
    STC828CL --> SGM580
    STC828CL --> STC828[STC828 RPG]
    STC828 --> STC501
    STC828 --> SST508
    STC828 --> SGM527
    STC828 --> STC821
    STC828 --> STC679JQ
    STC828 --> STC680JQ
    STC828 --> STC799CL
    STC828 --> STC819CL
    STC828 --> STC820CL
    STC828 --> SXM689CL
    STC828 --> STC903
    STC828 --> STC890C2
    STC828 --> SST223
    STC828 --> SXM717
    STC828 --> SFC704CL
    STC828 --> DAT508
    STC828 --> DAT507
    STC828 --> SGM525
    STC828 --> DAT506
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    subgraph Controller
        CL[STC828CL]
    end
    subgraph Interactive
        RPG[STC828 RPG]
        DSPF[STC828FM\nSCRN1]
    end
    subgraph SubReports
        S679[STC679JQ]
        S680[STC680JQ]
        S821[STC821 Classifier]
        S799[STC799CL]
        S819[STC819CL]
        S820[STC820CL]
        SX689[SXM689CL]
        S903[STC903]
        S890[STC890C2]
        S223[SST223]
        SX717[SXM717]
        SFC704[SFC704CL]
    end
    subgraph DB_Files
        STCMST
        STCLPRL3
        SFLPRDL7
        SFRUAL
        SGMTRD
        MENUCTL
    end
    CL --> RPG
    RPG --> DSPF
    RPG --> SubReports
    RPG --> DB_Files
```

---

## Appendix E — User Stories

### US-828-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced, **so that** only authorised staff can view teacher payroll details.

### US-828-002 — Enter Payroll Year/Month
**As a** School Payroll Administrator, **I want** to enter a valid payroll Yr/Mth, **so that** I see the correct period.  
AC1: Blank → error 01. AC2: Invalid format → error 02. AC3: Future → error 07. AC4: Not yet released → error 03.

### US-828-003 — Enter or Search Teacher Number
**As a** School Payroll Administrator, **I want** to enter or search a teacher number, **so that** I retrieve the right teacher's data.  
AC1: Blank → error 04. AC2: Not in STCMST → error 05. AC3: F2 → STC501 search. AC4: Teacher name displayed.

### US-828-004 — Payment Existence Check
**As a** School Payroll Administrator, **I want** to be warned if no payment data exists, **so that** I know the teacher has no payroll this month.  
AC1: All amounts zero → error 06.

### US-828-005 — Generate Teacher Payroll Detail Reports
**As a** School Payroll Administrator, **I want** all relevant reports generated automatically based on payment types, **so that** I see the full payroll picture.  
AC1: COMAMT > 0 → STC679JQ + STC680JQ. AC2: ADJAMT > 0 → STC821 + type programs. AC3: FRCAMT > 0 → SFC704CL.
