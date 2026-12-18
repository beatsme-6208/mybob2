# Maintain Tchr Quit/Rejoin Remarks
## Entity Relationship Diagram (Business View)

> **Module:** Maintain Tchr Quit/Rejoin Remarks (STC693CL / STC693)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMSA, STCMST, MENUCTL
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

Three database files are accessed by the STC693 module. The central entity is the
**Teacher Quit/Rejoin Remarks** record (STCMSA), which this module existence-checks
only; the actual maintenance (writes) is performed by the hand-off program STC694
(source not staged). The other files are read-only reference stores used for
teacher validation, name resolution, and the screen header.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Quit/Rejoin Remarks | STCMSA | SCSRC | Teacher Number (chained; file definition not staged) | Central entity of the feature -- existence-checked by STC693; written by STC694 (not staged) |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Validation of teacher number; source of the three name parts |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). The physical file name appears only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

---

### Figure 4 -- Core Structure: Quit/Rejoin Remarks And Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_QUIT_REJOIN_REMARKS {
        numeric TeacherNumber FK
        string Remarks "fields not staged -- Unable to determine"
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o| TEACHER_QUIT_REJOIN_REMARKS : "has at most one remarks record"
    SYSTEM_CONTROL ||--o{ TEACHER_QUIT_REJOIN_REMARKS : "screen header for"
```

> **Rendering note:** the STCMSA record layout is not staged, so the entity shows
> only the Teacher Number (proven by the chain usage) and a placeholder for the
> remark fields. The write side of the relationship (STC694 updating the record)
> is outside the staged sources.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, key designation, and a note. Fields marked "Unable to determine from source
code" are not provable from the staged sources.

---

### 3.1 Teacher Quit/Rejoin Remarks (STCMSA)

**Purpose:** The record holding a teacher's quit/rejoin remarks. STC693 performs an
existence check on it only (chained by teacher number); STC694 performs the actual
maintenance (not staged).

> **Gap:** the STCMSA physical file source is not staged. The fields below are
> those provable from STC693.RPG usage only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chained key) | Numeric 5,0 (from the TCHNUM 5,0 chain) | Key 1 (inferred) | References Teacher Master (STCMST) |
| (remark fields) | Unable to determine from source code | -- | -- | Maintained by STC694 (not staged) |

Key note: the program chains the file by teacher number and treats a missing
record as a terminal error ("Teacher has no Quit/Rejoin Remarks to maitain !"),
which implies at most one record per teacher is expected. The physical key
definition is inferred from this usage; the file definition itself is not staged.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number and resolve the display name (three name parts assembled by
SST508).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Chained for validation |
| First Name | STFNAM | Char 12 | -- | Name part 1 for SST508 |
| Middle / Last Name | STLNAM | Char 16 | -- | Name part 2 for SST508 |
| Other Name | STONAM | Char 16 | -- | Name part 3 for SST508 |

(Staged layout: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf)

---

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and the screen title (CTLSCR)
shown on the entry screen. Chained at program start-up with a silent failure
indicator; no writes.

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf)

---

## 4. Relationship Descriptions

| ID | Source Entity | Target Entity | Physical Path | Cardinality | Status | Evidence |
|---|---|---|---|---|---|---|
| R-001 | Teacher Master | Teacher Quit/Rejoin Remarks | STCMST -> STCMSA | One-to-at-most-one, read in this module (written by STC694) | Confirmed for the read side | STC693 chains the Teacher Master by Teacher Number for validation, then chains the Remarks file by the same number; a missing remarks record terminates the entry with an error. The write side (STC694) is not staged. |
| R-002 | System Control | (screen header) | MENUCTL | n/a (screen header) | Confirmed | The entry screen displays the centred system name and screen title from System Control, chained at start-up with a silent failure indicator. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Existence gate, not a maintainer | STC693 opens every file read-only; the module's data effect is limited to validating that the teacher and the remarks record exist before handing over to STC694. |
| One remarks record per teacher expected | The single-record existence check (chain by teacher number) implies the remarks file carries at most one record per teacher; whether this is enforced by a database key cannot be confirmed (file definition not staged). |
| No browse structure in this module | The screen declares roll keys but the program has no handlers; no sequential file access occurs in STC693. |
| Hand-off carries identity | The authenticated internal user number (from SGM580 in the controller), the teacher number, and the resolved name are the hand-off to STC694; STC693 itself writes no audit. |
| Name resolution is display-only | The three teacher name parts are assembled into a 40-character display name by the shared program SST508; the name is passed onward to STC694. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMSA file definition not staged | The physical file source for the central entity is absent from staging. Full layout, key definitions, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| STC694 (write side) not staged | All writes to the central entity are performed by STC694, whose source is not staged; update rules, validation, and audit stamping of the remarks cannot be confirmed. | Migration risk -- the write half of this feature is undocumented |
| No database-level referential integrity confirmed | R-001 is application-enforced (and the file key itself cannot be confirmed). Direct database operations can create remarks records with invalid teacher references. | Data integrity risk |
| Shared lookups and date utilities | SST508, STC501, DATE10 are external shared programs required for name resolution, search, and date display. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Quit/Rejoin Remarks and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\`
> folder once the image has been rendered from the Mermaid source above.

---

*Document standard: Business View v2 | Source session: December 2026*
*Field names and types traced to staged source: STC693.RPG plus staged reference layouts (STCMST.pf, MENUCTL.pf); STCMSA usage from STC693.RPG chain only*
