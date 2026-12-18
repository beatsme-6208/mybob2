# Functional Specification — STC574 Teacher Payroll Enquiry

**Document Version:** 1.0  
**Program:** STC574 / STC574CL  
**Menu S No:** 392  
**Module Title:** Teacher Payroll Enquiry  
**System:** Music School Administration (SCH)  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Overview

STC574 is an interactive enquiry prompt that allows school administrators to look up a teacher's payroll commission and adjustment records for a date range (From–To YYYYMM). After validation — including an authority check per payroll record — it calls STC575 to present the detail view on screen.

---

## 2. Program Components

| Component | Type | Description |
|-----------|------|-------------|
| STC574CL | CL Program | Controller: SGM580 auth check, calls STC574 with INNBR and optional TCHR# |
| STC574 | RPG Program | Interactive prompt: validates Teacher#, FRYM, TOYM, authority; calls STC575 |
| STC574FM | Display File | One record format: SCRN1 |

---

## 3. Screen Specifications

### SCRN1 — Teacher Payroll Comm/Adj Enquiry

| Attribute | Detail |
|-----------|--------|
| Record Format | SCRN1 |
| Screen ID | STC574 |
| Title | Teacher Payroll Comm/Adj Enquiry |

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
| Cmd 07 (F7) | Accept — trigger validations and call STC575 |

---

## 4. Processing Flow

### 4.1 CL Controller (STC574CL)

1. RTVUSRPRF → retrieve user profile.
2. Call **SGM580** with 'SCH', level 1 → authority check; exit on failure.
3. Call **STC574** with INNBR and TCHR# (optional pre-populated teacher number).
4. Exit.

### 4.2 RPG Interactive (STC574)

1. If TNUM ≠ 0 (passed in): chain STCMST → if found, call **SST508** to get teacher name; set indicator 14 (protect Teacher# field).
2. Open MENUCTL, chain key 1 → school name, close.
3. Call **DATE10** → SYSDAT; **DAT507** → CURDTE (YMD) → CURYM.
4. Display SCRN1; loop:
   - F1 (KA) → exit.
   - F3 (KC) → call **STC501** with TNUM; go to START.
   - F5 (KE) → (print — no action in current code).
   - F7 (KG) → call VALIDT subroutine.
5. **VALIDT subroutine:**
   a. TNUM = 0 → error 03.
   b. STCMST chain on TNUM → error 04 if not found; call SST508 for name.
   c. FRYM = 0 → error 01.
   d. FRYM date format via SGM525 → error 08; range via DAT506 → error.
   e. TOYM = 0 → error 02.
   f. TOYM date format via SGM525 → error 09; range via DAT506 → error.
   g. TOYM < FRYM → error 05.
   h. SETLL STCLPRL3 by TNUM+FRYM; READE loop:
      - If STCPYM > TOYM → exit loop (beyond range).
      - Set indicator 10 (record found).
      - Call **SGM527** per record for INNUMB + STRNUM → if authorised, set indicator 11 (authorised record found); leave.
   i. If indicator 10 = off → error 06 (no records).
   j. If indicator 11 = off → error 07 (not authorised).
6. If NKG → go to START.
7. Call **STC575** with TNUM, FRYM, TOYM.
8. Go to START.

---

## 5. Database Files

| File | Access | Key | Description |
|------|--------|-----|-------------|
| MENUCTL | Input (chain) | Key=1 | Menu control — school name |
| STCMST | Input (chain) | TNUM | Teacher Master — existence and name |
| STCLPRL3 | Input (read) | TNUM+FRYM | YMS payroll run detail — record existence and authority check |

---

## 6. Called Programs & Utilities

| Program | Called By | Purpose |
|---------|-----------|---------|
| SGM580 | STC574CL | Authority check (level 1) |
| STC574 | STC574CL | Interactive prompt |
| STC501 | STC574 | Teacher search |
| SST508 | STC574 | Retrieve teacher full name |
| STC575 | STC574 | Payroll detail view |
| SGM527 | STC574 | Per-school access check |
| DATE10 | STC574 | System date with century |
| DAT507 | STC574 | Date conversion |
| SGM525 | STC574 | Date validity |
| DAT506 | STC574 | Date range check |

---

## 7. Error Messages

| Msg # | Message Text |
|-------|-------------|
| 01 | From Payroll YYYYMM must not be blank. |
| 02 | To Payroll YYYYMM must not be blank. |
| 03 | Teacher Number must not be blank. |
| 04 | Teacher Not exist, please check. |
| 05 | To Payroll YYYYMM must not be earlier than From YYYYMM. |
| 06 | There is no payroll rec for this teacher. |
| 07 | You are not authorised to view this teacher payroll. |
| 08 | From Payroll YYYYMM must be in YYYYMM format. |
| 09 | To Payroll YYYYMM must be in YYYYMM format. |

---

## 8. Business Rules

| Rule ID | Rule |
|---------|------|
| BR-574-001 | SGM580 level-1 authority is mandatory. |
| BR-574-002 | SGM527 per-record authority check on STCLPRL3 school. |
| BR-574-010 | Teacher# must not be blank. |
| BR-574-011 | Teacher# must exist in STCMST. |
| BR-574-012 | If passed in as parameter, teacher name pre-loaded at startup. |
| BR-574-020 | From YYYYMM must not be blank. |
| BR-574-021 | From YYYYMM must be a valid calendar month. |
| BR-574-030 | To YYYYMM must not be blank. |
| BR-574-031 | To YYYYMM must be a valid calendar month. |
| BR-574-032 | To YYYYMM must not precede From YYYYMM. |
| BR-574-040 | STCLPRL3 scanned for records in range. |
| BR-574-041 | No records → error 06. |
| BR-574-042 | No authorised records → error 07. |
| BR-574-050 | STC575 called with TNUM + FRYM + TOYM on successful validation. |

---

## Appendix A — Process Flow Diagram

```mermaid
flowchart TD
    A[Menu calls STC574CL] --> B{SGM580 Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Teacher Payroll\nComm/Adj Enquiry]
    C -- F1 --> Z
    C -- F3 Search --> D[STC501 Teacher Search]
    D --> C
    C -- F7 --> E{Teacher# Valid?}
    E -- Error --> C
    E -- OK --> F{FRYM/TOYM\nRange Valid?}
    F -- Error --> C
    F -- OK --> G[Scan STCLPRL3\nfor records + authority]
    G -- No Records --> C
    G -- Not Authorised --> C
    G -- OK --> H[STC575 Payroll Detail View]
    H --> C
```

---

## Appendix B — Entity Relationship Diagram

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
        decimal STRNUM "School"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }
    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "TNUM"
    MenuControl_MENUCTL ||--o{ PayrollRunDetailL3_STCLPRL3 : "screen header"
```

---

## Appendix C — Call Hierarchy

```mermaid
flowchart TD
    MENU --> STC574CL
    STC574CL --> SGM580
    STC574CL --> STC574[STC574 RPG]
    STC574 --> STC501
    STC574 --> SST508
    STC574 --> SGM527
    STC574 --> STC575
    STC574 --> DATE10
    STC574 --> DAT507
    STC574 --> SGM525
    STC574 --> DAT506
```

---

## Appendix D — Component Graph

```mermaid
graph LR
    CL[STC574CL] --> RPG[STC574 RPG]
    RPG --> DSPF[STC574FM SCRN1]
    RPG --> STC501
    RPG --> SST508
    RPG --> SGM527
    RPG --> STC575[STC575 Detail View]
    RPG --> STCMST
    RPG --> STCLPRL3
    RPG --> MENUCTL
```

---

## Appendix E — User Stories

### US-574-001 — Access Control
**As a** School Payroll Administrator, **I want** authority enforced, **so that** only authorised staff can view teacher payroll.

### US-574-002 — Enter or Search Teacher Number
**As a** School Payroll Administrator, **I want** to enter or search a teacher number, **so that** I retrieve the right teacher's data.

### US-574-003 — Enter Payroll Year/Month Date Range
**As a** School Payroll Administrator, **I want** to enter a From–To YYYYMM range, **so that** I see payroll records for that period.

### US-574-004 — Authority Check on Payroll Records
**As a** School Payroll Administrator, **I want** authority checked per payroll record, **so that** I cannot access data for unauthorised schools.

### US-574-005 — View Payroll Details
**As a** School Payroll Administrator, **I want** to press Cmd 07 and see the payroll details via STC575, **so that** I can review commission and adjustment breakdowns.
