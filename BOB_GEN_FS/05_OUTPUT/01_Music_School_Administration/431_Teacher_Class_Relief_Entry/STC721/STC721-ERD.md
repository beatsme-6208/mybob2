# Teacher Class Relief Entry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class Relief Entry (STC721CL / STC721)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, MENUCTL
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

The STC721 module itself touches only two database files: the Leave Application master
(STCAPL, read-only) and the System Control file (MENUCTL). The relief entry detail
program STC722 (not staged) is where the wider relief data model comes in; those
entities are shown as dashed context only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Leave Application | STCAPL | SCSRC | Application Number | Validated on Accept / after search: existence + status not 'V' |
| System Control | MENUCTL | CTLSRC | (chained at start-up) | Screen header/footer control text |
| Class Relief Entry Detail | (via STC722) | -- | Application Number + teacher | Not staged -- context only |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Leave Application Selection

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        numeric StartDate
        numeric EndDate
        string Status
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    CLASS_RELIEF_ENTRY {
        numeric ApplicationNumber FK
        numeric TeacherNumber FK
    }
    LEAVE_APPLICATION ||--o{ CLASS_RELIEF_ENTRY : "covered by relief entry"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

> **Rendering note:** CLASS_RELIEF_ENTRY is a logical context entity for the detail
> processing performed by STC722, whose files are not staged. Its attributes shown here
> are the two values STC721 passes to STC722 (application number, teacher number); the
> full structure is "Unable to determine from source code."

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, key designation, and a note. Fields marked "Unable to determine from source
code" are not provable from this module's staged sources.

---

### 3.1 Leave Application (STCAPL)

**Purpose:** Header record of a teacher leave application. STC721 reads this file only
(chain by application number) to validate the number entered or searched.

Fields proven by STC721 source:

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | Key; the value entered/searched and chained |
| Status | SAPSTS | Character 1 | 'V' = VOIDED blocks relief entry |

Additional fields proven by the sibling module STC772's staged source (Teacher Leave
Application Day) and cited here for context:

| Field | Physical Field | Type (inferred) | Business meaning |
|---|---|---|---|
| Teacher Number | SAPTC# | Numeric 5,0 | Teacher on leave |
| Leave Type | SAPLVT | Character 2 | Type applied |
| Day/Hour Flag | SAPLDH | Character 1 | Day or hour-based application |
| Start / End Date | SAPSDT / SAPEDT | Numeric 8,0 | Leave period (YYYYMMDD) |
| Days Applied | SAPTHR | Numeric 3,0 | Calendar days applied |

Complete layout: Unable to determine from source code (STCAPL record definition is not
staged).

---

### 3.2 System Control (MENUCTL)

**Purpose:** Central screen control text. Chained at start-up; the display file
references its control fields.

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

Complete layout: Unable to determine from source code.

---

## 4. Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Teacher's leave application | STCMST (context) -> STCAPL | One-to-many | Application header carries a teacher number (proven by STC772 source); STC721 does not read the teacher master |
| R-002 | Leave application -> class relief entry | STCAPL -> (STC722 files, not staged) | One-to-many (one application, many affected classes) | STC721 passes the application number to STC722; detail files unable to determine from source code |
| R-003 | System control -> screen | MENUCTL -> STC721FM | Reference | CHAIN MENUCTL at start-up; REFFLD on the display file |

---

## 5. Key Design Notes

- STC721 is a **selector screen**: it holds no relief data and writes nothing. The only
  database interaction is a read (chain) of STCAPL.
- The status check is a single-character test ('V'); any other status value (including
  blank) is treated as eligible -- the source does not whitelist specific active
  statuses.
- The teacher number forwarded to STC722 comes from the authentication step (SGM580),
  not from a screen field, so relief entry is always tied to the logged-in user.

---

## 6. Known Gaps and Migration Notes

- STCAPL's record definition is not staged; the full field layout cannot be migrated
  from this module alone (use the STC772/STC741 module documents for cross-references).
- STC720 (search) and STC722 (relief entry detail) are not staged -- any entities they
  read or write are unknown here.
- MENUCTL layout is not restated here; see any SGM5xx module ERD for the shared
  system control entity.

---

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately (mermaid source in BR Wiki section 5) |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately (mermaid source in FS section 20) |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately (mermaid source in FS section 19) |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source above and in FS section 12) |

---

## Version History

| Version | Date | Author | Change |
|---|---|---|---|
| 2.0 | December 2026 | Reverse-engineering batch S401-S450 | Initial Business View v2 ERD from staged sources (STC721.RPG, STC721CL.CLP, STC721FM.DSPF) |