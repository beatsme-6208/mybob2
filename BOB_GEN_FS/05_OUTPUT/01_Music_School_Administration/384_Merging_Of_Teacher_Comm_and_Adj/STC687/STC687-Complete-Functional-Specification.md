# Functional Specification — STC687 Merging Of Teacher Comm and Adjustment

**Document Version:** 1.0  
**Program:** STC687 / STC687CL  
**Menu S No:** 384  
**Module Title:** Merging Of Teacher Comm and Adjustment  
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
9. Special Bypass Conditions  
10. Appendix A — Process Flow Diagram  
11. Appendix B — Entity Relationship Diagram  
12. Appendix C — Call Hierarchy  
13. Appendix D — Component Graph  
14. Appendix E — User Stories

---

## 1. Overview

STC687 is an HRD-only module that merges teacher commission and adjustment records for a specified payroll year/month into a consolidated payroll file. The module appears as a three-step pipeline:

1. **STC854** — Teacher Pay Status Enquiry (pre-step review)
2. **STC857** — View Teacher Referral Commission Before Payment (pre-step review)
3. **STC687** — Merge confirmation and batch job submission

After the user confirms the Payment Yr/Mth and all pre-conditions are satisfied, the system submits **STC553JQ** to the batch job queue to perform the actual merge.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC687CL | CL Program | Controller: performs auth check, calls STC854 → STC857 → STC687, then submits STC553JQ |
| STC687 | RPG Program | Interactive merge confirmation: HRD check, payroll readiness validations, approve-day window enforcement |
| STC687FM | Display File | Two record formats: SCRN1 (HRD warning) and SCRN2 (merge confirmation) |

---

## 3. Screen Specifications

### SCRN1 — HRD User Warning Screen

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC686-1 |
| Purpose | Displayed to non-HRD users to block access |
| Message | "You must be a HRD user to access the program!" |
| Available Key | F1 — Quit |

### SCRN2 — Merge Confirmation Screen

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN2 |
| Screen ID | STC687-2 |
| Title | Merging Of Tchr Comm+Adj (Incl Licensee) |
| Purpose | User enters/confirms Payment Yr/Mth and triggers merge |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Payment Yr/Mth | 6-digit numeric (YYYYMM) | Payroll period to merge; pre-filled with current system Yr/Mth |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return to menu |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 4. Processing Flow

### 4.1 CL Controller (STC687CL)

1. Retrieve user profile via RTVUSRPRF.
2. Call **SGM580** with school code 'SCH', level 1 — authority check.
3. If authority check fails (CANCOD ≠ 'OK'), exit.
4. Call **STC854** (Teacher Pay Status Enquiry) with ADJYM and WSTS.
5. If WSTS = 'KA' (user cancelled), exit.
6. Call **STC857** (Teacher Referral Commission View) with ADJYM and WSTS2.
7. If WSTS2 = 'KA' (user cancelled), exit.
8. Call **STC687** (RPG interactive) with INNBR, KEY1, ADJYM.
9. If KEY1 = 'KA', exit.
10. Retrieve job queue name from **MENU16** option 8228 into JOBQ.
11. Submit **SBMJOB** for STC553JQ with ADJYM as parameter, job name STC553, job queue JOBQ.
12. Call **MSGJOBQ** to display submission message.
13. Exit.

### 4.2 RPG Interactive (STC687)

1. Open MENUCTL, chain key 1 for school name, close.
2. Call **DAT508** to retrieve system date with century (SCDATE).
3. Call **DAT507** to convert SCDATE from DMY to YMD → derive CURYM (YYYYMM).
4. Chain HRDUSR using INNBR (user internal number).
5. If user not found in HRDUSR:
   - Display SCRN1 (HRD warning).
   - Loop; F1 → set KEY1 = 'KA' and exit.
6. If STCLPR for PYYMM has status 'C', set error 10 (already processed) and display SCRN2.
7. Display SCRN2; accept Cmd 01 (exit) or Cmd 07 (validate).
8. **Validation sequence:**
   a. PYYMM not zero → else error 01.
   b. Date format valid via SGM525 → else error 06.
   c. Date range valid via DAT506 → else error.
   d. STCLPR status 'C' re-check → else error 10.
   e. SGMTRD chain on YYYYMM → retrieve PDAY; not found → error 04.
   f. Current day > PDAY → else error 11.
   g. OPTIONS key 8439 → WDY; zero → error 12.
   h. WAPPD = PDAY + WDY − 1; ≥ 27 → error 13.
   i. Current day > WAPPD → else error 14 with due day.
   j. STCPRHL1 key PYYMM → existence check → error 02 if missing.
   k. STCPRHL1 scan for status 'A' → error 03 if none approved.
   l. STCLPR key PYYMM → existence check → error 07 if missing.
   m. SFLPRD key PYYMM → existence check → error 08 if missing.
   n. STCLPR scan for SCLNUM = 0 → error 09 if found.
9. All validations pass → set KEY1 = 'KG'; return to CL for batch submission.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | School menu control — provides centre name |
| HRDUSR | Input (chain) | INNUMB | HRD User table — gate for access |
| STCPRHL1 | Input (chain/read) | PYYMM | Teacher Payroll Header — checked for existence and approved status |
| STCLPR | Input (read/chain) | PYYMM | YMS Teacher Payroll run file — checked for existence and completion status |
| SFLPRD | Input (chain) | PYYMM | Licensee Payroll record — existence check |
| SGMTRD | Input (chain) | YYYYMM | SGM Transaction Date — provides PDAY |
| OPTIONS | Input (chain) | 8439 | System options — provides approval window days |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC687CL | School authority check (level 1) |
| STC854 | STC687CL | Teacher Pay Status Enquiry (pre-step) |
| STC857 | STC687CL | Teacher Referral Commission View (pre-step) |
| MENU16 | STC687CL | Retrieve system option (8228 = job queue name) |
| STC553JQ | STC687CL (SBMJOB) | Batch merge job |
| MSGJOBQ | STC687CL | Display job queue submission message |
| DAT508 | STC687 | Retrieve current date with century |
| DAT507 | STC687 | Date format conversion (DMY↔YMD) |
| SGM525 | STC687 | Date validity check |
| DAT506 | STC687 | Date range validity check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Payment Yr/Mth must not be blank! |
| 02 | Payment Yr/Mth has no records, please check! |
| 03 | Records have either been merged or not been approved! |
| 04 | Tchr Payroll Processing Date not found, check with EDU! |
| 06 | Year/Month not in correct format! |
| 07 | YMS Teacher Payroll not process yet, please check! -STCLPR |
| 08 | Licensee Payroll not process yet, please check w EDUCATION! |
| 09 | Payroll Processing is over, please check! |
| 10 | Payroll YM already processed. Not allow to process again. |
| 11 | Teacher commission pay for this month not process yet. |
| 12 | No of days allowed to approve tchr commission pay not found. |
| 13 | Error in setting no of days for teacher pay approve due day. |
| 14 | Not allow to merge. This month approve due day is {day}. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-687-001 | Only HRD users (registered in HRDUSR) may access the merge screen. |
| BR-687-002 | Standard school-level authority SGM580 (level 1) is enforced. |
| BR-687-010 | Payment Yr/Mth must not be zero/blank. |
| BR-687-011 | Entered Yr/Mth must pass date format and range validation. |
| BR-687-012 | STCPRHL1 record must exist for the specified Yr/Mth. |
| BR-687-013 | At least one STCPRHL1 batch must have status Approved ('A'). |
| BR-687-014 | STCLPR must have a record for the Yr/Mth (YMS payroll exists). |
| BR-687-015 | SFLPRD must have a record for the Yr/Mth (Licensee payroll exists). |
| BR-687-016 | No STCLPR records with SCLNUM=0 (outstanding adjustments) may remain. |
| BR-687-017 | If STCLPR already has status 'C' for the Yr/Mth, re-processing is blocked. |
| BR-687-020 | PDAY is retrieved from SGMTRD for the current month; must be found. |
| BR-687-021 | Current system day must be after PDAY. |
| BR-687-022 | Approval window days retrieved from OPTIONS key 8439; must not be zero. |
| BR-687-023 | Approve-due-day (PDAY + days − 1) must be before the 27th of the month. |
| BR-687-024 | Current day must be after the approve-due-day. |
| BR-687-030 | STC854 is called before the merge screen; cancellation aborts the process. |
| BR-687-031 | STC857 is called after STC854; cancellation aborts the process. |
| BR-687-040 | Merge runs as batch job STC553JQ submitted to job queue from option 8228. |
| BR-687-041 | MSGJOBQ displays the submission confirmation to the user. |
| BR-687-050 | STCPRHL1 / SFLPRD checks are bypassed for Yr/Mth 202005 and 202006. |
| BR-687-051 | STCLPR YMS check is bypassed for Yr/Mth 202004. |

---

## 9. Special Bypass Conditions

| Condition | Detail |
|-----------|--------|
| 202005 and 202006 | STCPRHL1 existence check and SFLPRD licensee check are skipped (COVID-19 period hardcoded bypass). |
| 202004 | STCLPR YMS check is skipped. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC687CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Call STC854\nPay Status Enquiry]
    C -- Cancel KA --> Z
    C -- OK --> D[Call STC857\nReferral Commission View]
    D -- Cancel KA --> Z
    D -- OK --> E{HRD User Check\nHRDUSR chain}
    E -- Not HRD --> F[SCRN1 Warning\nF1 to quit]
    F --> Z
    E -- Is HRD --> G[SCRN2 Merge Screen\nPayment Yr/Mth entry]
    G -- F1 Cancel --> Z
    G -- F7 Accept --> H{Blank / Date\nValidations}
    H -- Error --> G
    H -- OK --> I{PDAY & Approve-Day\nWindow Checks}
    I -- Error --> G
    I -- OK --> J{STCPRHL1 Approved?\nSTCLPR exists?\nSFLPRD exists?\nSTCLPR adj=0?}
    J -- Error --> G
    J -- Pass --> K[Submit STC553JQ\nSBMJOB to JOBQ 8228]
    K --> L[MSGJOBQ Display Message]
    L --> Z
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunHeader_STCPRHL1 {
        decimal PYYMM PK "Payroll Yr/Mth"
        char STPSTS "Status (A=Approved)"
    }
    PayrollRunDetail_STCLPR {
        decimal PYYMM PK "Payroll Yr/Mth"
        decimal SCLNUM "Class Number (0=adj)"
        char STCPRF "Process Flag (C=Completed)"
    }
    LicenseePayroll_SFLPRD {
        decimal PYYMM PK "Payroll Yr/Mth"
    }
    TransactionDate_SGMTRD {
        decimal YYYYMM PK "System Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    HRDUser_HRDUSR {
        char INNUMB PK "User Internal Number"
    }
    SystemOptions_OPTIONS {
        decimal OPTKEY PK "Option Key"
        decimal CTLQNV "Numeric Value (days)"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }
    PayrollRunHeader_STCPRHL1 ||--|{ PayrollRunDetail_STCLPR : "same PYYMM"
    PayrollRunDetail_STCLPR ||--o| LicenseePayroll_SFLPRD : "same PYYMM"
    TransactionDate_SGMTRD ||--o{ PayrollRunHeader_STCPRHL1 : "PDAY source"
    SystemOptions_OPTIONS ||--o{ TransactionDate_SGMTRD : "key 8439 -> days"
    HRDUser_HRDUSR ||--o{ PayrollRunDetail_STCLPR : "access gate"
    MenuControl_MENUCTL ||--o{ PayrollRunDetail_STCLPR : "screen header"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU[Menu] --> STC687CL
    STC687CL --> SGM580
    STC687CL --> STC854
    STC687CL --> STC857
    STC687CL --> STC687[STC687 RPG]
    STC687 --> DAT508
    STC687 --> DAT507
    STC687 --> SGM525
    STC687 --> DAT506
    STC687CL --> MENU16
    STC687CL --> SBMJOB_STC553JQ[SBMJOB: STC553JQ]
    STC687CL --> MSGJOBQ
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    subgraph Controller
        CL[STC687CL]
    end
    subgraph Interactive
        RPG[STC687 RPG]
        DSPF[STC687FM DSPF\nSCRN1 / SCRN2]
    end
    subgraph Pre-Steps
        S854[STC854]
        S857[STC857]
    end
    subgraph Batch
        S553JQ[STC553JQ]
    end
    subgraph Utilities
        SGM580
        MENU16
        MSGJOBQ
        DAT508
        DAT507
        SGM525
        DAT506
    end
    subgraph DB_Files
        MENUCTL
        HRDUSR
        STCPRHL1
        STCLPR
        SFLPRD
        SGMTRD
        OPTIONS
    end
    CL --> RPG
    RPG --> DSPF
    CL --> Pre-Steps
    CL --> Batch
    CL --> Utilities
    RPG --> DB_Files
```

---

## Appendix E — User Stories

### US-687-001 — Access Control: HRD User Verification

**As an** HRD Payroll Administrator,  
**I want** the system to verify that I am an authorised HRD user before showing me the merge screen,  
**So that** only designated HRD personnel can initiate the payroll merge process.

**Acceptance Criteria:**
- AC1: Non-HRD users see SCRN1 warning and can only press F1 to quit.
- AC2: HRD users proceed to STC854 before the merge screen is shown.
- AC3: SGM580 authority check is enforced first; failure exits without displaying any screen.

---

### US-687-002 — Pre-Step: Review Teacher Pay Status Before Merging

**As an** HRD Payroll Administrator,  
**I want** to review teacher pay status and referral commission before confirming the merge,  
**So that** I can verify payroll completeness before initiating the merge.

**Acceptance Criteria:**
- AC1: STC854 is presented automatically before the merge screen.
- AC2: Cancelling from STC854 aborts the entire process.
- AC3: STC857 is presented after STC854.
- AC4: Cancelling from STC857 aborts the entire process.

---

### US-687-003 — Enter Payment Year/Month

**As an** HRD Payroll Administrator,  
**I want** to enter or confirm the Payment Year/Month for the merge,  
**So that** only the correct payroll period is merged.

**Acceptance Criteria:**
- AC1: SCRN2 is pre-filled with the current system Yr/Mth.
- AC2: Blank entry triggers error 01.
- AC3: Invalid calendar format triggers error 06.
- AC4: F1 at any time cancels without merging.

---

### US-687-004 — Payroll Readiness Validation

**As an** HRD Payroll Administrator,  
**I want** the system to confirm all payroll components are ready,  
**So that** an incomplete or unapproved payroll cannot be accidentally merged.

**Acceptance Criteria:**
- AC1–AC6: (see Business Rules BR-687-012 to BR-687-017)

---

### US-687-005 — Approve-Day Window Enforcement

**As an** HRD Payroll Administrator,  
**I want** the system to enforce the teacher commission approval window,  
**So that** the merge is only allowed within the permitted time frame.

**Acceptance Criteria:**
- AC1–AC5: (see Business Rules BR-687-020 to BR-687-024)

---

### US-687-006 — Submit Merge Batch Job

**As an** HRD Payroll Administrator,  
**I want** to confirm the merge with Cmd 07 and have the job submitted to the batch queue,  
**So that** the payroll merge runs in the background.

**Acceptance Criteria:**
- AC1: Cmd 07 submits STC553JQ to the JOBQ from option 8228.
- AC2: Job submitted under name STC553 with ADJYM parameter.
- AC3: MSGJOBQ displays submission confirmation.
- AC4: System returns to menu after acknowledgement.
