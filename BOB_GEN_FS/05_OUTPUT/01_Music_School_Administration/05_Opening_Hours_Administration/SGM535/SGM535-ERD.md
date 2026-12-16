# Opening Hours Detail Maintenance
## Entity Relationship Diagram (Business View) -- Version 2

**Module:** Opening Hours Detail Maintenance
**Primary Program:** SGM535CL
**Version:** 2.0
**Generated:** December 2026
**Document Standard:** Business View v2 -- entity names show both business term and table name

> **Change from v1:** Entity names in Mermaid diagrams now use the format `BusinessName_TABLE`
> so rendered diagrams are readable by both business and technical audiences without
> needing a separate legend.

---

## 1. Executive Summary

| Item | Description |
|---|---|
| Number of physical files | 3 (SGMOPH, SGMOPD, MENUCTL) + 1 reference file (TBLFILE) |
| Number of confirmed relationships | 2 |
| Number of inferred relationships | 2 |
| Number of unresolved tables | 0 (all accessed files are available) |
| Major database domains | Opening Hour Schedule, Operating Time-Slot, Reference Data, Screen Control |
| Key findings | SGMOPD has a 3-part composite primary key with UNIQUE enforced at DDS level; no explicit foreign key constraint between SGMOPD and SGMOPH; orphan risk exists for skeleton records; TBLFILE is a partitioned reference table accessed via two different table name keys (SZDAYC and SOPTYP) |

**Key risks identified:**
1. The relationship between Opening Hours Detail (SGMOPD) and Opening Hours Header (SGMOPH) is implicit -- the Opening Hour Code column is shared but no referential integrity is enforced at the database level.
2. A skeleton Opening Hours Detail (SGMOPD) record (EndTime=0, OpeningHourType=blank) can persist if a job fails between Screen 1 Accept and Screen 2 completion.
3. Reference Table (TBLFILE) is a shared single-table reference store -- all reference data is in one physical file partitioned by a table-name key (TableName). This creates an implicit many-to-one dependency from Opening Hours Detail (SGMOPD) to Reference Table (TBLFILE).

---

## 2. Schema and Table Inventory

| Schema | Table (Business Name) | Physical File | Description | Primary Key | Relationship Count | Access Programs |
|---|---|---|---|---|---|---|
| BIBASSRC | Opening Hours Header (SGMOPH) | SGMOPH | One record per schedule code | OpeningHourCode (3A) | 1 (parent of SGMOPD) | SGM535, SGM547, SGM548, SGM536 |
| BIBASSRC | Opening Hours Detail (SGMOPD) | SGMOPD | One record per time-slot | OpeningHourCode + DayCode + StartTime (composite) | 1 (child of SGMOPH) | SGM535, SGM548, SGM536 |
| BIBASSRC | System Control (MENUCTL) | MENUCTL | Screen header data; one active record | Key = 1 (numeric) | 0 (stand-alone) | SGM535, SGM547, SGM548, SGM536 |
| BIBASSRC | Reference Table (TBLFILE) | TBLFILE | Generic reference table; partitioned by TableName | TableName (6A) + TableValue (6A) (composite) | 2 inferred (SZDAYC, SOPTYP partitions) | SGM535 (via TBLF03/TBLF04) |

---

## 3. Table Details

### 3.1 Opening Hours Header (SGMOPH)

| Business Name | Physical Field | Data Type | Length/Precision | Key Type | Referenced Table |
|---|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Char | 3 | PK | -- |
| Description | SOPDSC | Char | 40 | -- | -- |
| Created Date | SOHCDT | Packed decimal | 8,0 | -- | -- |
| Created Time | SOHCTI | Packed decimal | 6,0 | -- | -- |
| Created By User Number | SOHCID | Packed decimal | 5,0 | -- | -- |
| Updated Date | SOHUDT | Packed decimal | 8,0 | -- | -- |
| Updated Time | SOHUTI | Packed decimal | 6,0 | -- | -- |
| Updated By User Number | SOHUID | Packed decimal | 5,0 | -- | -- |

**Notes:** All update audit fields are confirmed from the DDS source but are NOT written or updated by SGM535. These fields are written by SGM534 (header maintenance).

### 3.2 Opening Hours Detail (SGMOPD)

| Business Name | Physical Field | Data Type | Length/Precision | Key Type | Referenced Table |
|---|---|---|---|---|---|
| Opening Hour Code | SOPCOD | Char | 3 | PK (1 of 3) | Opening Hours Header (SGMOPH) -- inferred |
| Day Code | SOPDAY | Char | 1 | PK (2 of 3) | Reference Table (TBLFILE) SZDAYC partition -- inferred |
| Start Time | SOPSTI | Packed decimal | 4,0 | PK (3 of 3) | -- |
| End Time | SOPETI | Packed decimal | 4,0 | -- | -- |
| Opening Hour Type | SOPTYP | Char | 1 | -- | Reference Table (TBLFILE) SOPTYP partition -- inferred |

**Notes:**
- UNIQUE keyword confirmed at DDS file level.
- EndTime=0 and OpeningHourType=blank are initial values for a skeleton record (tentative-write pattern).
- DayCode values 1-7 validated against SZDAYC partition of Reference Table (TBLFILE).
- OpeningHourType validated against SOPTYP partition of Reference Table (TBLFILE).

### 3.3 System Control (MENUCTL)

| Business Name | Physical Field | Data Type | Length/Precision | Key Type |
|---|---|---|---|---|
| Record Key | (key=1) | Numeric | 1,0 | PK |
| System Name Centred | CTLCTR | Char | 40 | -- |
| Screen Title | CTLSCR | Char | 78 | -- |

**Notes:** Opened, chained (key=1), and immediately closed at program start. Read-only.

### 3.4 Reference Table (TBLFILE)

| Business Name | Physical Field | Data Type | Length/Precision | Key Type |
|---|---|---|---|---|
| Table Name | TBLNAM | Char | 6 | PK (1 of 2) |
| Table Value | TBLVAL | Char | 6 | PK (2 of 2) |
| Table Description | TBLDSC | Char | 35 | -- |

**Notes:**
- TBLNAM = 'SZDAYC' + TBLVAL = day code: holds valid day-of-week codes.
- TBLNAM = 'SOPTYP' + TBLVAL = type code: holds valid opening hour type codes.
- Accessed exclusively via TBLF03 (popup) and TBLF04 (validation) sub-programs.

---

## 4. Relationship Catalogue

| Parent (Business Name) | Parent Field | Child (Business Name) | Child Field | Relationship Type | Status | Evidence |
|---|---|---|---|---|---|---|
| Opening Hours Header (SGMOPH) | Opening Hour Code | Opening Hours Detail (SGMOPD) | Opening Hour Code | One-to-many | Confirmed | SGM535: schedule code validated against SGMOPH before writing to SGMOPD; same code used as first composite key component |
| Reference Table (TBLFILE) -- SZDAYC | TableName + TableValue | Opening Hours Detail (SGMOPD) | Day Code | Many-to-one, validation | Inferred | SGM535: day code validation call with partition name 'SZDAYC' |
| Reference Table (TBLFILE) -- SOPTYP | TableName + TableValue | Opening Hours Detail (SGMOPD) | Opening Hour Type | Many-to-one, validation | Inferred | SGM535: hour type validation call with partition name 'SOPTYP' |
| System Control (MENUCTL) | Record Key = 1 | SGM535 (runtime) | System Name Centred | One-to-one (screen header) | Inferred | SGM535: menu control record opened and read at initialisation |

---

## 5. ERD Diagrams

> Entity names use the format `BusinessName_TABLE` so both business meaning and physical
> file name are visible in the rendered diagram.
> The diagram is split into two figures to stay within the mermaid.ink URL size limit.

---

### Figure 1a -- Core Structure: Opening Hours Entities and Reference Table

![Figure 1a -- Opening Hours Detail core structure](diagrams/fig4a_erd_v2.jpg)

**Figure 1a:** Shows:
- **Opening Hours Header (SGMOPH)** as the parent entity (maintained by SGM534)
- One-to-many relationship to **Opening Hours Detail (SGMOPD)** -- child time-slot records
- **Reference Table (TBLFILE)** validating Day Code (SZDAYC partition) and Opening Hour Type (SOPTYP partition) on Opening Hours Detail

---

### Figure 1b -- Screen Control Reference

![Figure 1b -- System Control screen header reference](diagrams/fig4b_erd_v2.jpg)

**Figure 1b:** Shows:
- **Opening Hours Header (SGMOPH)** linked to **System Control (MENUCTL)** for SCRN1 and SCRN2 screen header text

---

### Mermaid Source -- Diagram 1a (Core Structure)

```mermaid
erDiagram
    OpeningHoursHeader_SGMOPH {
        char OpeningHourCode PK
        char Description
        num CreatedDate
        num CreatedByUserNo
        num UpdatedDate
        num UpdatedByUserNo
    }
    OpeningHoursDetail_SGMOPD {
        char OpeningHourCode PK
        char DayCode PK
        num StartTime PK
        num EndTime
        char OpeningHourType
    }
    ReferenceTable_TBLFILE {
        char TableName PK
        char TableValue PK
        char TableDescription
    }
    OpeningHoursHeader_SGMOPH ||--o{ OpeningHoursDetail_SGMOPD : "has time-slots"
    ReferenceTable_TBLFILE ||--o{ OpeningHoursDetail_SGMOPD : "validates day code"
    ReferenceTable_TBLFILE ||--o{ OpeningHoursDetail_SGMOPD : "validates hour type"
```

### Mermaid Source -- Diagram 1b (Screen Control)

```mermaid
erDiagram
    OpeningHoursHeader_SGMOPH {
        char OpeningHourCode PK
        char Description
    }
    SystemControl_MENUCTL {
        char SystemNameCentred
        char ScreenTitle
    }
    OpeningHoursHeader_SGMOPH }o--o| SystemControl_MENUCTL : "screen header"
```

---

## 6. Program-to-Table Access Matrix

| Program | Table (Business Name) | Physical File | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|---|
| SGM535 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Retrieve screen header text |
| SGM535 | Opening Hours Header (SGMOPH) | SGMOPH | Yes | No | No | No | Validate schedule code; retrieve description |
| SGM535 | Opening Hours Detail (SGMOPD) | SGMOPD | Yes | Yes | Yes | Yes | Full CRUD: create, read, update, delete time-slot records |
| SGM535 | Reference Table (TBLFILE) | TBLFILE | Yes (via TBLF04) | No | No | No | Validate day code and hour type |
| SGM547 | Opening Hours Header (SGMOPH) | SGMOPH | Yes | No | No | No | Populate search popup with schedule codes |
| SGM547 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Screen header |
| SGM548 | Opening Hours Header (SGMOPH) | SGMOPH | Yes | No | No | No | Populate search popup with schedule codes |
| SGM548 | Opening Hours Detail (SGMOPD) | SGMOPD | Yes | No | No | No | Populate search popup with time-slot records |
| SGM548 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Screen header |
| SGM536 | Opening Hours Header (SGMOPH) | SGMOPH | Yes | No | No | No | Print schedule headers |
| SGM536 | Opening Hours Detail (SGMOPD) | SGMOPD | Yes | No | No | No | Print time-slot detail rows |
| SGM536 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Report header |

---

## 7. Database Design Findings

| Issue | Table (Business Name) | Severity | Recommendation |
|---|---|---|---|
| No FK constraint between detail and header | Opening Hours Detail (SGMOPD), Opening Hours Header (SGMOPH) | Warning | Add a referential integrity constraint to prevent orphan detail records |
| No NOT NULL or CHECK on DayCode and OpeningHourType | Opening Hours Detail (SGMOPD) | Warning | Add CHECK constraints during modernisation |
| Orphan skeleton records possible | Opening Hours Detail (SGMOPD) | Critical | Implement a cleanup routine; add NOT NULL or non-zero constraint on EndTime |
| Reference Table (TBLFILE) is not normalised | Reference Table (TBLFILE) | Info | Consider separate reference tables for each domain during modernisation |
| Composite PK on Opening Hours Detail has no surrogate key | Opening Hours Detail (SGMOPD) | Info | Add a surrogate key if modernising to SQL |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD (entity names are physical table names only) |
| 2.0 | December 2026 | Entity names updated to `BusinessName_TABLE` format in Mermaid diagrams. New diagram images fig4a_erd_v2.jpg and fig4b_erd_v2.jpg rendered and embedded. All relationship and table sections updated to use full business names throughout. |

---

*End of SGM535 ERD -- Business View v2.0*
*Physical field names confirmed from local DDS source files:*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPH.pf*
*01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGMOPD.pf*
*01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (CTLSRC)*
*01_SOURCE_FILE\_SUBPROGRAMS\TBLFILE.pf (MMSRC)*
