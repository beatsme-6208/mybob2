# Functional Specification — STC866 Teacher Adjustment Batch Enquiry

**Document Version:** 1.0  
**Program:** STC866 (No CL Controller)  
**Menu S No:** 391  
**Module Title:** Teacher Adjustment Batch Enquiry  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC866 is a subfile-based enquiry module that displays teacher adjustment batch records from STCPRH. The user can filter by Adjustment Yr/Mth, Batch Status, and School. By entering 'I' against a batch, the user drills down to the batch detail via STC739.

**No CL Controller:** STC866 is called directly from the menu. User identity is resolved internally via MENUPRF.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC866 | RPG Program | Standalone interactive enquiry (no CL) |
| STC866FM | Display File | SCRN2 (SFL) + SCRN1 (SFLCTL) + SCRN3 (footer) |

---

## 3. Screen Specifications

### SCRN1 — Subfile Control (Filter Header)

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 (SFLCTL for SCRN2) |
| Screen ID | STC866 |
| Title | Teacher Adjustment Batch Enquiry |

**Filter Input Fields:**

| Field | Description |
|-------|-------------|
| Start at Batch (INCDE) | Starting batch number for subfile display |
| For Adj YYYYMM (PYYMM) | Optional filter by adjustment year/month |
| Status (ASTS) | Optional filter by batch status; '?' invokes lookup |
| School (WTRNUM) | Optional filter by school number |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | End |
| Roll Up | Load next page of records |
| Roll Down | Page backward |
| Change (02) | Reload subfile from new filter values |

### SCRN2 — Subfile (Batch Records)

**Columns per row:**

| Column | Description |
|--------|-------------|
| SEL | Selection field: 'I' = view details |
| Number | Batch number (STPNUM) |
| Sch | School number (STRNUM) |
| Name | School short name (STSHRT) |
| YYYYMM | Adjustment Yr/Mth (STPMTH) |
| Type | Batch type description |
| Status | Batch status (STPSTS) |
| Total | Batch total amount (STPBAM) |
| By | Created-by teacher ID (STPCID) |
| Date | Create date in DD/MM/YYYY (VTPCDT) |

### SCRN3 — Footer

| Field | Description |
|-------|-------------|
| CTLSCR | Function key legends |
| ERROR | Error message area |

---

## 4. Processing Flow

### 4.1 Startup

1. Chain MENUPRF by USERID (from SDS) → INUSR# (internal user number).
2. Chain MENUCTL key 1 → school name (CTLCTR).
3. Call **DAT508** → SCDATE; **DAT507** → WSYSD (current date YMD) → WSYSM (current Yr/Mth).
4. Chain SCHUALL1 by INUSR# → WTRNUM (default school); chain TBLSTR → WTRNAM.
5. SETGT STCPRHL1 at HIVAL; READP to find the most recent payroll Yr/Mth for the user's default school → PYYMM. If not found → PYYMM = WSYSM.
6. Status (ASTS) = blank.
7. Call **TBLF04** to get description for current status (blank → TXT,1 "Blank for all") → ADSC.
8. Call NEWOPT subroutine → load first page of subfile.

### 4.2 Main Loop (START TAG)

1. Write SCRN3 (footer); display SCRN1+SCRN2.
2. Clear indicators 21–27, clear ERROR.
3. F1 (KA) → exit.
4. Update SFSTRT from current subfile location.
5. **Status validation:**
   - Blank → ADSC = "Blank for all".
   - '?' → call **TBLF03** (STPSTS table) → populate ASTS; if cancelled, default to 'A'.
   - Non-blank, non-'?' → call **TBLF04** to validate; invalid → error 01.
6. **Yr/Mth validation (if PYYMM ≠ 0):**
   - Date format via **SGM525** → error 04.
   - Date range via **DAT506** → error.
7. **School validation:**
   - WTRNUM = 0 → WTRNAM = "Blank for all authorised sch".
   - WTRNUM ≠ 0 → chain TBLSTR → error 02 if not found; call **SGM527** → error 02 if not authorised.
8. Indicator 02 (Change) → call NEWOPT; go to START.
9. Indicator 03 (Roll Up) → call LDSFLE; go to START.
10. If subfile has records (N51) → process selections:
    - READE SCRN2; if SEL = 'I' → call **STC739** (STPNUM, INUSR#); clear SEL; UPDATE SCRN2.
11. Go to START.

### 4.3 NEWOPT Subroutine

1. SETLL STCPRH at INCDE; reset RRN and SAVRRN to 0.
2. Clear/set subfile.
3. Call LDSFLE to load first page.

### 4.4 LDSFLE Subroutine

1. Loop up to 13 times (SCRNSZ):
   - READ STCPRH; EOF → exit loop.
   - Skip if PYYMM ≠ 0 AND STPMTH ≠ PYYMM.
   - Skip if ASTS ≠ blank AND STPSTS ≠ ASTS.
   - Skip if WTRNUM ≠ 0 AND STRNUM ≠ WTRNUM.
   - Call **SGM527** per record → skip if not authorised for STRNUM.
   - Set DESC based on STPTYP (1=ClsRelf, 2=Adjment, 3=Examiner, 4=Inctive).
   - Chain TBLSTR → STSHRT (school short name); if not found, blank.
   - Convert STPCDT (YMD→DMY) for display (VTPCDT).
   - Write SCRN2 record; increment RRN.
2. Update SFSTRT and SAVRRN.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | School centre name |
| MENUPRF | Input (chain) | USERID | Maps user ID to internal number |
| STCPRH | Input (read) | Sequential | Adjustment batch headers — main data |
| STCPRHL1 | Input (SETGT/READP) | STPMTH+STRNUM | Pre-fill latest Yr/Mth for default school |
| SCHUALL1 | Input (chain) | INUSR# | Default school for user |
| TBLSTR | Input (chain) | STRNUM | School validation and name |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| STC739 | STC866 | Batch detail view |
| TBLF03 | STC866 | Status lookup (STPSTS) |
| TBLF04 | STC866 | Status validation (STPSTS) |
| SGM527 | STC866 | Per-school authority check |
| DAT507 | STC866 | Date conversion |
| DAT508 | STC866 | System date with century |
| SGM525 | STC866 | Date validity |
| DAT506 | STC866 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | Adjustment status not valid, please check. |
| 02 | Invalid school code. / You are not authorised to access this school. |
| 04 | Year/Month must be in YYYYMM format. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-866-001 | MENUPRF chain resolves user identity; INUSR# = 0 if not found. |
| BR-866-002 | No CL controller; no SGM580 check. |
| BR-866-003 | Default school pre-loaded from SCHUALL1. |
| BR-866-010 | Start at Batch Number moves subfile start position. |
| BR-866-011–013 | Adj YYYYMM: optional; must be valid if entered; pre-filled from STCPRHL1. |
| BR-866-020–023 | Status: blank = all; '?' = lookup; must be valid per TBLF04/STPSTS. |
| BR-866-030–033 | School: blank = all authorised; must exist in TBLSTR; user must have SGM527 authority. |
| BR-866-040–043 | Subfile filtering and pagination (13 per page). |
| BR-866-050–051 | 'I' selection calls STC739; only 'I' is valid. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC866] --> B[Resolve user MENUPRF\nLoad school SCHUALL1]
    B --> C[Pre-fill PYYMM from STCPRHL1]
    C --> D[SCRN1+SCRN2+SCRN3 Subfile Display]
    D -- F1 --> Z[Exit]
    D -- Change 02 --> E{Validate Filters}
    E -- Error --> D
    E -- OK --> F[NEWOPT: Reload subfile]
    F --> D
    D -- Roll Up 03 --> G[LDSFLE: Load next page\nSTCPRH sequential read]
    G --> D
    D -- Select I --> H[STC739 Batch Detail]
    H --> D
```

---

## Appendix B — Entity Relationship Diagram

```mermaid
erDiagram
    AdjustmentBatchHeader_STCPRH {
        decimal STPNUM PK "Batch Number"
        decimal STPMTH "Adj Yr/Mth"
        char STPSTS "Status"
        char STPTYP "Type"
        decimal STRNUM "School"
    }
    PayrollRunHeader_STCPRHL1 {
        decimal STPMTH PK "Yr/Mth"
        decimal STRNUM PK "School"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User#"
        decimal STRNUM "Default School"
    }
    SchoolStore_TBLSTR {
        decimal STRNUM PK "School"
        char STRNAM "Name"
    }
    MenuProfile_MENUPRF {
        char USERID PK "System User ID"
        decimal MENUSR "Internal User#"
    }
    AdjustmentBatchHeader_STCPRH }|--|| SchoolStore_TBLSTR : "STRNUM"
    SchoolUserLink_SCHUALL1 ||--o{ AdjustmentBatchHeader_STCPRH : "default school"
    PayrollRunHeader_STCPRHL1 ||--o{ AdjustmentBatchHeader_STCPRH : "STPMTH pre-fill"
    MenuProfile_MENUPRF ||--|| SchoolUserLink_SCHUALL1 : "USERID"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC866[STC866 RPG\nNo CL]
    STC866 --> DAT508
    STC866 --> DAT507
    STC866 --> SGM525
    STC866 --> DAT506
    STC866 --> SGM527
    STC866 --> TBLF03
    STC866 --> TBLF04
    STC866 --> STC739
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    subgraph Interactive
        RPG[STC866 RPG]
        DSPF[STC866FM\nSCRN1 SCRN2 SCRN3]
    end
    subgraph SubPrograms
        STC739
        TBLF03
        TBLF04
        SGM527
    end
    subgraph DB_Files
        STCPRH
        STCPRHL1
        SCHUALL1
        TBLSTR
        MENUPRF
        MENUCTL
    end
    RPG --> DSPF
    RPG --> SubPrograms
    RPG --> DB_Files
```

---

## Appendix E — User Stories

### US-866-001 — Identify User and Pre-Load Defaults
**As a** School Payroll Administrator, **I want** defaults pre-loaded, **so that** relevant data appears without manual entry.

### US-866-002 — Filter by Adjustment Year/Month
**As a** School Payroll Administrator, **I want** to filter by Adj Yr/Mth, **so that** I see only relevant period batches.

### US-866-003 — Filter by Batch Status
**As a** School Payroll Administrator, **I want** to filter by status with a lookup option, **so that** I can track specific batch states.

### US-866-004 — Filter by School
**As a** School Payroll Administrator, **I want** to filter by school, **so that** I see only my authorised schools.

### US-866-005 — View Batch List in Subfile
**As a** School Payroll Administrator, **I want** a paginated batch list, **so that** I can review batch numbers, amounts, statuses, and dates.

### US-866-006 — Drill Down to Batch Details
**As a** School Payroll Administrator, **I want** to select a batch with 'I' to view its details via STC739, **so that** I can inspect individual adjustments.
