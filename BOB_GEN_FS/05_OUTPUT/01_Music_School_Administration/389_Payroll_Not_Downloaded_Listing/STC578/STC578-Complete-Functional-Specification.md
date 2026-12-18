# Functional Specification — STC578 Payroll Not Downloaded Listing

**Document Version:** 1.0  
**Program:** STC578 / STC578CL  
**Menu S No:** 389  
**Module Title:** Payroll Not Downloaded Listing  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC578 is a simple print-prompt module that generates the Teacher Payroll Not Downloaded Listing for a specified payroll year/month. The user enters the payroll period and presses Cmd 07 to submit the batch report job STC577.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC578CL | CL Program | Controller: SGM580 auth check, calls STC578, submits STC577 |
| STC578 | RPG Program | Interactive prompt: validates Payroll YYYYMM |
| STC578FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Not Downloaded Listing

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC578 |
| Title | Teacher Payroll Not Downloaded Listing |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Payroll YYYYMM | 6-digit numeric | Payroll period for the report |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — submit batch job |

---

## 4. Processing Flow

### 4.1 CL Controller (STC578CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → authority check; exit on failure.
3. Call **STC578** with PYYMM and KEY1.
4. If KEY1 = 'KA', exit.
5. Retrieve job queue from **MENU16** option 8228 → JOBQ.
6. Convert PYYMM to char (PYYMMC).
7. Submit **STC577** (PYYMMC) with job name STC577 to JOBQ.
8. Call **MSGJOBQ** for 'STC577'.
9. Exit.

### 4.2 RPG Interactive (STC578)

1. Open MENUCTL, chain key 1 → school name, close.
2. Call **DATE10** → SYSDAT; **DAT507** → CURDTE (YMD) → CURYM (YYYYMM).
3. Display SCRN1; loop:
   - F1 (KA) → set XCMDKY = 'KA', exit.
   - F7 (KG) → validations.
4. **Validation:**
   a. PYYMM > CURYM → error 01 (future month).
   b. PYYMM = 0 → error 03 (blank).
   c. Date format via SGM525 → error 02.
   d. Date range via DAT506 → error.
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
| SGM580 | STC578CL | Authority check |
| MENU16 | STC578CL | Retrieve job queue (option 8228) |
| STC577 | STC578CL (SBMJOB) | Batch report — Payroll Not Downloaded |
| MSGJOBQ | STC578CL | Job queue message |
| DATE10 | STC578 | System date with century |
| DAT507 | STC578 | Date conversion |
| SGM525 | STC578 | Date validity |
| DAT506 | STC578 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Payroll YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Payroll YYYYMM cannot be blank! |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-578-001 | SGM580 level-1 authority is mandatory. |
| BR-578-010 | Payroll YYYYMM must not be blank. |
| BR-578-011 | Payroll YYYYMM must be a valid calendar month. |
| BR-578-012 | Payroll YYYYMM must not be a future month. |
| BR-578-020 | Batch program STC577 is submitted to JOBQ from option 8228. |
| BR-578-022 | MSGJOBQ called after submission. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC578CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Payroll Not Downloaded\nListing prompt]
    C -- F1 --> Z
    C -- F7 --> D{Payroll YYYYMM Valid?}
    D -- Error --> C
    D -- OK --> E[Submit STC577 to Batch]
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
    STC577_BatchJob {
        char PYYMMC PK "Payroll Yr/Mth"
    }
    MenuControl_MENUCTL ||--o{ STC577_BatchJob : "header source"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC578CL
    STC578CL --> SGM580
    STC578CL --> STC578[STC578 RPG]
    STC578 --> DATE10
    STC578 --> DAT507
    STC578 --> SGM525
    STC578 --> DAT506
    STC578CL --> MENU16
    STC578CL --> SBMJOB_STC577[SBMJOB: STC577]
    STC578CL --> MSGJOBQ
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC578CL] --> RPG[STC578 RPG]
    RPG --> DSPF[STC578FM SCRN1]
    CL --> STC577_Batch[STC577 Batch]
    CL --> MENU16
    CL --> MSGJOBQ
    RPG --> MENUCTL
```

---

## Appendix E — User Stories

### US-578-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced, **so that** only authorised staff can generate this listing.

### US-578-002 — Enter Payroll Year/Month
**As a** School Payroll Administrator, **I want** a valid payroll Yr/Mth, **so that** the correct period is listed.  
AC1: Blank → error 03. AC2: Invalid → error 02. AC3: Future → error 01.

### US-578-003 — Submit Print Job to Batch
**As a** School Payroll Administrator, **I want** to press Cmd 07 and queue STC577, **so that** the report runs in the background.
