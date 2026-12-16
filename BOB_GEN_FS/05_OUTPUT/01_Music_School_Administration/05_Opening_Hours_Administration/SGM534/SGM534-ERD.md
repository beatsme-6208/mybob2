# Opening Hours Header Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Opening Hours Header Maintenance (SGM534CL / SGM534)
> **Menu:** Music School Administration -- Opening Hours Administration
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMOPH, SGMOPD, SGMOPN, SCHUSR, MENUCTL
> **Document Standard:** Business View v2 -- field names use business descriptions
> **Version:** 1.0 | December 2026
> **DDS screen references:** SCRN1 (code entry), SCRN2 (detail + audit) -- confirmed from SGM534FM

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

Five database files are accessed by the SGM534 module family. The central entity is the
**Opening Hours Header** record (SGMOPH). The other files play supporting or guard roles.

| Entity | File | Library | Role |
|---|---|---|---|
| Opening Hours Header | SGMOPH | SCSRC | Central -- created, read, updated, deleted by SGM534 on SCRN2 |
| Opening Hours Detail | SGMOPD | SCSRC | Child -- cascade-deleted when header is deleted; maintained by SGM535 |
| School Operation Hour | SGMOPN | SCSRC | Guard reference -- presence of a matching code blocks header deletion |
| School User | SCHUSR | SCSRC | Access control (via SGM580) and audit trail name resolution on SCRN2 |
| System Control | MENUCTL | CTLSRC | Screen header text shown on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

> **Note:** Diagrams are saved as separate image files in the `diagrams\` folder alongside
> this document. Insert them at the positions marked below when preparing a printed or
> shared version.

---

### Figure 1 -- Opening Hours: Entity Structure and Relationships

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig4_erd.jpg`
> Description: Opening Hours Header entity (central) with its one-to-many relationship to
> Opening Hours Detail, the deletion-guard reference from School Operation Hour, the audit
> trail link to School User, and the screen header link to System Control.

![Figure 1 -- Opening Hours entity structure and relationships](diagrams/fig4_erd.jpg)

**Figure 1:** Opening Hours Header Maintenance showing:
- Opening Hours Header as the central entity (created/edited/deleted on SCRN2)
- One-to-many parent-child relationship to Opening Hours Detail (cascade delete)
- School Operation Hour as a deletion guard (read-only; presence blocks delete)
- Audit trail link from Opening Hours Header to School User (Created By / Updated By)
- System Control providing screen header text to SCRN1 and SCRN2

---

### Mermaid Source (for diagram rendering)

The following Mermaid source can be rendered via mermaid.ink or any Mermaid-compatible
renderer to produce `diagrams\fig4_erd.jpg`.

```mermaid
erDiagram
    SGMOPH {
        char OpeningHourCode PK
        char Description
        num CreatedDate
        num CreatedTime
        num CreatedByUserNumber FK
        num UpdatedDate
        num UpdatedTime
        num UpdatedByUserNumber FK
    }
    SGMOPD {
        char OpeningHourCode PK
        char DayCode PK
        num StartTime PK
        num EndTime
        char OpeningHourType
    }
    SGMOPN {
        num StoreNumber PK
        num OperationStartDate PK
        num OperationEndDate
        char OpeningHourCode FK
        char ClosingHourCode
    }
    SCHUSR {
        num UserNumber PK
        char UserName
        char Password
    }
    MENUCTL {
        char SystemName
        char SystemNameCentred
        char ScreenTitle
    }
    SGMOPH ||--o{ SGMOPD : "has time slots"
    SGMOPN }o--o| SGMOPH : "references - delete guard"
    SGMOPH }o--o| SCHUSR : "created by and updated by"
    SGMOPH }o--o| MENUCTL : "screen header"
```

> **Rendering note:** Keep each entity to 5-7 fields maximum to stay within the ~950
> character base64 URL limit for mermaid.ink. Split into two diagrams if needed:
> Diagram 1 -- SGMOPH + SGMOPD + SGMOPN relationship structure.
> Diagram 2 -- SGMOPH + SCHUSR + MENUCTL reference relationships.

---

## 3. Entity Definitions

Each table shows the business field name, the physical file field name, data type, length,
key designation, and a note. This allows both business and technical readers to use the
same document.

---

### 3.1 Opening Hours Header (SGMOPH)

**Purpose:** The central data store for named opening hour schedules. Each record is one
schedule identified by a 3-character code. Maintained on SCRN2 (DDS record format: SCRN2).
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPH.pf`

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Character 3 | PK | UNIQUE key; entered on SCRN1; displayed on SCRN2 |
| Description | SOPDSC | Character 40 | -- | Mandatory; entered and edited on SCRN2 |
| Created Date | SOHCDT | Numeric 8,0 | -- | YYYYMMDD; set only on first save (new record) |
| Created Time | SOHCTI | Numeric 6,0 | -- | HHMMSS; set only on first save |
| Created By | SOHCID | Numeric 5,0 | FK | References SCHUSR.SCHNUM; set only on first save |
| Updated Date | SOHUDT | Numeric 8,0 | -- | YYYYMMDD; updated on every save; displayed on SCRN2 |
| Updated Time | SOHUTI | Numeric 6,0 | -- | HHMMSS; displayed on SCRN2 |
| Updated By | SOHUID | Numeric 5,0 | FK | References SCHUSR.SCHNUM; name resolved and shown on SCRN2 |

**Key design facts:**
- UNIQUE constraint on SOPCOD enforced at the file (DDS) level
- File opened with auto-lock (*A) in SGM534 F-spec -- record locked on edit
- No surrogate key -- SOPCOD is the only identifier; renaming requires delete + recreate
- Dates stored as plain numeric; display requires DAT507 conversion utility

---

### 3.2 Opening Hours Detail (SGMOPD)

**Purpose:** Contains the individual day/time/type slots for each opening hour schedule.
Not edited directly in SGM534 -- maintained via SGM535 (detail maintenance). SGM534 only
cascade-deletes these records when the parent header is deleted.
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPD.pf`

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Character 3 | PK1 | Links to SGMOPH header |
| Day Code | SOPDAY | Character 1 | PK2 | Validated in SGM535 against TBLFLD partition SZDAYC |
| Start Time | SOPSTI | Numeric 4,0 | PK3 | HHMM format; forms part of composite PK |
| End Time | SOPETI | Numeric 4,0 | -- | HHMM format |
| Opening Hour Type | SOPTYP | Character 1 | -- | Validated in SGM535 against TBLFLD partition SOPTYP |

**Key design facts:**
- Composite 3-part primary key (SOPCOD + SOPDAY + SOPSTI)
- UNIQUE constraint enforced at DDS level
- Application-level only cascade delete -- no DB-level ON DELETE CASCADE

---

### 3.3 School Operation Hour (SGMOPN)

**Purpose:** Records the operational period (start date to end date) assigned to each school,
together with the opening hour code and closing hour code applicable for that period. SGM534
reads this file read-only to check whether a given Opening Hour Code is currently assigned
before allowing deletion. Maintained by SGM607 (School Operation Hour Maintenance).
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPN.pf`

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK1 | Identifies the school |
| Operation Start Date | STREDT | Numeric 8,0 | PK2 | YYYYMMDD |
| Operation End Date | STRNDT | Numeric 8,0 | -- | YYYYMMDD; optional (zero allowed) |
| Opening Hour Code | SOPCOD | Character 3 | -- | FK reference to SGMOPH; presence blocks SGMOPH delete |
| Closing Hour Code | SCLCOD | Character 3 | -- | FK reference to SGMCLH (Closing Hours Header) |
| Created Date | SOPCDT | Numeric 8,0 | -- | YYYYMMDD |
| Created Time | SOPCTI | Numeric 6,0 | -- | HHMMSS |
| Created By | SOPCID | Numeric 5,0 | -- | References SCHUSR.SCHNUM |
| Updated Date | SOPUDT | Numeric 8,0 | -- | YYYYMMDD |
| Updated Time | SOPUTI | Numeric 6,0 | -- | HHMMSS |
| Updated By | SOPUID | Numeric 5,0 | -- | References SCHUSR.SCHNUM |

**Key design facts:**
- Read sequentially from *LOVAL in SGM534 to find any matching SOPCOD (not keyed by SOPCOD)
- This is an inefficient guard -- for large SGMOPN files, the full sequential scan may be slow
- The guard was added December 2003 (modification stamp 03125) -- not in the original design

---

### 3.4 School User (SCHUSR)

**Purpose:** Register of authorised school staff. Used by the authentication check (via
SGM580) before SCRN1 opens, and to resolve user numbers into display names for the audit
trail shown on SCRN2.
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SCHUSR.pf`

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Unique identifier for the school user |
| User Name | SCHNAM | Character 30 | -- | Display name shown in audit trail on SCRN2 |
| Password | SCHPAS | Character 12 | -- | Stored as plain text -- critical security risk |
| Created Date | SCHCDT | Numeric 8,0 | -- | YYYYMMDD |
| Created Time | SCHCTI | Numeric 6,0 | -- | HHMMSS |
| Created By | SCHCID | Numeric 5,0 | -- | User Number of the creator |
| Updated Date | SCHUDT | Numeric 8,0 | -- | YYYYMMDD |
| Updated Time | SCHUTI | Numeric 6,0 | -- | HHMMSS |
| Updated By | SCHUID | Numeric 5,0 | -- | User Number of the last updater |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the school system name and screen title text shown in the header of
both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source library:
BIBASSRC/CTLSRC. No key field defined -- accessed by position (chain on 1).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Centred version displayed in SCRN1 and SCRN2 header row 1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer title line displayed at row 21/22 on SCRN1 and SCRN2 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files. A direct database INSERT,
UPDATE, or batch load could bypass all integrity checks.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Opening Hours Header | Opening Hours Detail | One-to-many, cascade delete | Confirmed | SOPCOD is the first key part of SGMOPD. SGM534 cascade-deletes all SGMOPD records for a given SOPCOD when the SGMOPH header is deleted. SGM535 maintains the detail records. No DB-level ON DELETE CASCADE -- application-only. |
| R-002 | School Operation Hour | Opening Hours Header | Many-to-one, read-only guard | Confirmed | SGMOPN.SOPCOD references SGMOPH.SOPCOD. SGM534 reads SGMOPN sequentially to check if any record has a matching SOPCOD before allowing deletion. The guard was added December 2003. |
| R-003 | Opening Hours Header | School User | Many-to-one, optional | Confirmed | SGMOPH.SOHCID (created by) and SGMOPH.SOHUID (updated by) store user numbers that reference SCHUSR.SCHNUM. SGM534 chains SCHUSR at SCRN2 load time to resolve the number into a display name. If SCHUSR is unavailable, numbers appear instead of names. |
| R-004 | Opening Hours Header | System Control | Many-to-one, read-only | Confirmed | Both SCRN1 and SCRN2 display the centred system name (CTLCTR) and screen title (CTLSCR) from MENUCTL. Read at program startup. No writes are performed against MENUCTL. |
| R-005 | Opening Hours Detail | Reference Table (TBLFLD) | Many-to-one, validation | Inferred | SGM535 (detail maintenance) validates SOPDAY against TBLFLD partition SZDAYC and SOPTYP against TBLFLD partition SOPTYP. This relationship exists in SGM535, not SGM534. TBLFLD is not accessed by SGM534 directly. Requires validation with SGM535 source. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| No surrogate key on SGMOPH | SOPCOD is the only identifier. If a code needs to be renamed, the record must be deleted and recreated with a new code. Any SGMOPD records must also be deleted and recreated. |
| Sequential delete guard | SGM534 reads all of SGMOPN sequentially from the beginning of the file to find a matching SOPCOD. For large SGMOPN tables this is O(n) rather than O(log n). A keyed access path on SGMOPN.SOPCOD would be more efficient. |
| Cascade delete is application-only | There is no database-level ON DELETE CASCADE. If the cascade delete loop is interrupted (job crash, session termination), SGMOPH will be deleted but orphaned SGMOPD records may remain. |
| SGMOPN guard is narrow | The in-use check only reads SGMOPN. If other tables in the system reference SOPCOD from SGMOPH, those references are not checked before delete. |
| Audit trail stored as User Number | SOHCID and SOHUID store numeric user IDs. The display name is retrieved at runtime from SCHUSR. If SCHUSR is unavailable, numbers are shown instead of names on SCRN2. |
| Dates stored as plain numeric | All dates are YYYYMMDD packed into an 8-digit numeric field. All times are HHMMSS in a 6-digit numeric. External utilities DATE10 and DAT507 are required for display formatting on SCRN1 and SCRN2. |
| MENUCTL has no key field | The System Control file is accessed by position (chain on key=1). It is shared across all SGM modules for screen header display. |
| SGMOPN has no key on SOPCOD | The SGMOPN file has a 2-part key on STRNUM + STREDT. There is no index on SOPCOD. The delete guard in SGM534 must do a full sequential read of SGMOPN to find any matching code. |
| DDS REF(*LIBL/TBLBYR) in SGM534FM | The display file references TBLBYR at the file level for field attribute inheritance. TBLBYR was not found in BIBASSRC. No field in SGM534FM uses a REF-qualified field definition, so this reference has no runtime impact. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No cascade delete guard | Cascade delete of SGMOPD records is application-only with no transaction wrapping. A partial delete (SGMOPH removed but SGMOPD loop interrupted) will leave orphaned detail records. | Data integrity risk on migration |
| Delete guard scope is narrow | Only SGMOPN is checked before deletion. Other files referencing SOPCOD are not protected. | Data integrity risk in full system context |
| No FK constraints at database level | All referential integrity is application-enforced. Direct database operations bypass all checks. | Migration and integration risk |
| Plain-text password in SCHUSR | SCHPAS stores user passwords as plain text (12 chars). This violates modern security standards. | Critical security risk (system-wide) |
| Date utilities not in source library | SOHCDT, SOHCTI, SOHUDT, SOHUTI are plain numerics. Display formatting depends on DATE10 and DAT507 (BIBASSRC/CTLSRC). These are not in SCSRC. | Display dependency on CTLSRC utilities |
| DEV500 missing from BIBASSRC | The record lock handler called by SGM535 (detail maintenance) was not found in BIBASSRC. | Affects SGM535 compilation and migration |
| Sequential scan of SGMOPN | The delete guard performs a full sequential read of SGMOPN. For large operational datasets this may be slow. A logical file or index on SGMOPN.SOPCOD would improve performance. | Performance risk in large installations |

---

## Diagram File Index

The following diagram files are referenced in Section 2. They are saved in the `diagrams\`
folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Opening Hours entity structure, relationships, delete guard, audit trail |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder.
> **To view inline:** Open this `.md` file in VS Code, GitHub, or any Markdown renderer.
> The `![image](path)` references above will display the diagrams automatically when rendered.

---

*End of SGM534 ERD (Business View v1.0)*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPH.pf*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPD.pf*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPN.pf*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SCHUSR.pf*
*01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf (CTLSRC)*
*Business descriptions derived from COLHDG values and SGM534FM DDS labels (SCRN1, SCRN2)*
