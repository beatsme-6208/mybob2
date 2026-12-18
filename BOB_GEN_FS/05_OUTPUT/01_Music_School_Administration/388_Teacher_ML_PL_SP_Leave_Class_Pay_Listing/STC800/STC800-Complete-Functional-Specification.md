# Functional Specification — STC800 Teacher ML/PL/SP Leave Class Pay Listing

**Document Version:** 1.0  
**Program:** STC800 / STC800CL  
**Menu S No:** 388  
**Module Title:** Teacher ML/PL/SP Leave Class Pay Listing  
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

STC800 is a print-prompt module that generates the Teacher Maternity Leave / Paternity Leave / Study/Sabbatical Leave Class Pay Listing for a specified payroll year/month. The user may optionally provide a scheduled run date and time, allowing the batch job (STC799JQ) to run at off-peak hours.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC800CL | CL Program | Controller: SGM580 auth check, calls STC800, submits STC799JQ (immediate or scheduled) |
| STC800 | RPG Program | Interactive prompt: validates Yr/Mth and optional schedule date/time |
| STC800FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher ML/PL/SP Leave Class Pay List

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC800 |
| Title | Teacher ML/PL/SP Leave Class Pay List |
| Purpose | User enters Payroll YYYYMM and optionally a scheduled run date/time |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Payroll YYYYMM | 6-digit numeric | Payroll period for the report |
| Run at Date (WWRUND) | 8-digit numeric (DDMMYYYY) | Optional scheduled date; blank = immediate |
| Run at Time (WRUNTM) | 6-digit numeric (HHMMSS) | Optional scheduled time; required if Run at Date is provided |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 4. Processing Flow

### 4.1 CL Controller (STC800CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → authority check; exit on failure.
3. Call **STC800** with PYYMM and KEY1.
4. If KEY1 = 'KA', exit.
5. Retrieve job queue from **MENU16** option 8228 → RUNQ.
6. Convert PYYMM to char (PYYMMC).
7. If XRUNDT = 0 (no schedule): submit **STC799JQ** (PYYMMC) immediately; job name STC799.
8. If XRUNDT ≠ 0: submit **STC799JQ** (PYYMMC) with SCDDATE=XSCHDT, SCDTIME=XSCHTM.
9. Call **MSGJOBQ** for 'STC799'.
10. Exit.

### 4.2 RPG Interactive (STC800)

1. Open MENUCTL, chain key 1 → school name, close.
2. Call **DATGET** → system date QDATE; **DATCHG** → XDATE (YMD) + XCENT (century).
3. Call **DATE10** → SYSDAT (with century); **DAT507** → CURDTE (YMD) and CURYM (YYYYMM).
4. Display SCRN1; loop:
   - F1 (KA) → set XCMDKY = 'KA', exit.
   - F7 (KG) → validations.
5. **Payroll Yr/Mth validation:**
   a. PYYMM > CURYM → error 01 (future month).
   b. PYYMM = 0 → error 03 (blank).
   c. Date format via **SGM525** → error 02.
   d. Date range via **DAT506** → error.
6. **Schedule date/time validation (if WWRUND = 0 AND WRUNTM = 0 → skip to SKIP label):**
   a. WWRUND = 0 but WRUNTM ≠ 0 → error 07 (time without date).
   b. WWRUND ≠ 0: convert via **DAT505** + **IDATE** → error 05 if invalid.
   c. Date range via **DAT506** → error.
   d. SCHCEN < XCENT or (same century, SCHDAT < XDATE) → error 06 (past date).
   e. WRUNTM = 0 → error 07.
   f. WRUNTM out of range or minutes/seconds > 59 → error 08.
   g. If same date as today and WRUNTM < current time → error 08.
7. All pass → set XCMDKY = 'KG'; return to CL.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name for header |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC800CL | School authority check (level 1) |
| MENU16 | STC800CL | Retrieve job queue name (option 8228) |
| STC799JQ | STC800CL (SBMJOB) | Batch report — ML/PL/SP Leave Class Pay Listing |
| MSGJOBQ | STC800CL | Display job queue submission message |
| DATGET | STC800 | Retrieve current system date |
| DATCHG | STC800 | Date format conversion (SYS → YMD) |
| DATE10 | STC800 | Retrieve system date with century (screen date) |
| DAT507 | STC800 | Date conversion (DMY → YMD) |
| DAT505 | STC800 | Convert schedule date DDMMYYYY → system format |
| IDATE | STC800 | Validate schedule date |
| SGM525 | STC800 | Payroll Yr/Mth validity check |
| DAT506 | STC800 | Date range validity check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Payroll YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Payroll YYYYMM cannot be blank! |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-800-001 | SGM580 level-1 authority is mandatory. |
| BR-800-010 | Payroll YYYYMM must not be blank. |
| BR-800-011 | Payroll YYYYMM must be a valid calendar month. |
| BR-800-012 | Payroll YYYYMM must not be a future month. |
| BR-800-020 | Both Run at Date and Run at Time blank = immediate submission. |
| BR-800-021 | Run at Time must be provided when Run at Date is entered. |
| BR-800-022 | Run at Date must be a valid calendar date. |
| BR-800-023 | Run at Date must pass year range check. |
| BR-800-024 | Run at Date must not be before today. |
| BR-800-025 | Run at Time must be a valid HHMMSS with minutes/seconds ≤ 59. |
| BR-800-026 | If same date as today, Run at Time must be in the future. |
| BR-800-030 | Batch job is STC799JQ, submitted to JOBQ from option 8228. |
| BR-800-031 | Scheduled submission uses SCDDATE/SCDTIME parameters. |
| BR-800-034 | MSGJOBQ called after submission. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC800CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 ML/PL/SP Leave\nClass Pay List prompt]
    C -- F1 --> Z
    C -- F7 --> D{Payroll YYYYMM\nValid?}
    D -- Error --> C
    D -- OK --> E{Run Date/Time\nProvided?}
    E -- Both blank --> F[Submit STC799JQ\nImmediate]
    E -- Provided --> G{Run Date/Time\nValidation}
    G -- Error --> C
    G -- OK --> H[Submit STC799JQ\nScheduled]
    F --> I[MSGJOBQ]
    H --> I
    I --> Z
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }
    STC799JQ_BatchReport {
        char PYYMMC PK "Payroll Yr/Mth"
        string SCDDATE "Scheduled Date"
        string SCDTIME "Scheduled Time"
    }
    MenuControl_MENUCTL ||--o{ STC799JQ_BatchReport : "header source"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC800CL
    STC800CL --> SGM580
    STC800CL --> STC800[STC800 RPG]
    STC800 --> DATGET
    STC800 --> DATCHG
    STC800 --> DATE10
    STC800 --> DAT507
    STC800 --> DAT505
    STC800 --> IDATE
    STC800 --> SGM525
    STC800 --> DAT506
    STC800CL --> MENU16
    STC800CL --> SBMJOB_STC799JQ[SBMJOB: STC799JQ]
    STC800CL --> MSGJOBQ
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    subgraph Controller
        CL[STC800CL]
    end
    subgraph Interactive
        RPG[STC800 RPG]
        DSPF[STC800FM\nSCRN1]
    end
    subgraph Batch
        S799JQ[STC799JQ\nML/PL/SP Report]
    end
    subgraph Utilities
        SGM580
        MENU16
        MSGJOBQ
        DATGET
        DATCHG
        DATE10
        DAT507
        DAT505
        IDATE
        SGM525
        DAT506
    end
    subgraph DB_Files
        MENUCTL
    end
    CL --> RPG
    RPG --> DSPF
    CL --> S799JQ
    CL --> Utilities
    RPG --> DB_Files
```

---

## Appendix E — User Stories

### US-800-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced before access, **so that** only authorised users generate this listing.

### US-800-002 — Enter Payroll Year/Month
**As a** School Payroll Administrator, **I want** to enter a valid payroll Yr/Mth, **so that** I print the correct period.  
AC1: Blank → error 03. AC2: Invalid format → error 02. AC3: Future → error 01.

### US-800-003 — Optional Scheduled Run
**As a** School Payroll Administrator, **I want** to schedule the job for a future date/time, **so that** it runs off-peak.  
AC1: Both blank = immediate. AC2: Date without time → error 07. AC3: Invalid date → error 05. AC4: Past date → error 06. AC5: Invalid time → error 08. AC6: Same date, past time → error 08.

### US-800-004 — Submit Batch Print Job
**As a** School Payroll Administrator, **I want** to press Cmd 07 and queue the job, **so that** the report runs in the background.  
AC1: Submits STC799JQ. AC2: Scheduled if date/time provided. AC3: Immediate if blank. AC4: MSGJOBQ confirms.
