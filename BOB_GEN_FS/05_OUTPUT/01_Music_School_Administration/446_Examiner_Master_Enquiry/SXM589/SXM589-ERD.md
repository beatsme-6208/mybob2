# Examiner Master Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Master Enquiry (SXM589CL / SXM589 -- controller only)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** WRKPAS, WRKPASL1, MBRROLL (none staged)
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

Only the controller SXM589CL is staged for this module. The entities below are the three
database objects the controller and its member utility touch. The data actually queried
by the enquiry (inside SXM543) is unknown because SXM543 is not staged.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Pass Work File | WRKPAS | Unable to determine from source code | Unknown (file not staged) | Work file overridden to a private member per run |
| Examiner Pass Work File View | WRKPASL1 | Unable to determine from source code | Unknown (logical file not staged) | Logical file over WRKPAS; same private member |
| Member Counter | MBRROLL | Unable to determine from source code | Member number (per MBRGET.rpg) | Counter file used by MBRGET to mint unique member names |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). No attributes are provable for any of these entities
> from the staged sources; the diagram therefore shows structure only.

---

### Figure 4 -- Core Structure: Private Work Members and Member Counter

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_PASS_WORK_FILE {
        string UnknownLayout "layout not staged"
    }
    EXAMINER_PASS_WORK_FILE_VIEW {
        string UnknownLayout "logical view, layout not staged"
    }
    MEMBER_COUNTER {
        numeric MemberNumber "sequential counter value"
    }
    EXAMINER_PASS_WORK_FILE_VIEW ||--|| EXAMINER_PASS_WORK_FILE : "member view over WRKPAS member"
    MEMBER_COUNTER ||--o{ EXAMINER_PASS_WORK_FILE : "mints private member names via MBRGET"
```

> **Rendering note:** the view-to-work-file line reflects the confirmed ADDLFMBR call
> (ADDLFM FILE(WRKPASL1) MBR(member) DTAMBRS((WRKPAS member))). The counter line reflects
> the MBRGET/MBRROLL mechanism confirmed from the staged MBRGET.rpg source. All entity
> contents are Unable to determine from source code.

---

## 3. Entity Definitions

### 3.1 Examiner Pass Work File (WRKPAS)

**Purpose:** Work file used by the enquiry. Each run of SXM589CL adds a private member
(ADDMBR), overrides the file to that member, lets SXM543 work against it, then deletes
the member (ZAPMBR).

> **Gap:** the WRKPAS file definition is not staged. Fields, key, and record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| All fields | Unable to determine from source code | -- | -- | File definition not staged |

### 3.2 Examiner Pass Work File View (WRKPASL1)

**Purpose:** Logical file over WRKPAS. Confirmed relationship: each private member of
WRKPAS gets a matching member in WRKPASL1 via ADDLFMBR (DTAMBRS points at the WRKPAS
member). Also overridden and zapped by the controller.

> **Gap:** the WRKPASL1 definition is not staged. Fields, key, and select/omit rules:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| All fields | Unable to determine from source code | -- | -- | File definition not staged |

### 3.3 Member Counter (MBRROLL)

**Purpose:** Counter file accessed by the shared utility MBRGET (staged in
`01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg`). MBRGET chains MBRROLL, increments the
counter, and returns a member name built as 'M' followed by the number (writing a new
record when the chain misses, updating when it hits).

> **Gap:** the MBRROLL file definition is not staged; only the utility's usage is
> confirmable.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Member counter value | Unable to determine from source code | Numeric (inferred) | Key (inferred) | Used to mint unique member names 'M' + nnnnnnn |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Pass Work File View | Examiner Pass Work File | WRKPASL1 -> WRKPAS | One-to-one (member view) | Confirmed | ADDLFMBR creates the WRKPASL1 member over the WRKPAS member (DTAMBRS). |
| R-002 | Member Counter | Examiner Pass Work File | MBRROLL -> WRKPAS (and WRKPASL1) | n/a (naming mechanism) | Confirmed | MBRGET reads/increments MBRROLL and returns a unique member name used for the private members. |
| R-003 | (SXM543 enquiry data) | (unknown) | Unknown | Unknown | Not determinable | The enquiry program SXM543's own file access is Unable to determine from source code (program not staged). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Private-member concurrency pattern | Every run mints a unique member name, overrides WRKPAS/WRKPASL1 to it, and deletes it afterwards. This isolates concurrent users but leaves orphans if a run fails abnormally (no error handler in SXM589CL). |
| Fixed call parameter | SXM543 is always called with 99999999. In sibling program SXM546 this value is the "no examiner specified" sentinel; SXM543's own interpretation is not determinable from staged source. |
| No authorisation | The controller performs no SGM580 or user check. |
| Clean-up order | DLTOVR *ALL, then ZAPMBR on WRKPASL1, then ZAPMBR on WRKPAS (logical member removed before the physical member). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Enquiry program not staged | SXM543 (and SXM543CL) are absent from staging; all enquiry data entities are unknown. | The central data of this module cannot be modelled from staging alone. |
| Work file definitions not staged | WRKPAS, WRKPASL1, MBRROLL have no staged definitions. | Layouts must be recovered from the live system before migration. |
| Member utility library unconfirmed | MBRGET, ADDMBR, ZAPMBR are marked "Not found" per batch rules (local copies exist in _SUBPROGRAMS but library attribution is unconfirmed). | Dependency inventory must be completed on the live system. |
| No database-level integrity | All behaviour is procedural; nothing in the staged source constrains the work data. | Data-integrity risk if members are misused. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Private work members and member counter (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM589 (controller-only staged source) |

---

*End of SXM589 ERD -- Business View v2.0*
*Confirmed from local staged sources: SXM589CL.CLP, MBRGET.rpg, ADDMBR.clp, ADDLFMBR.clp, ZAPMBR.clp*
*Document standard: Business View v2 | December 2026*