# Enrolment Generate Date Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** Enrolment Generate Date Enquiry (SGM632C2 / SGM632)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged), BIBASSRC/CTLSRC (shared utilities)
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
Diagram File Index
Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Generation Date Record | SGMPTB | Program ID + Generate Month | Read-only subfile source; one record per program per generate month |
| System Control | MENUCTL | Control Code | Read-only; supplies the system name and command line shown in the header |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GENERATION_DATE_RECORD {
        string ProgramID "Record key: which batch program the dates belong to"
        string GenerateMonth "YYYYMM, part of the key"
        numeric GenerateDay "Day of the generate month"
        string Remark "Free-text remark for the month"
        numeric UpdatedDate "YMD date the record was last updated"
        string UpdatedBy "User ID of the last update"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "Text displayed by the program (system name)"
    }
```

Note: the two tables are independent read-only lookups; there is no physical or
logical relationship between them. Both are chained/positioned by key and read only.

## 3. Entity Definitions

### 3.1 Generation Date Record (SGMPTB)

The shared generation-date table. One record per (program, generate month) pair; used
by the three shared enquiry entries (enrolment SEN500, payment statement SPM649, SMS
reminder SST979). The physical file definition is NOT staged, so the field list below
is derived from the RPG and display file usage only.

| Field | Type | Business meaning |
|---|---|---|
| Program ID | 8-char (inferred from parameter length) | Which batch/report program the generation dates belong to (record key part 1) |
| Generate Month | 6-numeric (YYYYMM) | The month for which the generation date applies (record key part 2) |
| Generate Day | 2-numeric | The day within the month used for generation |
| Remark | 40-char | Free-text remark displayed in the subfile |
| Updated Date | 8-numeric (YMD) | Date the record was last updated; displayed as DD/MM/YYYY |
| Updated By | 5-numeric (user ID) | User ID of the last update |

### 3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text | character | System name shown in the screen header (reference field CTLCTR) and the command line |

## 4. Relationship Descriptions

- There is no foreign-key or parent-child relationship between the two tables.
- GENERATION_DATE_RECORD is positioned by (Program ID, Generate Month); for this module
  the Program ID is always SEN500 (enrolment generation).
- SYSTEM_CONTROL is chained on its key record (code 1) once at program start to obtain
  the system name, then the file is closed.

## 5. Key Design Notes

- The generation-date table is a per-program calendar: each batch program that needs a
  user-selectable generation date has its own set of monthly rows, all in one table.
- The module is read-only; the table is maintained by a separate (not staged)
  maintenance path.
- The 8-character program key means the table can host dates for any program whose ID
  fits in 8 characters.

## 6. Known Gaps and Migration Notes

- SGMPTB physical file definition is Not found in staging: field types and lengths are
  inferred from usage; the full key structure and any additional fields are
  "Unable to determine from source code."
- MENUCTL is a long-standing shared control table used by many modules; its full field
  list is not needed by this module beyond the control text.
- In a relational modernisation, (Program ID, Generate Month) becomes the primary key
  of a single generation_dates table.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD (Figure 1) | diagrams/fig4_erd.jpg | to be rendered separately; mermaid source in section 2 of this document |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 rewrite for module S537 (SGM632C2 entry); shared program cross-referenced to S561 |
