# Tchr Payroll/Royalty Dates Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** Tchr Payroll/Royalty Dates Enquiry (SGM585CL / SGM585)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMTRD, SCHUSR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026
---

## Table of Contents
1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Payroll/Royalty Processing Date | SGMTRD | Processing Yr/Mth | Read-only subfile source; one line per processing month |
| School User | SCHUSR | User number | Read-only lookup; resolves the updated-by user number to a name |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_PAYROLL_ROYALTY_DATE }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    TEACHER_PAYROLL_ROYALTY_DATE {
        int ProcessingYearMonth "Processing Yr/Mth, YYYYMM"
        int PayrollProcessingDay "Day payroll processing runs"
        int RoyaltyProcessingDay "Day royalty processing runs"
        string Description "Description of the month"
        int CreationDate "Created date, YMD"
        int CreatedBy "User number who created"
        int UpdatedDate "Last update date, YMD"
        int UpdatedBy "User number who last updated"
    }
    SCHOOL_USER {
        int UserNumber "User number"
        string UserName "User name shown on the screen"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Search Payroll/Royalty Processing Dates"
    }
```

Note: APPLICATION_SCREEN is a logical participant (the screen itself), not a
database file.

## 3. Entity Definitions

### 3.1 Teacher Payroll/Royalty Processing Date (SGMTRD)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (file text:
"Teacher Payroll/Royalty Processing Dates File").

| Field | Type | Business meaning |
|---|---|---|
| SGMYMN | 6-digit | Processing Yr/Mth (YYYYMM); the file key |
| SGMPRD | 2-digit | Payroll processing day |
| SGMRYD | 2-digit | Royalty processing day |
| SGMDSC | 60-char | Description |
| SGMCDT | 8-digit | Creation date (YYYYMMDD) |
| SGMCTI | 6-digit | Creation time |
| SGMCID | 5-digit | Created by (user number) |
| SGMUDT | 8-digit | Updated date (YYYYMMDD); shown DDMMYYYY on screen |
| SGMUTI | 6-digit | Updated time |
| SGMUID | 5-digit | Updated by (user number); looked up in SCHUSR |

Key: SGMYMN (Processing Yr/Mth).

### 3.2 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHUID (user number key) | 5-digit | User number (the CHAIN key used by this module) |
| SCHNAM | 20-char | User name (displayed in the "Updated By" column) |

The module chains this file by the updated-by user number of each schedule line
and, when found, displays the user name.

### 3.3 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

## 4. Relationship Descriptions

- **TEACHER_PAYROLL_ROYALTY_DATE }o--|| SCHOOL_USER ("last updated by")**: each
  schedule line carries an updated-by user number that references a school
  user; the lookup is display-only (a missing user shows a blank name and does
  not error).
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text.

## 5. Key Design Notes

- The schedule is a simple per-month table keyed by processing month; the
  enquiry walks it forward from the search month.
- Dates are stored as numeric YYYYMMDD / YYYYMM and converted for display.
- The module is read-only: no create, update or delete of schedule lines
  exists in the staged source.
- MENUCTL and SCHUSR are opened with update capability (UC) by convention but
  are only read here.

## 6. Known Gaps and Migration Notes

- The exact key field name of SCHUSR is inferred from the RPG usage (a 5-digit
  user number chain); the staged SCHUSR.pf definition confirms the file's
  general purpose.
- No file-level relationship exists between SGMTRD and MENUCTL.
- Migration: SGMTRD maps to a table keyed by processing_month (YYYYMM) with
  integer day fields and native date fields for creation/update; updated_by
  becomes a foreign key to the user table.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (SGM585.RPG, SGM585CL.CLP, SGM585FM.DSPF; SGMTRD.pf definition) for S563 |
