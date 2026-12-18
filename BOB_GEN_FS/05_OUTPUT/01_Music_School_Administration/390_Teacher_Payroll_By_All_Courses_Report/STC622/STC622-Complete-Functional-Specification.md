# Functional Specification — STC622 Teacher Payroll Report By All Courses

**Document Version:** 1.0  
**Program:** STC622 / STC622CL  
**Menu S No:** 390  
**Module Title:** Teacher Payroll by All Courses Report  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC622 is a simple print-prompt module that generates the Teacher Payroll Report By All Courses for a specified payroll year/month. The user enters the payroll period and presses Cmd 07 to submit the batch job STC622JQ.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC622CL | CL Program | Controller: SGM580 auth check, calls STC622, submits STC622JQ |
| STC622 | RPG Program | Interactive prompt: validates Teacher Payroll YYYYMM |
| STC622FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Report By All Courses

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC622 |
| Title | Teacher Payroll Report By All Courses |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Teacher Payroll YYYYMM | 6-digit numeric | Payroll period for the report |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — submit batch job |

---

## 4. Processing Flow

### 4.1 CL Controller (STC622CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → authority check; exit on failure.
3. Call **STC622** with PYYMM and KEY1.
4. If KEY1 = 'KA', exit.
5. Retrieve job queue from **MENU16** option 8228 → JOBQ.
6. Convert PYYMM to char (PYYMMC).
7. Submit **STC622JQ** (PYYMMC) with job name STC622JQ to JOBQ.
8. Call **MSGJOBQ** for 'STC622JQ'.
9. Exit.

### 4.2 RPG Interactive (STC622)

1. Open MENUCTL, chain key 1 → school name, close.
2. Call **DAT508** → SCDATE; **DAT507** → CURDTE (YMD) → CURYM (YYYYMM).
3. Display SCRN1; loop:
   - F1 (KA) → set XCMDKY = 'KA', exit.
   - F7 (KG) → validations.
4. **Validation:**
   a. PYYMM = 0 → error 02 (blank).
   b. Date format via SGM525 → error 03.
   c. Date range via DAT506 → error.
   d. PYYMM > CURYM → error 01 (future month).
5. All pass → set XCMDKY = 'KG'; return to CL.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC622CL | Authority check |
| MENU16 | STC622CL | Retrieve job queue (option 8228) |
| STC622JQ | STC622CL (SBMJOB) | Batch report — Teacher Payroll By All Courses |
| MSGJOBQ | STC622CL | Job queue message |
| DAT508 | STC622 | System date with century |
| DAT507 | STC622 | Date conversion |
| SGM525 | STC622 | Date validity |
| DAT506 | STC622 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Teacher Payroll YYYYMM not allow for future month! |
| 02 | Teacher Payroll YYYYMM must not be blank! |
| 03 | Year/Month must be in YYYYMM format. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-622-001 | SGM580 level-1 authority is mandatory. |
| BR-622-010 | Teacher Payroll YYYYMM must not be blank. |
| BR-622-011 | Teacher Payroll YYYYMM must be a valid calendar month. |
| BR-622-012 | Teacher Payroll YYYYMM must not be a future month. |
| BR-622-020 | Batch program STC622JQ is submitted to JOBQ from option 8228. |
| BR-622-022 | MSGJOBQ called after submission. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC622CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Teacher Payroll\nReport By All Courses prompt]
    C -- F1 --> Z
    C -- F7 --> D{Payroll YYYYMM Valid?}
    D -- Error --> C
    D -- OK --> E[Submit STC622JQ to Batch]
    E --> F[MSGJOBQ]
    F --> Z
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }
    STC622JQ_BatchJob {
        char PYYMMC PK "Payroll Yr/Mth"
    }
    MenuControl_MENUCTL ||--o{ STC622JQ_BatchJob : "header source"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC622CL
    STC622CL --> SGM580
    STC622CL --> STC622[STC622 RPG]
    STC622 --> DAT508
    STC622 --> DAT507
    STC622 --> SGM525
    STC622 --> DAT506
    STC622CL --> MENU16
    STC622CL --> SBMJOB_STC622JQ[SBMJOB: STC622JQ]
    STC622CL --> MSGJOBQ
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC622CL] --> RPG[STC622 RPG]
    RPG --> DSPF[STC622FM SCRN1]
    CL --> STC622JQ_Batch[STC622JQ Batch]
    CL --> MENU16
    CL --> MSGJOBQ
    RPG --> MENUCTL
```

---

## Appendix E — User Stories

### US-622-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced, **so that** only authorised staff can generate this report.

### US-622-002 — Enter Payroll Year/Month
**As a** School Payroll Administrator, **I want** a valid payroll Yr/Mth, **so that** the report covers the correct period.  
AC1: Blank → error 02. AC2: Invalid → error 03. AC3: Future → error 01.

### US-622-003 — Submit Print Job to Batch
**As a** School Payroll Administrator, **I want** to press Cmd 07 and queue STC622JQ, **so that** the report runs in the background.
