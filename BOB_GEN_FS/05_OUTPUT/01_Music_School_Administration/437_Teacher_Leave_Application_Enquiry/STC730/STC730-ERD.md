# Teacher Leave Application Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** Teacher Leave Application Enquiry (STC730CL / STC730)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCMST, STCAPL (via STCAPLL2), STCLVT, STCETL (via STCETLL2), MENUCTL, SAPSTS, SAPLVT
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
| Teacher Master | STCMST | Teacher number | Existence check; identity and quit date |
| Leave Application | STCAPL (logical STCAPLL2) | Application number (teacher-keyed logical) | Enquiry result set -- applications listed per teacher |
| Leave Type Master | STCLVT | Leave type | Description for the leave-type filter |
| Leave Entitlement Balance | STCETL (logical STCETLL2) | Category + teacher + period | Current-month balance totals (HL, MC) |
| Menu Control | MENUCTL | Control record | Menu strip |
| Application Status Table | SAPSTS | Status code | Status filter values and validation |
| Leave Type Table | SAPLVT | Leave type | Leave-type filter list |

## 2. ERD Diagrams

### Figure 4 -- Teacher Leave Application Enquiry (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER_MASTER ||--o{ LEAVE_BALANCE_RECORD : "accrues"
    LEAVE_TYPE_MASTER ||--o{ LEAVE_APPLICATION : "classifies"
    LEAVE_TYPE_TABLE ||--o{ LEAVE_TYPE_MASTER : "matches code of"
    STATUS_TABLE ||--o{ LEAVE_APPLICATION : "sets status of"
    TEACHER_MASTER {
        string TeacherNumber "search key"
        string TeacherName "resolved via name lookup"
        date QuitDate "shown on screen"
    }
    LEAVE_APPLICATION {
        string ApplicationNumber "listed as App number"
        string TeacherNumber "setll key via logical"
        string LeaveType "filterable, shown"
        date StartDate "filterable, shown"
        date EndDate "shown"
        time StartTime "shown"
        decimal AppliedHours "shown with 2 decimals"
        string HoursOrDay "H shows Hour, D shows Day"
        string Status "filterable, shown"
        string Remark "shown as Reason"
    }
    LEAVE_BALANCE_RECORD {
        string Category "HL or MC"
        string TeacherNumber "read key part"
        string EffectiveFromYearMonth "period start"
        string EffectiveToYearMonth "period end"
        decimal Balance "summed for current month"
    }
    LEAVE_TYPE_MASTER {
        string LeaveType "key"
        string Description "shown for filter"
    }
    STATUS_TABLE {
        string StatusCode "filter value, validated"
    }
    LEAVE_TYPE_TABLE {
        string LeaveType "filter list value"
    }
```

## 3. Entity Definitions

### 3.1 Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | Search key; validated for existence |
| Teacher name | Text | Resolved via SST508 name lookup for display |
| Qualifying/quit date | Numeric date | Converted YMD to DMY and shown ("Quit Date") |

### 3.2 Leave Application (STCAPL, accessed via logical STCAPLL2)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Read position key on the logical (SETLL/READE) |
| Application number | Numeric | Shown as "App#"; passed to the detail program |
| Leave type | Char (2) | Filterable; shown on the row |
| Application start date | Numeric date | Filterable (start-date-from); shown as Start Date |
| Application end date | Numeric date | Shown as End Date |
| Application start time | Numeric (4) | Shown as STime (HH:MM edit) |
| Applied hours | Numeric | Shown with two decimals (format amended 07 Jan 2022) |
| Hours/day indicator | Char | 'H' = Hour, 'D' = Day; converted for display |
| Status | Char (1) | Filterable (validated against SAPSTS); shown on the row |
| Remark | Char | Shown as "Reason" |

### 3.3 Leave Entitlement Balance (STCETL, accessed via logical STCETLL2)

| Field | Type | Business meaning |
|---|---|---|
| Balance category | Char (2) | 'HL' or 'MC'; the two totals shown as "Bal HL/MC AsAtNow" |
| Teacher number | Numeric | Read key part with category |
| Effective period start/end (YYYYMM) | Numeric | Record counts only when it covers the current system month |
| Balance | Numeric | Accumulated into the category total (hours) |

### 3.4 Leave Type Master (STCLVT)

| Field | Type | Business meaning |
|---|---|---|
| Leave type | Char (2) | Chained from the filter value |
| Description | Text (35) | Shown beside the leave-type filter |

### 3.5 Status Table (SAPSTS) and Leave Type Table (SAPLVT)

| Field | Type | Business meaning |
|---|---|---|
| Status code / leave type | Char | Filter values; '?' triggers list retrieval (TBLF03) |
| Description | Text (35) | Status description shown on screen (via TBLF04) |

## 4. Relationship Descriptions

- A **Teacher** has many **Leave Applications**; the enquiry positions the application
  logical at the teacher number and reads forward.
- Each **Leave Application** carries a **Leave Type** classified by the Leave Type Master and
  a **Status** classified by the SAPSTS table.
- A **Teacher** has many **Leave Balance Records**; only records whose effective period
  covers the current month contribute to the displayed HL and MC totals.

## 5. Key Design Notes

- The application logical STCAPLL2 is teacher-keyed, so the result list is inherently
  per-teacher; there is no cross-teacher listing.
- Balance retrieval is a full scan of the teacher's entitlement records, filtered in program
  logic by month range -- not by key.
- Two filter-description mechanisms coexist: table services (SAPSTS via TBLF04) and a master
  file (STCLVT chain) for the leave type.

## 6. Known Gaps and Migration Notes

- Physical DDS/LF definitions for STCAPL, STCETL, STCLVT are not staged; field meanings are
  inferred from program usage. Full layouts: "Unable to determine from source code."
- The business meaning of categories 'HL' and 'MC' is not defined in staged source.
- STC731 (detail viewer) and SST508 (name lookup) are not documented here; STC731 is not
  staged at all.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources |