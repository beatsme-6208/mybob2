# Print Teacher Token Rate Listing
## Entity Relationship Diagram (Business View)

> **Module:** Print Teacher Token Rate Listing (S602 / STC905)
> **Entry paths:** S602 menu calls STC905 directly (no CLP, no SBMPGM); S415 entry via SBMPGM (parameter 'STC905')
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, MENUCTL; printer file STC905RPO (staged member STC905RP)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

> **Provenance:** copied+adapted from the S415 set (415_Print_Teacher_Token_Rate_Listing); S-No metadata S415 -> S602; entry-path difference noted per batch rule 10.2. ERD content unchanged (same staged source).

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

Two database files and one printer file are involved. The module is a simple
read-and-print pipeline: the central entity is the **Teacher Token Pay Rate band**
(STCTPX), read in full; System Control (MENUCTL) supplies the header text; the
printer file defines the output layout.

| Business Entity | Physical Object | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Physical key: Unable to determine from source code (not staged) | Central -- full sequential scan, one detail line per record |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Report header centred name |
| Rate List Output | Printer file (declared STC905RPO; staged member STC905RP) | -- | n/a | HEADER / DETAIL / FOOTER formats, 132 columns |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Rate Bands and Report Output

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        numeric WorkingHoursFrom
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_OUTPUT {
        string ReportTitle
        string SubmitterUserId
        numeric RunDate
        numeric RunTime
        numeric PageNumber
        string EndMarker
    }
    TEACHER_TOKEN_PAY_RATE ||--o{ RATE_LIST_OUTPUT : "one detail line per band"
    SYSTEM_CONTROL ||--|| RATE_LIST_OUTPUT : "header text for"
```

> **Rendering note:** the relationships are runtime data flows in a batch job, not
> stored foreign keys. The submitter user id is read from the job's SDS, not from any
> file.

---

## 3. Entity Definitions

The STCTPX definition is NOT staged; fields are inferred from RPG usage only.

---

### 3.1 Teacher Token Pay Rate band (STCTPX)

**Purpose:** Read-only data source for the report. Every record becomes one detail
line.

> **Gap:** the STCTPX definition is not staged. Fields below are those provable from
> STC905.RPG usage. Full record layout and physical key: Unable to determine from
> source code.

| Business Field Name (report column) | Physical Field | Type | Notes |
|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | YYYYMMDD; converted to DD/MM/YYYY via DAT507 |
| End Date | STPEDT | Numeric 8,0 | YYYYMMDD; zero = open band; converted via DAT507 |
| Description | STPDSC | Character 40 | Printed in a 60-character field position |
| From Hours | STPFRH | Numeric 5,2 | Printed with EDTCDE(3) |
| To Hours | STPTOH | Numeric 5,2 | Printed with EDTCDE(3) |
| Incentive Rate % | STPRAT | Numeric 5,2 | Printed with '   .  %' edit word |

---

### 3.2 System Control (MENUCTL)

**Purpose:** Report header text only. Opened, chained on key 1, then closed at
startup. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Referenced by the PRTF HEADER via REFFLD(RMENUCTL/CTLCTR) |
| Remaining fields | CTLNAM, CTLSHT, CTLSCR | -- | Not used by this module |

---

### 3.3 Rate List Output (printer file, HEADER / DETAIL / FOOTER)

**Purpose:** Output layout definition (132-column SCS page size). The staged member
STC905RP was created as BIDEVPGM/STC905RP with text 'Teacher Token Incentive List';
the RPG declares the file as STC905RPO (see Known Gaps).

| Record Format | Content |
|---|---|
| HEADER | 'STC905', USERID (SDS 254-263), CTLCTR (centred), 'Date:' + SCDATE (DD/MM/YYYY), 'Time:' + TIME, 'Page:' + PAGNBR, rule lines, column headings (Effective Date / End Date / Description / From Hours / To Hours / Incentive Rate %) |
| DETAIL | WTPSDT (DD/MM/YYYY), WTPEDT (DD/MM/YYYY), WTPDSC (60A), WTPFRH, WTPTOH, WTPRAT ('   .  %') |
| FOOTER | '**** END OF REPORT ****' at column 55 |

---

## 4. Relationship Descriptions

All relationships are batch-job data flows; no database constraints exist.

| ID | From (Business Entity) | To (Business Entity) | Objects | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Token Pay Rate band | Rate List Output | STCTPX -> printer file | One-to-many (per run) | Confirmed | One DETAIL line per band; full scan, no filtering. |
| R-002 | System Control | Rate List Output | MENUCTL -> printer file | One-to-one (per run) | Confirmed | CTLCTR referenced by the HEADER format; run date from DATE10. |
| R-003 | Job SDS | Rate List Output | SDS 254-263 -> HEADER | Value read | Confirmed | Submitter user id printed on every header. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Full-scan report | SETLL *LOVAL + READ to EOF; no parameters, no filtering. |
| Runtime date conversion | Stored YYYYMMDD converted to DD/MM/YYYY per record via DAT507. |
| Header repetition | Indicator 01 (first-line/overflow) drives WRITEHEADER; re-issued on overflow and once more before the footer if an overflow is pending at EOF. |
| No audit data on the report | Created/updated audit fields of the bands are NOT printed -- only the six rate fields. |
| Read-only | No writes to any database file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Printer file name mismatch | RPG declares STC905RPO; staged PRTF member is STC905RP. | Recover the live printer object definition before re-hosting; Unable to determine from source code which name is live. |
| STCTPX not staged | Physical definition absent. | Field layout inferred from usage only. |
| SBMPGM not staged | Submission utility internals unknown. | Queue/output-queue selection undescribable from staging; affects the S415 entry only -- the S602 menu entry calls STC905 directly. |
| Zero end date rendering | Open bands pass zero through DAT507. | Printed rendering of open-band end dates unconfirmed. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: rate bands and report output (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC905 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.1 | December 2026 | Copied+adapted from S415 set for S602: S-No metadata S415 -> S602; entry-path difference noted (S602 direct menu call, no CLP/SBMPGM; S415 via SBMPGM) per batch rule 10.2. ERD entities and relationships unchanged. |

---

*End of STC905 ERD -- Business View v2.0*
*Physical field names for MENUCTL confirmed from local read of the staged source.
STCTPX layout inferred from STC905.RPG usage only (file source not staged).*
*Document standard: Business View v2 | December 2026*