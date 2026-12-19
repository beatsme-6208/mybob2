# Pymt Statement Generation Date Enq
## Entity Relationship Diagram (Business View)
> **Module:** Pymt Statement Generation Date Enq (SGM632CL / SGM632)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMPTB, MENUCTL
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
| Payment Statement Generation Date | SGMPTB | Program ID + Generate Month (two-part key inferred from RPG KLIST) | Read-only subfile source; one line per program and generate month |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PROGRAM_SCOPE ||--o{ PAYMENT_STATEMENT_GEN_DATE : "owns"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    PROGRAM_SCOPE {
        string ProgramId "Record key, SPM632 entry uses SPM649"
    }
    PAYMENT_STATEMENT_GEN_DATE {
        string ProgramId "Program the dates belong to"
        int GenerateMonth "YYYYMM"
        int GenerateDay "Day of month for generation"
        string Remark "Free text remark"
        int UpdateDate "Last update date, stored YMD"
        int UpdatedBy "User number of last update"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenTitle "Depends on caller program id"
    }
```

Note: PROGRAM_SCOPE and APPLICATION_SCREEN are logical participants (the caller
program ID and the screen itself), not database files; they are shown for
completeness of the relationship.

## 3. Entity Definitions

### 3.1 Payment Statement Generation Date (SGMPTB)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Program ID (SPBPGM key part, e.g. XPBPGM) | 8-char | Identifies which program the generation dates belong to (SPM649 for this entry) |
| Generate Month (SPBIYM) | 6-digit | Generate month in YYYYMM form |
| Generate Day (SPBDAY) | 2-digit | Day of the month on which generation runs |
| Remark (SPBDSC) | 40-char | Free-text remark for the month |
| Update Date (SPBUDT, shown as VPBUDT) | 8-digit | Date the line was last updated (stored YYYYMMDD, shown DDMMYYYY) |
| Updated By (SPBUID) | 5-digit | User number who last updated the line |

Key: Program ID + Generate Month (the program builds a two-part key list of the
program ID and the month and SETLLs the file with it).

### 3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

The program chains record 1 and reads the centred name and command-line text.

## 4. Relationship Descriptions

- **PROGRAM_SCOPE ||--o{ PAYMENT_STATEMENT_GEN_DATE ("owns")**: each caller
  program (SPM649 for this entry, SEN500 for S537, SST979 for the SMS entry)
  has zero or more generation-date lines, one per generate month. The module
  never displays lines belonging to another program.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text for every
  screen in the system, including this one.

## 5. Key Design Notes

- The generation-date table is shared across at least three batch processes
  (payment statements, enrolment generation, SMS due-date reminders) and is
  scoped by a program-ID key field; this is a "parameter table keyed by
  program" pattern.
- Dates are stored as numeric YYYYMMDD and converted for display; the month key
  is YYYYMM.
- The module is read-only: no create, update or delete of generation dates
  exists in the staged source; maintenance of this table is done by other
  (unstaged) programs.
- MENUCTL is opened with update capability (UC) by convention but is only
  read here.

## 6. Known Gaps and Migration Notes

- The SGMPTB physical file definition is not staged; the field list above is
  derived from the RPG/DSPF usage and the key is inferred from the KLIST. The
  exact field names, types and key order should be confirmed against the live
  DDS before migration.
- No file-level relationship exists between SGMPTB and MENUCTL; they are
  independent tables used on the same screen.
- Migration: SGMPTB maps to a table keyed by (program_id, generate_month) with
  the date fields converted to native date types.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (SGM632.RPG, SGM632CL.clp, SGM632C2.CLP, SGM632C3.CLP, SGM632FM.DSPF) for S561 |
