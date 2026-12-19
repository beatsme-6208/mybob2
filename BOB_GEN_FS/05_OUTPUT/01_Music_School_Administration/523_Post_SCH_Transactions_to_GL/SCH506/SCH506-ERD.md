# Post SCH Transactions to G/L
## Entity Relationship Diagram (Business View)
> **Module:** Post SCH Transactions to G/L (SCH506CL / SCH506, with batch companion SCH506JQ) -- S523
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHGLI (incl. alias key SCHGLIL1), MENUCTL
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
| School Transaction Wave Definition | SCHGLI (alias key SCHGLIL1) | Transaction type (SCHGLIL1 keyed by wave + type) | Read-only: wave existence check and wave search fill-in |
| Menu Control | MENUCTL | -- | Read: screen header text |
| G/L Journal Interface Member ("gljent") | Not staged | Unable to determine from source code. | Created by the un-staged posting engine SCH507 in the batch job; no staged program of this module references its physical file |

Note: SCHGLIL1 is not a separate file -- it is an alias keyed view (KRENAME RSCHGLI in the
F-spec) of SCHGLI used for the wave-by-number existence check.

No file is written by any staged program of this module. All writes (the G/L journal
members) are performed by the un-staged SCH507 inside the SCH_GL_INT batch job.

## 2. ERD Diagrams

### Figure 4 -- Post SCH Transactions to G/L entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_GL_TXN_WAVE {
        string TransactionType PK
        string TransactionWaveNo PK
        string WaveDescription
    }
    GL_JOURNAL_MEMBER {
        string MemberName
        string WaveNumber
        string TransactionDateRange
    }
    SCHOOL_GL_TXN_WAVE }o--o{ GL_JOURNAL_MEMBER : "posting run creates journal per wave"
```

## 3. Entity Definitions

### 3.1 School Transaction Wave Definition (SCHGLI / SCHGLIL1)

| Field | Type | Business meaning |
|---|---|---|
| SCHTYP | char(2) | Transaction type (primary key of SCHGLI) |
| SCHBCH | numeric(2,0) | G/L batch wave number (SCHGLIL1 keys on this, plus type) |
| SCHDSC | char(30) | Wave description |

Read-only here; maintained by the companion module S521 (SCH500). The wave number entered
on the prompt screen (blank = all waves) is existence-checked against the SCHGLIL1 alias
key when non-zero.

Field layout inferred from program usage in SCH506.RPG; the physical file definition is
not staged.

### 3.2 G/L Journal Interface Member ("gljent")

The batch job SCH_GL_INT runs SCH506JQ, which calls SCH507. Per the SCH506JQ comment,
SCH507 "create[s] a gljent member for each wave". SCH507 is not staged, so:

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | Member naming pattern, journal file, field layout and transaction selection are all in the un-staged SCH507 |

### 3.3 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on the prompt screen.

## 4. Relationship Descriptions

- The posting run (wave selection + transaction date range) selects one or more
  **School Transaction Wave Definition** records; the un-staged posting engine then
  produces a **G/L Journal Interface Member** for each selected wave.
- The wave number on the prompt screen, when non-zero, must reference a wave definition
  (existence checked via the SCHGLIL1 alias key); a miss raises error 01 "Invalid Wave
  entered."
- All relationships are application-enforced only; no database-level constraints exist in
  the staged source.

## 5. Key Design Notes

- The staged programs of this module are strictly read-only on database files: SCHGLI is
  chained for validation, MENUCTL for the header.
- The actual data-producing side of the module (the journal members) sits entirely in the
  un-staged SCH507, invoked through the SCH_GL_INT batch job (SCH506JQ).
- The prompt screen holds no persistent state of its own: wave, dates and run-at values
  are returned to the CLP as parameters and consumed by the batch job only.

## 6. Known Gaps and Migration Notes

- SCHGLI physical definition is not staged; field types are inferred from program usage.
- The G/L journal file, member naming pattern and journal layout produced by SCH507 are
  "Unable to determine from source code." (SCH507, SCH501 and GETJQ are not staged.)
- The downstream consumers of the gljent members (general ledger posting batch) are
  outside this module's staged source.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S523) |

---
*End of SCH506 ERD -- Business View v2.0*
