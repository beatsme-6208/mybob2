# Active Teacher Listing
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document shows the entities involved in the Active Teacher Listing module
(STC651) in business terms, with the physical file name shown in parentheses. The
module is a report selection screen: it validates the printing month, the report title
and an optional (currently unused) schedule, then passes everything as job parameters
to the background report program STC652JQ. It reads one reference file (system
control), declares a second (GMBSE) that it never uses, and creates no work files.

All entity descriptions are traced to the staged source files (STC651CL.CLP,
STC651.RPG, STC651FM.DSPF). STC652JQ and the teacher data it reads are not in this
module's staged source; the report's internal data use is "Unable to determine from
source code."

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | Control number (1) | Screen header text; read once (open/chain/close), never updated |
| Base Reference | GMBSE (Not found) | Unknown (keyed file, never accessed) | Declared on the F-spec but never read; purpose "Unable to determine from source code" |
| Printing Request | (job parameters, no file) | User number + YYYYMM | The report scope and header text; carried entirely as SBMJOB parameters |
| Teacher Records | (carried by STC652JQ, not staged) | -- | The intended output scope of the background listing |

No selection work files exist in this module.

---

## 2. ERD Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"
    USER_SESSION ||--o{ TEACHER_RECORD : "the month scope of the background listing (produced by STC652JQ, not staged)"
    BASE_REFERENCE ||--o{ TEACHER_RECORD : "declared restriction - never used by this module (purpose undetermined)"

    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        n user_number
        n access_level
        n printing_year_month
        a report_title
        a remark_1
        a remark_2
    }
    TEACHER_RECORD {
        n teacher_number PK
        a teacher_name
    }
    BASE_REFERENCE {
        a purpose_undetermined
    }
```

---

## 3. Entity Definitions

### 3.1 System Control (MENUCTL)

**Purpose:** System-wide screen header data. Opened, chained once (control number 1)
and closed at program start; never updated.

| Field | Type | Business meaning |
|---|---|---|
| (control number) | 1N | Row key (1 = active header) |
| CTLCTR | 40A | Centre title displayed on screen row 1 |
| CTLSCR | 78A | Screen footer / instruction row |

### 3.2 Base Reference (GMBSE)

**Purpose:** Declared by the F-spec (externally described, keyed) but never chained,
read or written by the active code. No GMBSE definition exists in the staged source.
Its intended purpose -- presumably some kind of "base" restriction of the listing -- is
"Unable to determine from source code." The entity is shown with no confirmed
attributes.

### 3.3 Printing Request (job parameters)

**Purpose:** The complete request travels as six SBMJOB parameters -- user number
(5 chars), printing year/month (6 chars), Remark 1 (20), Remark 2 (20), Report Title
(60), and a blank 20-char sixth parameter of undetermined meaning. No file stores the
request.

| Parameter | Source Field | Meaning |
|---|---|---|
| 1 | &INNBRC (INNBR) | Requesting user number |
| 2 | &YYMMC (YYMM) | Printing year/month (YYYYMM) |
| 3 | &R1 | Remark 1 (optional) |
| 4 | &R2 | Remark 2 (optional) |
| 5 | &TLC (TL) | Report Title (mandatory) |
| 6 | &X1 | Blank, unused; meaning "Unable to determine from source code" |

### 3.4 Teacher Records (carried by STC652JQ, not staged)

**Purpose:** The background report STC652JQ produces the active teacher listing for
the passed month and user. STC652JQ and the file(s) it reads are not in this module's
staged source; the entity is shown to record the intended output scope of the report,
not as a file accessed by STC651.

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| System Control | User Session (screen) | One header row drives the screen | Chained once at start; file closed before the screen loop |
| User Session | Teacher Records (report) | One month scope per job | Month, user number, title and remarks are passed to STC652JQ via SBMJOB; rows are produced by the background job, not this module |
| Base Reference | Teacher Records | Intended (declared) restriction | The F-spec exists but no code references the file; no data actually flows |

---

## 5. Key Design Notes

1. **No master data is updated.** The module only chains MENUCTL once.
2. **No work files.** The request travels entirely as job parameters (the cleanest
   submission pattern in the family, shared with STC597).
3. **MENUCTL is closed before the screen loop.**
4. **GMBSE is dead weight.** A keyed F-spec that is never used and not staged -- a
   migration candidate for removal once confirmed unused in the live source.
5. **The schedule is cosmetic in the staged source.** Validated on screen but absent
   from the active SBMJOB parameter list.

---

## 6. Known Gaps and Migration Notes

| Area | Note |
|---|---|
| STC652JQ not staged | The report program that consumes the parameters is not in the staged source; its files and layout cannot be documented. |
| GMBSE not staged | The declared base reference has no staged definition; its key and fields cannot be documented. |
| Teacher entity inferred | The TEACHER_RECORD entity represents the report's intended output; the physical file was not verified for this module. |
| 6th parameter unknown | The trailing blank parameter passed to STC652JQ has no documented meaning. |
| Migration | Remove the dead GMBSE F-spec and dead schedule (or wire it through); keep the parameter-based request pattern; add job queue/name and confirmation to the submission. |

---

## Diagram File Index

| Figure | File | Source | Status |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | mermaid block in section 2 (this document) | To be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD built from staged source (STC651 batch S340) |

---

*End of STC651 ERD (Business View v2.0)*
*Entities traced to local source: STC651.RPG F-specs and CLP parameter list*
*Document standard: Business View v2 | December 2026*
