# Print Lic/Sat Tchr Token Rate List
## Entity Relationship Diagram (Business View)

> **Module:** Print Lic/Sat Tchr Token Rate List (SFC819, S-No S603, called directly from the print menu; sister entry S418 submits the same program via SBMPGM)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, MENUCTL (read); SFC819RP (printer file, output)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Two database files are read by the SFC819 report program; the third artifact is the
spooled report itself.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| LIC/SAT Token Pay Rate Record | SFCTPX | SCSRC | Keyed file; read sequentially from the lowest value (full definition not staged) | Central -- every record prints as one detail line |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Report header system name |
| Token Rate List Report | SFC819RP | (printer file, output) | n/a | HEADER / DETAIL / FOOTER spooled output, 132 columns |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Rate Listing Data and Report Output

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric IncentiveRatePercent
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_REPORT {
        string ReportTitle
        date RunDate
        time RunTime
        numeric PageNumber
        string SubmittedByUser
        string EffectiveDatePrinted
        string EndDatePrinted
        string DescriptionPrinted
        string HoursFromPrinted
        string HoursToPrinted
        string RatePercentPrinted
    }
    TOKEN_PAY_RATE ||--o{ RATE_LIST_REPORT : "printed as one detail line"
    SYSTEM_CONTROL ||--|| RATE_LIST_REPORT : "header system name for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data type,
and a note. Fields marked "Unable to determine from source code" are not provable from
the staged sources.

---

### 3.1 LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** The data being printed. Each record is one effective-dated pay rate for
the LIC/SAT teacher token incentive scheme. SFC819 reads the file sequentially from the
lowest value; there is no keyed access and no filtering.

> **Gap:** the SFCTPX physical file source is not staged. The fields below are the ones
> used by SFC819, inferred from field names and report column labels. Full record
> layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | -- (sequential read) | Stored YYYYMMDD; converted to DD/MM/YYYY for print via DAT507 |
| End Date | SFPEDT | Numeric 8,0 | -- | Zero = open-ended validity; converted the same way |
| Description | SFPDSC | Character | -- | Printed as 60 characters |
| From Hours | SFPFRH | Numeric 5,2 | -- | Working hours band start |
| To Hours | SFPTOH | Numeric 5,2 | -- | Working hours band end |
| Incentive Rate % | SFPRAT | Numeric 5,2 | -- | Printed with a % sign (EDTWRD ' . %') |

---

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name printed on the report header. Chain on
key 1. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Referenced by the printer file HEADER record (REFFLD) |

---

### 3.3 Token Rate List Report (SFC819RP)

**Purpose:** The spooled report (printer file, 132 columns, *SCS device; text 'Lic/SAT
Teacher Token Incentive List'). Three record types:

| Record | Content |
|---|---|
| HEADER | Program name 'SFC819'; system name (CTLCTR from MENUCTL); 'Date:' + run date (SCDATE, DD/MM/YYYY); 'Time:' + TIME; 'Page:' + page number; submitting user profile name (USERID); title 'Licensee/Satellite Teacher Token Incentive Rate List'; column headings: Effective Date / End Date / Description / From Hours / To Hours / Incentive Rate % |
| DETAIL | WFPSDT (effective date), WFPEDT (end date), WFPDSC (description, 60 chars), WFPFRH (from hours), WFPTOH (to hours), WFPRAT (rate %, with % edit) |
| FOOTER | '**** END OF REPORT ****' centred |

---

## 4. Relationship Descriptions

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LIC/SAT Token Pay Rate Record | Token Rate List Report | SFCTPX -> SFC819RP DETAIL | One-to-one per run | Confirmed | Every rate record read produces exactly one printed detail line; no filtering, no grouping, no totals. |
| R-002 | System Control | Token Rate List Report | MENUCTL -> SFC819RP HEADER | One-to-one per page | Confirmed | The header line references the System Control centred name; one header per page (plus the initial header). |
| R-003 | Job submitter | Token Rate List Report | SDS -> SFC819RP HEADER | One-to-one per run | Confirmed | The submitting job's user profile name (SDS positions 254-263) is printed on the header. No check is performed on this user. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Whole-file print | SETLL at *LOVAL then sequential READ to end -- the report always contains every rate record. |
| No parameters | SFC819 has no parameter list; the S603 menu calls it directly with no data (the S418 entry submits "CALL SFC819" via SBMPGM). |
| Overflow-driven headers | Indicator 01 pends a header write; it is written at start (pending), on overflow, and before the footer if still pending (zero-record case). |
| Dates converted at print time | All dates are printed DD/MM/YYYY via DAT507; stored form is YYYYMMDD. |
| Read-only databases | MENUCTL and SFCTPX are opened IF; the only write target is the printer file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPX file definition not staged | Full layout, key definition, and record length cannot be confirmed. | Migration risk -- recover or rebuild from the live system |
| Zero end-date print form | The printed representation of an open-ended end date (stored zero) depends on DAT507 run-time behaviour; not provable from this module's source. | Verify on live system |
| Reused template naming | Staged folder name reflects a "New Fee Req Payment" template; report content and title are the LIC/SAT rate list. | Cosmetic / migration confusion |
| SBMPGM environment dependencies (S418 entry only) | The sister entry S418 resolves queues via GETQJ and on LDA positions 501/511 (job name default and job-queue override). The S603 direct entry has no such dependencies. | Deployment dependency on CTLSRC utilities and LDA setup, if the S418 entry is also migrated |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Rate listing data and report output (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SFC819 from staged source; business-term entity names per Business View v2 mandate (S418 batch) |
| 2.0 | December 2026 | Copied+adapted from the S418 set for S-No S603; entry point updated to direct menu call (same selection and report logic) |

---

*End of SFC819 ERD -- Business View v2.0*
*Provenance: copied+adapted from the S418 document set for S-No S603; entry point updated to direct menu call (same selection and report logic as the S418 SBMPGM entry)*
*Field and record names confirmed from local reads of staged sources: SFC819.RPG, SFC819RP.PRTF*
*SFCTPX layout inferred from RPG usage (file source not staged)*
*Document standard: Business View v2 | December 2026*