# Teacher General Comments Entry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher General Comments Entry (STC681CL / STC681)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** SGMCOM, STCMST, TBLSTR, SCHUALL1, MENUPRL2, MENUCTL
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| General Comment | SGMCOM | Comment Class + Teacher Number + Comment Type (+ sequence within key) | Central -- read/listed here; created/amended by STC682 |
| Teacher Master | STCMST | Teacher Number | Read -- teacher existence and name parts |
| School Master | TBLSTR | School Number | Read -- school short name on each comment row |
| School User Level | SCHUALL1 | User Number + flag | Read -- acting user's default school |
| Comment Creator Mapping | MENUPRL2 | Creator ID | Read -- creator name for each comment |
| System Control | MENUCTL | Position 1 | Read -- screen header text |

---

## 2. ERD Diagrams

### Figure 1 -- Comment Listing Structure

> **Figure 1 -- Comment Listing Structure**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GENERAL_COMMENT {
        char CommentClass
        num TeacherNumber FK
        char CommentType
        num SchoolNumber FK
        num CreatedDate
        char CreatorId FK
        char CommentText
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        char FirstName
        char LastName
        char OtherName
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolShortName
    }
    COMMENT_CREATOR_MAPPING {
        char CreatorId PK
        char CreatorName
    }
    GENERAL_COMMENT }o--|| TEACHER_MASTER : "about"
    GENERAL_COMMENT }o--o| SCHOOL_MASTER : "raised at"
    GENERAL_COMMENT }o--o| COMMENT_CREATOR_MAPPING : "created by"
```

### Figure 2 -- User and System Context

> **Figure 2 -- User and System Context**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER_LEVEL {
        num UserNumber PK
        char DefaultFlag
        num SchoolNumber
    }
    SYSTEM_CONTROL {
        char SystemNameCentred
        char ScreenTitle
    }
    SCHOOL_USER_LEVEL ||--o| SCHOOL_MASTER : "default school"
    SYSTEM_CONTROL ||--o{ GENERAL_COMMENT : "screen header only"
```

---

## 3. Entity Definitions

### 3.1 General Comment (SGMCOM)

**Purpose:** The shared, system-wide comment file. Each comment is stored under a
comment class (here 'STCMST' = teacher master class), a teacher/entity number, and a
comment type (here '1'). One teacher can have many comment records; the list reads
them in key sequence.

| Business Field | Type | Business meaning |
|---|---|---|
| Comment Class | Char 6 | Record class; this module uses 'STCMST' |
| Teacher Number | Numeric | The teacher the comment is about |
| Comment Type | Char 1 | Comment subtype; this module uses '1' |
| School Number | Numeric | School the comment was raised at |
| Created Date | Numeric 8 (YMD) | Creation date; displayed as DMY |
| Creator ID | Char | User who created the comment |
| Comment Text | Char | The comment body (shown truncated to 45 chars on the row) |

Note: only the fields used by STC681 are listed; the full record layout is inside the
live SGMCOM DDS, which was not staged locally.

### 3.2 Teacher Master (STCMST)

**Purpose:** Teacher register. Provides the existence check (message 02) and the name
parts (first/last/other) assembled by the shared name utility for display beside the
teacher number field.

### 3.3 School Master (TBLSTR)

**Purpose:** School directory. Supplies the school short name shown in the first column
of each list row; blank when the comment's school number is unknown.

### 3.4 School User Level (SCHUALL1)

**Purpose:** User-level record for the acting user. Chained on user number + flag 'Y'
to find the user's default school, which is passed to the comment entry (STC682) and
detail (STC683) programs as the school context.

### 3.5 Comment Creator Mapping (MENUPRL2)

**Purpose:** Maps the comment's creator ID to the creator's name shown on the list row.
Blank when the creator ID is unmapped. Distinct from the MENUPRF profile mapping used
by other modules.

### 3.6 System Control (MENUCTL)

**Purpose:** Supplies screen header text (system name and screen title references).
Opened with an uninitialized-control flag; header may be blank if the chain fails.

---

## 4. Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys are
visible from the staged sources.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | General Comment | Teacher Master | Many-to-one | Comment is about an existing teacher |
| R-002 | General Comment | School Master | Many-to-one, optional | School short name shown; blank if unknown |
| R-003 | General Comment | Comment Creator Mapping | Many-to-one, optional | Creator name shown; blank if unmapped |
| R-004 | School User Level | School Master | Many-to-one | Acting user's default school context |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC681 never writes SGMCOM; all writes happen in STC682 (not staged). |
| Class/type scoping | The comment file is shared across the whole system; this module is hard-scoped to class 'STCMST' and type '1'. |
| Key-sequence listing | Rows are read in SGMCOM key order from the current position (SETLL/READE); no secondary filtering is possible. |
| Two date formats | Created date is stored YMD and displayed DMY via the shared date converter; the raw YMD value is also passed to the detail program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SGMCOM DDS not staged | Field names/lengths beyond those used by STC681 are unknown. | Migration must confirm exact layout against live DDS |
| Child programs not staged | STC682/STC683/STC684CL not found locally; write-side behaviour (validation, audit fields, deletion) undocumented. | Full comment lifecycle cannot be documented from staging alone |
| Truncated RPG capture | The staged STC681.RPG ends inside the error table and has no working-storage section. | Field formats inferred from usage |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 1, Figure 2 | ERD -- comment listing structure and user/system context |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD, Business View v2 (business-term entity names) |

---

*End of STC681 ERD -- Business View v2.0*
*Field meanings derived from local read of 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\STC681.RPG and STC681FM.DSPF*
