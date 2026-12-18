# Payroll/Royalty Dates Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Payroll/Royalty Dates Enquiry (SGM585CL / SGM585)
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
| Payroll/Royalty Processing Month | SGMTRD | Year-Month | Listed entity |
| School User | SCHUSR | User Number | Updated-by user name |
| Menu Control | MENUCTL | Control Number | Start-up screen control values |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PROCESSING_MONTH }o--o| SCHOOL_USER : "last updated by"
    MENU_CONTROL ||--|| PROCESSING_MONTH : "initialises enquiry for"

    PROCESSING_MONTH {
        string YearMonth PK
        integer PayrollDay
        integer RoyaltyDay
        string Description
        date UpdatedDate
        string UpdatedBy
    }
    SCHOOL_USER {
        string UserNumber PK
        string UserName
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 3. Entity Definitions

### 3.1 Payroll/Royalty Processing Month (SGMTRD)

One record per processing month. The module positions this file at the current (or
user-entered) year-month and reads forward, listing the rows.

| Field | Type | Business meaning |
|---|---|---|
| Year-Month | Numeric (YYYYMM) | The processing month (key) |
| Payroll Day | Numeric (day) | The day of the month when payroll processing runs |
| Royalty Day | Numeric (day) | The day of the month when royalty processing runs |
| Description | Character | Free-text description for the month |
| Updated Date | Date (YMD) | Date the record was last updated (shown as DD/MM/YY) |
| Updated By | Numeric (user number) | User number of the last update (resolved to a name) |

### 3.2 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric | Unique user identifier (key) |
| User Name | Character | Display name of the user (shown as the updated-by name) |

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Number | Numeric | Control record selector (key; record 1 read at start-up) |
| Control values | Character | Screen control values used by the enquiry (control counter and control screen references shown on the panels) |

## 4. Relationship Descriptions

1. **Processing Month -- School User (audit, optional).** Each processing month record
   names the user who last updated it; the user file resolves the number to a name, and
   the name is shown blank when the number does not resolve.
2. **Menu Control -- enquiry (initialisation).** Record 1 is read at start-up for
   screen control values.

## 5. Key Design Notes

- The entity is a simple calendar of monthly processing dates keyed by year-month; the
  enquiry is a forward-only read from a start position.
- There are no parent/child relationships beyond the audit link to the user file.
- This module is read-only: no file opened by it is written to.

## 6. Known Gaps and Migration Notes

- The SGMTRD physical file definition is staged; fields beyond those used by the module
  (if any) are Unable to determine from source code.
- The MENUCTL control values shown on the panels (control counter, control screen
  references) are display-only; their operational effect is Unable to determine from
  source code.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entity names in the ERD |
