# SPM791 -- GIRO Deduction Dates Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S726 | Menu Name: GIRO Deduction Dates Enquiry | Program: SPM791 (direct entry; no controller CLP on the S726 menu path)
Built: December 2026 | Standard: Business View v2
Provenance: copied+adapted from S559 set, entry variant: S726 menu calls SPM791 RPG directly, no CLP wrapper on entry path.

> **Module:** GIRO Deduction Dates Enquiry (SPM791; direct menu entry -- companion CLP SPM791CL is not on the entry path)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** SPTGSH, SPTGOH, SPMGOH, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| GIRO Schedule Header | SPTGSH | Year + Sequence | Main list driver; one record per GIRO deduction schedule |
| GIRO History | SPTGOH | Submission Date | Actual submission/value date lookup (primary) |
| SPM GIRO File | SPMGOH (via logical SPMGOHL1) | Submission Date | Actual date lookup (secondary, 2006 change) |
| User Profile | MENUPRF (L2 record via MENUPRL2) | User Code | Created-by name resolution |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

---

## 2. Entity Definitions

### 2.1 GIRO Schedule Header (SPTGSH)

Not staged (file layout). Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Year | (first 4 of key) | Numeric 4 | PK part 1 | Search key; 80 trailing blanks complete the key |
| Submission Date | SGSBDT | Numeric 8 (YMD) | PK part 2 / chain key | Also used to chain SPTGOH / SPMGOH |
| Scheduled Deduction Date | SGSVDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created/Updated Date | SGRCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created By | SGRCID | Char | -- | Chain key to MENUPRL2 for name resolution |

### 2.2 GIRO History (SPTGOH)

Not staged (file layout). Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Submission Date | (chain key) | Numeric 8 (YMD) | PK | Chain from SPTGSH SGSBDT |
| Actual Submission Date | SGHCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y |
| Actual Value Date | SGHUDT | Numeric 8 (YMD) | -- | Displayed D-M-Y |

### 2.3 SPM GIRO File (SPMGOH)

Not staged (file layout). Accessed via logical view SPMGOHL1. Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Submission Date | (chain key) | Numeric 8 (YMD) | PK | Chain from SPTGSH SGSBDT (secondary lookup) |
| Actual Submission Date | SGHCDT | Numeric 8 (YMD) | -- | Same fields as SPTGOH |
| Actual Value Date | SGHUDT | Numeric 8 (YMD) | -- | Same fields as SPTGOH |

Note: The 11/08/2006 change added this as a fallback when SPTGOH has no matching
record. The physical field names are inferred from the RPG MOVEL statements.

### 2.4 User Profile (MENUPRF L2)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (L2 record format).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Code | (chain key) | Char | PK | Chain from SPTGSH SGRCID |
| Display Name | MENPRF | Char | -- | Shown in the created-by column |

### 2.5 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

---

## 3. Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | GIRO Schedule | GIRO History | SPTGSH -> SPTGOH | One-to-one lookup | Confirmed | Chain on submission date; actual dates if found |
| R-002 | GIRO Schedule | SPM GIRO | SPTGSH -> SPMGOH (via SPMGOHL1) | One-to-one lookup (fallback) | Confirmed | Chain on submission date; used when SPTGOH miss (2006) |
| R-003 | GIRO Schedule | User Profile | SPTGSH -> MENUPRF (L2) | Many-to-one | Confirmed | Created-by code resolved to display name |
| R-004 | Year | GIRO Schedule | (search) -> SPTGSH | One-to-many | Confirmed | SETLL on year positions the file; forward page |

---

## 4. Key Design Notes

- The module is a year-based forward pager over SPTGSH; there is no row selection
  (display-only).
- The two-file actual-date lookup (SPTGOH then SPMGOH) was introduced in 2006 to cover
  schedules processed through the SPM GIRO path rather than the standard GIRO path.
- The created-by name resolution uses the L2 record of MENUPRF.
- Read-only module: no writes anywhere.
- Entry variant (S726): the menu calls SPM791 directly; there is no CLP wrapper and no
  SGM580/GETUSR auth call on the entry path -- access is enforced by the calling menu
  and IBM i object authority. The companion CLP SPM791CL (SGM580 gate) is from the
  S559-era entry and is not part of this path.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GIRO_SCHEDULE_HEADER {
        numeric Year
        numeric SubmissionDate
        numeric ScheduledDeductionDate
        numeric CreatedDate
        string CreatedBy
    }
    GIRO_HISTORY {
        numeric SubmissionDate
        numeric ActualSubmissionDate
        numeric ActualValueDate
    }
    SPM_GIRO_FILE {
        numeric SubmissionDate
        numeric ActualSubmissionDate
        numeric ActualValueDate
    }
    USER_PROFILE {
        string UserCode
        string DisplayName
    }
    GIRO_SCHEDULE_HEADER ||--o| GIRO_HISTORY : "actual dates from"
    GIRO_SCHEDULE_HEADER ||--o| SPM_GIRO_FILE : "fallback actual dates from"
    GIRO_SCHEDULE_HEADER }o--|| USER_PROFILE : "created by"
```

Note: The relationship to SPM_GIRO_FILE is a fallback (used only when GIRO_HISTORY
has no matching record). Physical file layouts beyond the fields listed above are
Unable to determine from source code.

---

*End of SPM791 ERD -- S726 (copied+adapted from the S559 set; entry variant: SPM791 direct menu call, no CLP wrapper on the entry path).*
