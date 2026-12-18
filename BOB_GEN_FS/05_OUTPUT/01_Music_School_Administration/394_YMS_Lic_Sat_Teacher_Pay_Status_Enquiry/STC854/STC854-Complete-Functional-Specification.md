# Functional Specification — STC854 YMS/Lic/Sat Teacher Pay Status Enquiry

**Document Version:** 1.0  
**Program:** STC854 / STC854CL  
**Menu S No:** 394  
**Module Title:** YMS/Lic/Sat Teacher Pay Status Enquiry  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC854 is a subfile enquiry module that shows pending and approved teacher commission amounts by Licensee and Satellite school for a specified payroll year/month. It is called as a pre-step by STC687CL (before the Teacher Commission Merge) and can also be accessed standalone. If the payroll has already been merged for the month, Cmd 07 is disabled and the user can only return.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC854CL | CL Program | Controller: SGM580 auth check, calls STC854 with WYYMM and WSTS |
| STC854 | RPG Program | Subfile enquiry: merged check, subfile load, detail drill-down, accept/cancel |
| STC854FM | Display File | SCRN2 (SFL) + SCRN1 (SFLCTL) + SCRN3 (footer) |

---

## 3. Screen Specifications

### SCRN1 — Subfile Control (Approve/Cancel Approve Tchr Pay Enquiry)

**Filter field:**

| Field | Description |
|-------|-------------|
| Payment Yr/Mth (WYYMM) | Payroll year/month; pre-filled with current Yr/Mth if passed as 0 |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return — sets WSTS = 'KA' |
| Cmd 07 (F7) | Accept — sets WSTS = 'OK'; available only when records exist and not already merged |
| Roll Up | Load next page |

### SCRN2 — Subfile (Licensee/Satellite Rows)

| Column | Description |
|--------|-------------|
| SEL | 'I' = view details |
| Lic/Sat (YFLLID) | Licensee ID |
| School (YFLSTR) | School number |
| Name (YFLOCD) | Licensee/Satellite full name |
| Short name (YFLOSN) | Short name |
| Pending Amt (YNPAMT) | Amount not yet approved |
| Approved Amt (YAPAMT) | Amount approved |

---

## 4. Processing Flow

### 4.1 CL Controller (STC854CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1, program 'STC849' → auth check; exit on failure.
3. Call **STC854** with WYYMM and WSTS.
4. Exit.

### 4.2 RPG Startup

1. Chain MENUPRF by USERID → INUSR#.
2. Open MENUCTL → school name; close.
3. Call **DAT508** → SCDATE; **DAT507** → WSYS8D (current date YMD).
4. If WYYMM = 0 → pre-fill from WSYS8D ÷ 100.
5. Scan STCLPR for WYYMM: if any record has STCPRF='C', STCTYP='C' or 'M', STCITM='M' → set indicator 61 (already merged) and set error 01.
6. Call NEWOPT subroutine to load subfile.

### 4.3 Main Loop (START TAG)

1. Write SCRN3 (footer); display SCRN1+SCRN2.
2. F1 (KA) → set WSTS = 'KA'; exit.
3. If indicator 61 → show error 01; set WSTS = 'KA'; go to START.
4. Loop through subfile SCRN2 checking selections:
   - 'I' and YFLLID ≠ 0 → call **SFC801** (WYYMM, YFLLID).
   - 'I' and YFLLID = 0 → call **STC852** (WYYMM, YFLSTR).
   - Any other non-blank → clear SEL.
5. Roll Up (03) → call LDSFLE; go to START.
6. F7 (KG) and not indicator 61 and subfile has records → set WSTS = 'OK'; exit.

### 4.4 NEWOPT / LDSFLE

- NEWOPT: resets RRN, clears totals, loads first page via LDSFLE.
- LDSFLE: reads SFLPRDLC (Licensee/Satellite payroll detail) for WYYMM; skips rows with both YNPAMT and YAPAMT = 0; looks up names from SFCSTR/TBLSTX/TBLSTR; writes SCRN2.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control |
| MENUPRF | Input (chain) | USERID | User ID → Internal# |
| STCLPR | Input (read) | WYYMM | Merged check |
| SFLPRDLC | Input (read) | WYYMM | Licensee/Satellite payroll amounts |
| TBLSTR | Input (chain) | STRNUM | School name |
| TBLSTX | Input (chain) | STRNUM | School short name |
| SFCSTR | Input (chain) | SFLLID | Licensee centre name |
| SFRUAL | Input (chain) | INNUMB+SFLLID | Franchise user access |
| STCLPRL4 (via RSTCLPR) | Input | — | Alternate logical for payroll |
| STCREYL3 | Input | — | Used in subroutines for accumulation |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC854CL | Authority check ('STC849') |
| SFC801 | STC854 | Licensee payroll detail view |
| STC852 | STC854 | Satellite payroll detail view |
| DAT508 | STC854 | System date |
| DAT507 | STC854 | Date conversion |

---

## 7. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-854-001 | SGM580 level-1; program name 'STC849'. |
| BR-854-002 | MENUPRF resolves INUSR#. |
| BR-854-010 | STCLPR scan for already-merged status. |
| BR-854-011 | Already merged → Cmd 07 disabled. |
| BR-854-020–023 | Subfile: 12/page; skip zero-amount rows. |
| BR-854-030–032 | 'I' → SFC801 (Licensee) or STC852 (Satellite). |
| BR-854-040–041 | Cmd 07 sets WSTS='OK' only when records+not merged. |
| BR-854-050 | Cmd 01 sets WSTS='KA'. |
| BR-854-060 | WYYMM=0 pre-filled with current Yr/Mth. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[STC854CL: SGM580] --> B[STC854 Startup\nMENUPRF + merged check]
    B -- Merged --> C[Display subfile\nCmd 07 disabled]
    B -- Not Merged --> D[Load subfile SFLPRDLC]
    D --> E[SCRN1+SCRN2 Display]
    C -- F1 --> Z[WSTS=KA Exit]
    E -- F1 --> Z
    E -- I Licensee --> F[SFC801]
    E -- I Satellite --> G[STC852]
    F --> E
    G --> E
    E -- Roll Up --> H[Load next page]
    H --> E
    E -- F7 --> I[WSTS=OK Return]
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunDetail_STCLPR {
        decimal WYYMM PK "Yr/Mth"
        char STCPRF "Flag"
    }
    FranchisePayrollLC_SFLPRDLC {
        decimal WYYMM PK "Yr/Mth"
        decimal YFLLID "Licensee ID"
        decimal YNPAMT "Pending"
        decimal YAPAMT "Approved"
    }
    PayrollRunDetail_STCLPR ||--o{ FranchisePayrollLC_SFLPRDLC : "WYYMM"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC854CL
    STC854CL --> SGM580
    STC854CL --> STC854[STC854 RPG]
    STC854 --> DAT508
    STC854 --> DAT507
    STC854 --> SFC801
    STC854 --> STC852
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC854CL] --> RPG[STC854 RPG]
    RPG --> DSPF[STC854FM\nSCRN1 SCRN2 SCRN3]
    RPG --> SFC801
    RPG --> STC852
    RPG --> STCLPR
    RPG --> SFLPRDLC
    RPG --> TBLSTR
    RPG --> MENUCTL
    RPG --> MENUPRF
```

---

## Appendix E — User Stories

### US-854-001 — Access and Identity
**As an** HRD Payroll Administrator, **I want** authority checked and user identity resolved, **so that** only authorised users can view payroll status.

### US-854-002 — View Payment Year/Month Payroll Status
**As an** HRD Payroll Administrator, **I want** to see pending and approved amounts per Licensee/Satellite, **so that** I can review payroll before merging.

### US-854-003 — Already Merged Warning
**As an** HRD Payroll Administrator, **I want** to be warned if the payroll is already merged, **so that** I do not duplicate the merge.

### US-854-004 — Drill Down to Details
**As an** HRD Payroll Administrator, **I want** to select 'I' to drill down to Licensee or Satellite details, **so that** I can inspect individual payroll records.

### US-854-005 — Accept or Cancel
**As an** HRD Payroll Administrator, **I want** to accept (Cmd 07) to confirm review or cancel (Cmd 01) to abort the merge process.
