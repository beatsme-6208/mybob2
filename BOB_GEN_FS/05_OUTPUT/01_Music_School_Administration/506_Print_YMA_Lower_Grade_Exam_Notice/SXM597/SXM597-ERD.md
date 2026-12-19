# Print YMA Lower Grade Exam Notice
## Entity Relationship Diagram (Business View)

> **Module:** Print YMA Lower Grade Exam Notice (SXM597CL / SXM597)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDHL2, SXMSDD, SGMEXML1, SXMECA, TBLSTR, MENUCTL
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

The module is a read-only selection and print-submission screen. It does not
update any master data. The entities below are the database objects the
program reads, named by business term:

| Business Entity | Physical File | Role in Module |
|---|---|---|
| Exam Schedule Line | SXMSDHL2 | Source of the subfile: scheduled examination lines for a period |
| Schedule Detail | SXMSDD | Candidate-level detail; used for the candidate count per line |
| Exam Code | SGMEXML1 | Exam code master used to validate the entered exam code |
| Exam Code Detail | SXMECA | Exam code detail; carries exam category and base number |
| Table String | TBLSTR | Generic reference-table lookup (shared utility) |
| Menu Control | MENUCTL | User / session control record (shared utility) |

Field names are documented only where the staged RPG evidence confirms them.
All other fields of these files exist but are not documented here because the
staged source does not use them.

---

## 2. ERD Diagrams

### 2.1 Module ERD (mermaid source)

```mermaid
erDiagram
    EXAM_CODE ||--o{ EXAM_CODE_DETAIL : "carries detail"
    EXAM_CODE ||--o{ EXAM_SCHEDULE_LINE : "scheduled in period"
    EXAM_SCHEDULE_LINE ||--o{ SCHEDULE_DETAIL : "breaks down into"
```

---

## 3. Entity Definitions

### 3.1 Exam Schedule Line (SXMSDHL2)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam code, examination period, schedule line identifiers | used to key the subfile display |
| SXSSTS | Schedule status | value 'S' means the line is scheduled and shown in the subfile |
| (count source) | Candidate count | derived from Schedule Detail records, not stored here |

### 3.2 Schedule Detail (SXMSDD)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam code, examination period, schedule line | joins back to the Exam Schedule Line |
| SXDSTS | Detail status | value 'S' means the detail record is active and is counted as a candidate |

### 3.3 Exam Code (SGMEXML1)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam code | validated on input; unknown code raises ERR2 |

### 3.4 Exam Code Detail (SXMECA)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam code | second validity check (ERR8) |
| (category) | Exam category | must be one of 'LG', 'LP', 'AT' on this screen (ERR7); meaning of the code letters not defined in staged source |
| (base number) | Base number | drives the batch choice code: 101 maps to choice '3'; 100 / 102 / 103 map to choice '2' |

### 3.5 Table String (TBLSTR) and 3.6 Menu Control (MENUCTL)

Shared utility files. TBLSTR provides reference-table string lookups; MENUCTL
holds the user session / control record. Field-level detail is not documented
here as the staged source only uses them as standard lookups.

---

## 4. Relationship Descriptions

1. **Exam Code to Exam Code Detail** -- an exam code has detail attributes
   (category, base number). The module reads the detail to enforce the
   Lower-Grade category rule (ERR7) and to choose the batch variant (BT-2).

2. **Exam Code to Exam Schedule Line** -- an exam code is scheduled as one or
   more lines per examination period. Only lines with schedule status 'S' are
   listed.

3. **Exam Schedule Line to Schedule Detail** -- each schedule line breaks down
   into candidate-level detail records. The candidate count displayed on the
   line counts detail records with detail status 'S'.

---

## 5. Key Design Notes

- The module is strictly read-only on all entities; printing is delegated to
  SXM542 (individual) and SXM596CL (batch), neither of which is staged.
- Candidate count is computed, not stored: it is a live count of active detail
  records, so the subfile always reflects current data.
- Status flags on both the schedule line (SXSSTS) and the detail (SXDSTS)
  gate what is shown and counted; any other status value is invisible to this
  module.

---

## 6. Known Gaps and Migration Notes

- Exact physical key fields of SXMSDHL2, SXMSDD, SGMEXML1 and SXMECA are not
  used in the staged RPG text form available here; confirm against DDS before
  migration.
- SXM542 and SXM596CL (the print executors) are not staged: the notice layout
  and batch job behaviour are "Unable to determine from source code".
- The business meaning of the exam category codes LG / LP / AT and of the base
  numbers 100 / 101 / 102 / 103 is not defined in the staged source.
