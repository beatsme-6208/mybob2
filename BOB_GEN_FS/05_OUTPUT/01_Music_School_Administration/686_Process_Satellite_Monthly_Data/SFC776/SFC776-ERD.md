# Process Satellite Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Process Satellite Monthly Data (SFC776CL / SFC776)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, SGMTRD, SFCMST, SFLPRD, SFRUAL, SFRDTLL2, ERR; SFC776FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps And Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to the batch job and used in the satellite authorisation lookup |
| SATELLITE_MASTER | SFCMST | Satellite ID | Proves the satellite exists; supplies the description shown on screen. Shared with the licensee family (module 674); satellites are ids 100 and above |
| USER_SATELLITE_AUTH | SFRUAL | Internal user number + Satellite ID | Proves the signed-in user may process the chosen satellite |
| TEACHER_PAYROLL_PROCESS_DATES | SGMTRD | Year/Month (current month) | Supplies the month's payroll process date; the module is blocked once today reaches that date |
| SATELLITE_PROCESSING_RECORD | SFLPRD | Process Year/Month + Satellite ID | Records that a satellite month has been processed; prevents a second run |
| SATELLITE_ROYALTY_DETAIL_TABLE | SFRDTLL2 | Status + Year/Month + Satellite ID | An active (status A) row proves the month has data to process |
| MENU_CONTROL | MENUCTL | Record 1 | Screen banner / menu name; chain result not tested |
| ERROR_MESSAGES | ERR | Message number 01 to 17 | The 17 catalogue messages shown in red on the screen |

Not an entity but part of the data flow: the submitted **batch job**
SFC777JQ (program source not staged) receives internal user number,
satellite id, process year/month, derived royalty year/month, and the
processing option, and is the only component that writes data.

---

## 2. ERD Diagram

```mermaid
erDiagram
  USER ||--o{ USER_SATELLITE_AUTH : "user may process satellites"
  SATELLITE_MASTER ||--o{ USER_SATELLITE_AUTH : "satellites granted to users"
  SATELLITE_MASTER ||--o{ SATELLITE_PROCESSING_RECORD : "one row per processed month"
  SATELLITE_MASTER ||--o{ SATELLITE_ROYALTY_DETAIL_TABLE : "monthly data rows per satellite"
  TEACHER_PAYROLL_PROCESS_DATES ||--o{ SATELLITE_PROCESSING_RECORD : "gates the monthly run"
  USER {
    char user_id PK
    numeric internal_user_number
  }
  SATELLITE_MASTER {
    numeric satellite_id PK
    text description
  }
  USER_SATELLITE_AUTH {
    numeric internal_user_number PK
    numeric satellite_id PK
  }
  TEACHER_PAYROLL_PROCESS_DATES {
    yyyymm year_month PK
    date payroll_process_date
  }
  SATELLITE_PROCESSING_RECORD {
    yyyymm process_year_month PK
    numeric satellite_id PK
  }
  SATELLITE_ROYALTY_DETAIL_TABLE {
    char status PK
    yyyymm year_month PK
    numeric satellite_id PK
  }
```

Note: MENU_CONTROL and ERROR_MESSAGES are single-purpose lookup files for
the screen (banner and message text); they are deliberately left out of the
relationship diagram because they participate in no business relationship
in this module.

---

## 3. Entity Definitions

Field lists below are limited to what this module provably uses. No DDS
source exists in this repository for the data files, so further fields, if
any, are unknown here.

### USER
| Field (business) | Meaning | Used in |
|---|---|---|
| user_id | The signed-in 5250 user id | SGM580 entry check |
| internal_user_number | Numeric id assigned by SGM580 | Key part of USER_SATELLITE_AUTH; parameter of the batch job |

### SATELLITE_MASTER (SFCMST)
| Field (business) | Meaning | Used in |
|---|---|---|
| satellite_id (PK) | 3-digit satellite id; 100 or above for satellites; below 100 belongs to the licensee family | Looked up by the id entered on screen |
| description | Satellite description | Displayed on screen once the id validates |

### USER_SATELLITE_AUTH (SFRUAL)
| Field (business) | Meaning | Used in |
|---|---|---|
| internal_user_number (PK part) | Which user | Combined key with the satellite id |
| satellite_id (PK part) | Which satellite the user may process | Combined key with the user number |

### TEACHER_PAYROLL_PROCESS_DATES (SGMTRD)
| Field (business) | Meaning | Used in |
|---|---|---|
| year_month (PK) | The month the payroll date applies to | Looked up with the CURRENT year/month |
| payroll_process_date | Date after which satellite monthly processing is blocked | Compared with today's date |

### SATELLITE_PROCESSING_RECORD (SFLPRD)
| Field (business) | Meaning | Used in |
|---|---|---|
| process_year_month (PK part) | The satellite month | Combined key with the satellite id |
| satellite_id (PK part) | The satellite | Combined key with the month |

Presence of a row means "already processed". The program source history
notes that fields were added to SFLPRD in 2005 (history codes 060516 and
200516); their meaning is not used by this module and is not documented
here.

### SATELLITE_ROYALTY_DETAIL_TABLE (SFRDTLL2)
| Field (business) | Meaning | Used in |
|---|---|---|
| status (PK part) | Record state; only status A (active) is looked up | Filter for the existence check |
| year_month (PK part) | The satellite month | Combined key |
| satellite_id (PK part) | The satellite | Combined key |

Presence of an active row means the month has data that can be processed.

### MENU_CONTROL (MENUCTL)
| Field (business) | Meaning |
|---|---|
| menu name / banner fields | Screen header content (record 1) |

### ERROR_MESSAGES (ERR)
| Field (business) | Meaning |
|---|---|
| message number 01 to 17 | Selects one of the 17 catalogue messages |
| message text (60 characters) | Displayed in red on the screen |

---

## 4. Relationship Descriptions

| Relationship | Type | Enforced by | Notes |
|---|---|---|---|
| USER to USER_SATELLITE_AUTH | one to many | program check (CHAIN SFRUAL) | A user may be granted many satellites; no row means no access to that satellite (error 14) |
| SATELLITE_MASTER to USER_SATELLITE_AUTH | one to many | program check | Grants reference satellites; the program does not verify the satellite exists in the master before the grant check (see Business Rules Wiki Quirk Q3) |
| SATELLITE_MASTER to SATELLITE_PROCESSING_RECORD | one to many | program check (CHAIN SFLPRD) | At most one run per satellite month is accepted |
| SATELLITE_MASTER to SATELLITE_ROYALTY_DETAIL_TABLE | one to many | program check (CHAIN SFRDTLL2) | Active rows are the monthly data payload |
| TEACHER_PAYROLL_PROCESS_DATES to SATELLITE_PROCESSING_RECORD | one to many (logical) | program gate (SGMTRD lookup) | Not a database relationship: the current month's payroll date gates every satellite run, regardless of which month is being processed (see Key Design Note KDN-2) |

No database-level foreign keys are evidenced in the staged source; all
relationships above are enforced by the program's CHAIN checks.

---

## 5. Key Design Notes

| ID | Note |
|---|---|
| KDN-1 | SFCMST, SFLPRD, SFRUAL and SFRDTLL2 are shared with the twin module 674 (Process Licensee Monthly Data, SFC707). The satellite id range (100 and above) separates satellite rows from licensee rows in the same files. |
| KDN-2 | The teacher payroll gate uses the CURRENT month's payroll date (the lookup is keyed on the system year/month, not the process year/month). A user processing a historical satellite month is still blocked once the current month's payroll date has passed. |
| KDN-3 | The interactive program is read-only by design: SFC776 performs six data file lookups (MENUCTL, SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTLL2) plus message retrieval from ERR, and writes nothing. All writes happen in the batch job SFC777JQ, whose source is not staged. |
| KDN-4 | The once-per-month rule (SFLPRD) is checked only after the run date/time validation has passed and before the data-existence check, so an invalid schedule reports error 2, 3, 4 or 5 before an already-processed month can ever report error 8. |
| KDN-5 | The derived royalty year/month is not stored by this module; it is computed for display and passed as a parameter to the batch job. |

---

## 6. Known Gaps And Migration Notes

| Gap | Impact |
|---|---|
| No DDS source for SFCMST, SFLPRD, SFRUAL, SFRDTLL2, SGMTRD, ERR | Field lists are inferred from program usage; full record layouts unknown |
| SFC777JQ (batch program) not staged in the repository | Which rows the batch creates in SFLPRD or other files, and how Trial vs Actual is recorded, is Unable to determine from source code |
| The work field used for the Nov/Dec royalty year (QYY) is not defined in the staged SFC776.RPG listing | The exact year source for November/December royalty months is Unable to determine from source code (Business Rules Wiki Quirk Q2) |
| MENU16 utility reads menu control code 8228 for the job queue name | The configured job queue is an operator setting, not source data |

---

## 7. Diagram File Index

| Figure | Format | Location |
|---|---|---|
| ERD (this document) | Mermaid erDiagram code block | Section 2, embedded above |

No raster diagram files are produced for this module set; the mermaid block
above is the single source of the ERD and is also embedded verbatim in
section 9A of the Functional Specification.

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-20 | First issue from staged source |

---

*End of ERD - SFC776 - Process Satellite Monthly Data*
