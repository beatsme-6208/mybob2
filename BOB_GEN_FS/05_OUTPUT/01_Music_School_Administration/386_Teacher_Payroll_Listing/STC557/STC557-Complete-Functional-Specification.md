# Functional Specification — STC557 Teacher Payroll Listing

**Document Version:** 1.0  
**Program:** STC557 / STC557CL  
**Menu S No:** 386  
**Module Title:** Teacher Payroll Listing  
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

STC557 is a print-prompt module for the Teacher Payroll Listing. The user enters a payroll year/month and optionally selects a school/store (or prints for all authorised schools). The system validates that the HR payroll merge is complete, then submits a batch print job. An optional PDF e-mail feature is available for users with a registered e-mail address.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC557CL | CL Program | Controller: SGM580 auth check, calls STC557, routes to STC541JQ or STC617JQ |
| STC557 | RPG Program | Interactive print prompt: date/school validation, e-mail flag check, merge-complete check |
| STC557FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Listing Printing

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC557 |
| Title | Teacher Payroll Listing Printing |
| Purpose | User enters payroll year/month, selects school/store, optionally enables PDF e-mail |

**Input Fields:**

| Field | Type | Description |
|-------|------|-------------|
| Payroll YYYYMM | 6-digit numeric | Payroll period to print |
| School/Store | 3-digit numeric | School/store number; blank = all authorised schools |
| Additional Feature | 1 char | 'X' = receive PDF e-mail; enterable only when user has e-mail address |

**Output Fields:**

| Field | Description |
|-------|-------------|
| SCHTXT | School name (40 chars) — displayed when school number is selected |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 02 (F2) | Search for Authorised School (calls SGM526) |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 4. Processing Flow

### 4.1 CL Controller (STC557CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 — authority check; exit on failure.
3. Call **STC557** with INNBR, PYYMM, ADDFLG, STR#, KEY1.
4. If KEY1 = 'KA', exit.
5. Retrieve job queue name from **MENU16** option 8228.
6. If STR# = 0 (all schools):
   - Submit **STC541JQ** (PYYMMC, ADDFLG) with job name STC541JQ.
   - Call **MSGJOBQ** for STC541JQ.
7. If STR# ≠ 0 (specific school):
   - Submit **STC617JQ** (PYYMMC, STR#C, ADDFLG) with job name STC617JQ.
   - Call **MSGJOBQ** for STC617JQ.
8. Exit.

### 4.2 RPG Interactive (STC557)

1. Open MENUCTL, chain key 1, close — get school name.
2. Call **DAT508** to retrieve system date (SCDATE); derive CURYM.
3. Call **SGM670** to check if user has e-mail address → set indicator 18 (shows/protects ADD1 field).
4. Call DEFSCH subroutine — read SCHUALL1 by INNUMB to find default school; look up name in TBLSTR.
5. Display SCRN1; loop:
   - F1 (KA) → set XCMDKY = 'KA', exit.
   - F2 (KB) → call **SGM526** with INNUMB to search school; populate STR# and look up TBLSTR.
   - F7 (KG) → proceed to validations.
6. **Validation sequence:**
   a. PYYMM = 0 → error 03.
   b. Date format via SGM525 → error 02 if invalid.
   c. Date range via DAT506 → error if out of range.
   d. PYYMM > CURYM → error 01 (future month).
   e. STCLPR scan for PYYMM status 'C' → error 08 if not found (merge incomplete).
   f. STR# = 0 → set SCHTXT to "All Authorised Schools" (message 06); no school error.
   g. STR# ≠ 0 → call CHKSTR subroutine:
      - TBLSTR chain by STR# → error 07 if not found.
      - SGM527 authority check for INNUMB + STRNUM → error 05 if not authorised.
   h. ADD1 not blank and not 'X' → error 04.
7. All pass → set XCMDKY = 'KG'; return to CL.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name |
| SCHUALL1 | Input (read) | INNUMB | School-user link — default school for user |
| STCLPR | Input (read) | PYYMM | Payroll run file — merge complete check |
| TBLSTR | Input (chain) | STRNUM | School/store name table |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC557CL | School authority check (level 1) |
| MENU16 | STC557CL | Retrieve job queue name (option 8228) |
| STC541JQ | STC557CL (SBMJOB) | Batch print — all schools |
| STC617JQ | STC557CL (SBMJOB) | Batch print — specific school |
| MSGJOBQ | STC557CL | Display job queue message |
| DAT508 | STC557 | Retrieve system date with century |
| DAT507 | STC557 | Date format conversion |
| SGM670 | STC557 | Check user has e-mail address |
| SGM526 | STC557 | School/store search |
| SGM527 | STC557 | School authority check per user |
| SGM525 | STC557 | Date validity check |
| DAT506 | STC557 | Date range validity |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Commission YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Printing Year / Month must not be blank! |
| 04 | Please select by 'X' only. |
| 05 | You are not authorised to access this school. |
| 06 | All Authorised Schools (shown as school text) |
| 07 | School/Store not exist, please check! |
| 08 | HR Payroll process not complete yet. Not allow to print. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-557-001 | SGM580 level-1 authority is mandatory. |
| BR-557-002 | Default school is pre-loaded from SCHUALL1 at entry. |
| BR-557-003 | Specific school entries are verified via SGM527. |
| BR-557-010 | Payroll YYYYMM must not be blank. |
| BR-557-011 | Payroll YYYYMM must be a valid calendar date. |
| BR-557-012 | Payroll YYYYMM must not be a future month. |
| BR-557-013 | STCLPR must have a 'C' status record (HR merge complete) before printing. |
| BR-557-020 | Blank School/Store = all authorised schools. |
| BR-557-021 | Entered school number must exist in TBLSTR. |
| BR-557-022 | User must be authorised for the entered school via SGM527. |
| BR-557-023 | Cmd 02 (F2) invokes SGM526 school search. |
| BR-557-030 | Additional Feature (PDF e-mail) is shown only if user has an e-mail address (SGM670). |
| BR-557-031 | ADD1 must be 'X' or blank; other values trigger error 04. |
| BR-557-040 | Blank school → submit STC541JQ; specific school → submit STC617JQ. |
| BR-557-041 | Job queue retrieved from MENU16 option 8228. |
| BR-557-042 | MSGJOBQ called after submission. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC557CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Load Default School\nSCHUALL1 + TBLSTR]
    C --> D[Check e-mail SGM670\nSet indicator 18]
    D --> E[SCRN1 Teacher Payroll\nListing Printing]
    E -- F1 Cancel --> Z
    E -- F2 School Search --> F[SGM526 Search]
    F --> E
    E -- F7 Accept --> G{PYYMM Valid?\nFuture?\nDate format?}
    G -- Error --> E
    G -- OK --> H{STCLPR HR Merge\nComplete?}
    H -- Incomplete --> E
    H -- Complete --> I{School/Store\nValidation}
    I -- Error --> E
    I -- Blank School --> J[Submit STC541JQ\nAll Schools]
    I -- Specific School --> K[Submit STC617JQ\nOne School]
    J --> L[MSGJOBQ]
    K --> L
    L --> Z
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunDetail_STCLPR {
        decimal PYYMM PK "Payroll Yr/Mth"
        char STCPRF "Process Flag (C=Completed)"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User Internal Number"
        decimal STRNUM "School/Store Number"
        char SCHDFS "Default Flag"
    }
    SchoolStore_TBLSTR {
        decimal STRNUM PK "School Number"
        char STRNAM "School Name"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "Centre Name"
    }
    SchoolUserLink_SCHUALL1 }|--|| SchoolStore_TBLSTR : "STRNUM"
    PayrollRunDetail_STCLPR ||--o{ SchoolUserLink_SCHUALL1 : "PYYMM readiness"
    MenuControl_MENUCTL ||--o{ PayrollRunDetail_STCLPR : "screen header"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU[Menu] --> STC557CL
    STC557CL --> SGM580
    STC557CL --> STC557[STC557 RPG]
    STC557 --> DAT508
    STC557 --> DAT507
    STC557 --> SGM670
    STC557 --> SGM526
    STC557 --> SGM527
    STC557 --> SGM525
    STC557 --> DAT506
    STC557CL --> MENU16
    STC557CL --> SBMJOB_STC541JQ[SBMJOB: STC541JQ]
    STC557CL --> SBMJOB_STC617JQ[SBMJOB: STC617JQ]
    STC557CL --> MSGJOBQ
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    subgraph Controller
        CL[STC557CL]
    end
    subgraph Interactive
        RPG[STC557 RPG]
        DSPF[STC557FM DSPF\nSCRN1]
    end
    subgraph Batch
        S541[STC541JQ All Schools]
        S617[STC617JQ Single School]
    end
    subgraph Utilities
        SGM580
        SGM526
        SGM527
        SGM670
        MENU16
        MSGJOBQ
        DAT508
        DAT507
        SGM525
        DAT506
    end
    subgraph DB_Files
        MENUCTL
        SCHUALL1
        STCLPR
        TBLSTR
    end
    CL --> RPG
    RPG --> DSPF
    CL --> Batch
    CL --> Utilities
    RPG --> DB_Files
```

---

## Appendix E — User Stories

### US-557-001 — Access Control

**As a** School Payroll Administrator, **I want** authority verified before the print prompt, **so that** only authorised staff can generate the listing.  
AC1: SGM580 check; failure exits. AC2: Default school pre-loaded from SCHUALL1.

### US-557-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator, **I want** to enter a valid payroll Yr/Mth, **so that** the correct period's data is printed.  
AC1: Blank → error 03. AC2: Invalid format → error 02. AC3: Future month → error 01. AC4: Merge incomplete → error 08.

### US-557-003 — Select School / Store

**As a** School Payroll Administrator, **I want** to filter by school or print all authorised schools, **so that** I receive the right scope.  
AC1: Blank = all schools. AC2: F2 invokes school search. AC3: Invalid school → error 07. AC4: Unauthorised school → error 05.

### US-557-004 — Optional PDF E-mail Feature

**As a** School Payroll Administrator with e-mail, **I want** the option to receive the listing as a PDF attachment, **so that** I get it electronically.  
AC1: Shown only when SGM670 confirms e-mail. AC2: Protected when no e-mail. AC3: Must be 'X' or blank.

### US-557-005 — Submit Print Job to Batch

**As a** School Payroll Administrator, **I want** to press Cmd 07 and have the job queued in batch, **so that** printing runs in the background.  
AC1: Blank school → STC541JQ. AC2: Specific school → STC617JQ. AC3: MSGJOBQ confirms submission.
