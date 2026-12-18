# Functional Specification — STC817 Class Relief Pay Req Approve Enquiry

**Document Version:** 1.0  
**Program:** STC817 (No CL Controller)  
**Menu S No:** 396  
**Module Title:** Class Relief Pay Req Approve Enquiry  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC817 is a subfile enquiry module that lists class relief records requiring special approval from EDU: cases where the relief teacher's rate exceeds the teacher-on-leave's rate, or where a fixed-pay teacher on leave is relieved by a commission-pay teacher. The user can filter by school and drill into individual records via STC732.

**No CL Controller:** Called directly from the menu. User identity is resolved via MENUPRF.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC817 | RPG Program | Standalone interactive enquiry (no CL) |
| STC817FM | Display File | SCRN2 (SFL) + SCRN1 (SFLCTL) + SCRN3 (footer) |

---

## 3. Screen Specifications

### SCRN1 — Subfile Control (Class Relief Pay Req Approval From EDU)

**Filter fields:**

| Field | Description |
|-------|-------------|
| School (WTRNUM) | School filter; blank = all authorised schools |
| Earliest Leave Application Date (BCKDMY) | Computed: today minus WBDAY; displayed for reference |

### SCRN2 — Subfile Columns

| Column | Description |
|--------|-------------|
| SEL | 'I' = view details (STC732) |
| Sch | School number |
| Course Unit (YCCRSC) | Course/subject code |
| Leave Type (YAPLVT) | Leave type |
| Leave Date (YCLADT) | Teacher-on-leave date |
| Day (YCCDAY) | Day of week |
| Teacher On Leave Name (MTCHNM) | Teacher name |
| FixPay? (MFIXED) | Fixed-pay flag |
| Rate % (YXRRER) | On-leave commission rate |
| Relief Date (YCRDTE) | Relief date |
| Relief Day (YCRDAY) | Day of week |
| Relief Teacher Name (RTCHNM) | Relief teacher name |
| FixPay? (RFIXED) | Fixed-pay flag for relief teacher |
| Relief Rate % (YCRRER) | Relief teacher rate |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return |
| Cmd 02 (F2) | Search School (TBL009) |
| Change (02) | Reload subfile with current school filter |

---

## 4. Processing Flow

### 4.1 Startup

1. Chain MENUCTL key 1 → school name.
2. Chain MENUPRF by QUSER → INUSR#.
3. Open OPTIONS, chain key 8310 → WBDAY (backward days); if not found → exit.
4. Close OPTIONS.
5. Call **GETDAT** → SYSDT6 (current date DDMMYY).
6. Call **DATE05** with SYSDT6 and WBDAY → BCKDT6 (backward date DDMMYY).
7. Call **DAT505** → BCKDMY (DDMMYYYY).
8. Call **DAT507** BCKDMY DMY→YMD → WBYMD8 (earliest eligible leave date YMD).
9. Call **DATE10** → SCDATE; **DAT507** → CURDTE (YMD) → CURYM (YYYYMM).
10. Chain SGMTRD by CURYM → WLYMD8 = CURYM×100 + SGMPRD; if WLYMD8 < CURDTE → WLYMD8 = CURYM×100 + 31.
11. Call NEWOPT (load subfile).

### 4.2 Main Loop (START TAG)

1. Write SCRN3 (footer); display SCRN1+SCRN2.
2. F1 (KA) → exit.
3. F2 (KB) → call **TBL009** for school search; if changed → reload.
4. Change (02) → call NEWOPT; go to START.
5. Loop through SCRN2 for 'I' selections → call **STC732** (INNUMB, YCAPP#, YCASQ#); clear SEL.
6. Go to START.

### 4.3 NEWOPT / LDSFLE

- NEWOPT: SETLL STCRELL4 by status 'C'; reset RRN; call LDSFLE.
- LDSFLE: READE STCRELL4 by status 'C'; for each record:
  - Skip if SCRSTS ≠ 'C'.
  - Skip if SCLADT < WBYMD8.
  - Skip if SCRDTE > WLYMD8.
  - Skip if SCRPAY = 'N'.
  - Skip if WTRNUM ≠ 0 and SCCSTR ≠ WTRNUM.
  - Call SGM527 → skip if not authorised.
  - Chain STCAPL → get leave type (YAPLVT).
  - Chain STCMST for on-leave teacher (SCMTC#) → SST508 → MTCHNM.
  - Chain STCMST for relief teacher (SCRTC#) → SST508 → RTCHNM.
  - Call CHKTCT (STCCNT) → WRTCTF (is relief teacher fixed-pay?).
  - Chain STCREX by YCAPP#+YCASQ# → get WMTCTF (is on-leave teacher fixed-pay?) via CHKMTC.
  - Set indicator 14 if: SCRRER > SXRRER (rate), or WMTCTF='Y' and WRTCTF≠'Y' (June 2017 rule).
  - If SXPADT > SCPUDT (or same date but time ≥) → clear indicator 14 (already approved).
  - If indicator 14 = off → skip.
  - Convert dates to DMY via DAT507; write SCRN2.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | School name |
| MENUPRF | Input (chain) | QUSER | User identity |
| OPTIONS | Input (chain) | 8310 | Backward days configuration |
| SGMTRD | Input (chain) | CURYM | Payroll processing date |
| STCRELL4 | Input (read) | Status | Class relief records |
| STCMST | Input (chain) | Teacher# | Teacher name lookup |
| STCAPL | Input (chain) | SCAPP# | Leave type |
| STCCNT | Input (read) | SCRTC# | Contract/fixed-pay check for relief teacher |
| STCREX | Input (chain) | YCAPP#+YCASQ# | On-leave rate and approval timestamp |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| STC732 | STC817 | Detail view for a relief record |
| TBL009 | STC817 | School search |
| SGM527 | STC817 | Per-school authority check |
| SST508 | STC817 | Teacher name retrieval |
| GETDAT | STC817 | Current date DDMMYY |
| DATE05 | STC817 | Subtract days from date |
| DAT505 | STC817 | DDMMYY → DDMMYYYY |
| DAT507 | STC817 | Date format conversion |
| DATE10 | STC817 | System date with century |

---

## 7. Business Rules Summary

| Rule ID | Rule |
|---------|------|
| BR-817-001 | MENUPRF resolves user identity. |
| BR-817-010 | OPTIONS key 8310 provides backward days; if absent, exit. |
| BR-817-011 | BCKDMY = today − WBDAY (earliest eligible leave date). |
| BR-817-012 | WLYMD8 = payroll processing date from SGMTRD (or Yr/Mth day 31 if past processing day). |
| BR-817-020–027 | Subfile filtering: status=C, date window, paid, school, authority, approval-required. |
| BR-817-030–033 | Fixed/commission pay approval logic (June 2017 rule). |
| BR-817-040–042 | School filter via WTRNUM; Cmd 02 invokes TBL009. |
| BR-817-050 | 'I' calls STC732 for detail view. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC817] --> B[Resolve user MENUPRF\nLoad OPTIONS 8310]
    B -- Not Found --> Z[Exit]
    B -- Found --> C[Compute BCKDMY + WLYMD8]
    C --> D[SCRN1+SCRN2+SCRN3]
    D -- F1 --> Z
    D -- F2 School Search --> E[TBL009]
    E --> D
    D -- Change 02 --> F[Reload STCRELL4 filter]
    F --> D
    D -- Select I --> G[STC732 Detail]
    G --> D
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    ClassReliefL4_STCRELL4 {
        char SCRSTS "Status"
        decimal SCLADT "Leave Date"
        decimal SCRDTE "Relief Date"
    }
    TeacherRelief_STCREX {
        decimal YCAPP# PK "App#"
        decimal YCASQ# PK "Seq#"
        decimal SXPADT "Approval Date"
    }
    TeacherContract_STCCNT {
        decimal SCRTC# PK "Teacher#"
    }
    ClassReliefL4_STCRELL4 ||--o| TeacherRelief_STCREX : "YCAPP#+YCASQ#"
    TeacherRelief_STCREX ||--|| TeacherContract_STCCNT : "SCRTC#"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC817[STC817 RPG\nNo CL]
    STC817 --> GETDAT
    STC817 --> DATE05
    STC817 --> DAT505
    STC817 --> DAT507
    STC817 --> DATE10
    STC817 --> SGM527
    STC817 --> TBL009
    STC817 --> SST508
    STC817 --> STC732
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    RPG[STC817 RPG] --> DSPF[STC817FM\nSCRN1 SCRN2 SCRN3]
    RPG --> STC732
    RPG --> TBL009
    RPG --> SGM527
    RPG --> STCRELL4
    RPG --> STCAPL + STCMST + STCREX + STCCNT
    RPG --> OPTIONS + SGMTRD + MENUCTL + MENUPRF
```

---

## Appendix E — User Stories

### US-817-001 — User Identity and Configuration
**As a** School Payroll Administrator, **I want** user identity and backward window loaded at startup, **so that** relevant relief records are shown.

### US-817-002 — View Relief Records Requiring Approval
**As a** School Payroll Administrator, **I want** to see all class relief records requiring special approval, **so that** I can track outstanding EDU approvals.

### US-817-003 — Filter by School
**As a** School Payroll Administrator, **I want** to filter by school or view all authorised schools, **so that** I can focus on a specific location.

### US-817-004 — Drill Down to Relief Record Details
**As a** School Payroll Administrator, **I want** to select 'I' to view the full class relief application via STC732, **so that** I can review each case in detail.
