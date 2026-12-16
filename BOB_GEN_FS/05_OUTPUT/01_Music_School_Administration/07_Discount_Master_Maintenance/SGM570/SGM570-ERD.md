# Discount Master Maintenance
## Entity Relationship Diagram (Business View) -- Version 2

**Module:** Discount Master Maintenance
**Primary Controller:** SGM570CL
**System:** Yamaha Music (Asia) Pte Ltd -- JDA AS/400
**Document Version:** 2.0
**Generated:** December 2026

> **Change from v1:** Entity names in Mermaid diagrams now use the format `BusinessName_TABLE`
> so rendered diagrams are readable by both business and technical audiences.

---

## 1. Executive Summary

| Item | Value |
|---|---|
| Number of physical files (PF) | 6 |
| Number of logical files (LF) | 1 |
| Number of confirmed relationships | 2 |
| Number of inferred relationships | 3 |
| Major database domain | Student Discount Administration |
| Key findings | SGMDSH/SGMDSD parent-child confirmed; SGMDSHL1 is a logical view; user tables have no DB-level FK to SGMDSH |

---

## 2. Schema and Table Inventory

| Table (Business Name) | Physical File | Description | Primary Key | Relationship Count | Access Programs |
|---|---|---|---|---|---|
| Discount Header (SGMDSH) | SGMDSH | Discount Master Header | DiscountCode | 2 (parent of SGMDSD, SGMDSHL1) | SGM570, SGM572 |
| Discount Detail Bands (SGMDSD) | SGMDSD | Discount Band Records | DiscountCode + LevelFrom | 1 (child of SGMDSH) | SGM571 |
| Short Name Index (SGMDSHL1) | SGMDSHL1 | Logical index on SGMDSH by ShortName | ShortName | 1 (view of SGMDSH) | SGM570 |
| School User (SCHUSR) | SCHUSR | School User Master | UserNumber | 1 (inferred: SGMDSH.UpdatedBy -> SCHUSR.UserNumber) | SGM570, SGM584, SGM597 |
| Education User (EDUUSR) | EDUUSR | Education User Register | UserNumber | 1 (inferred: application matches INNUMB to EDUNUM) | SGM570 |
| HRD User (HRDUSR) | HRDUSR | HRD User Master | UserNumber | 1 (inferred: application matches INNUMB to HRDNUM) | SGM570 |

---

## 3. Table Details

### Discount Header (SGMDSH)

| Business Name | Physical Field | Data Type | Length | Key | Notes |
|---|---|---|---|---|---|
| Discount Code | SDSCDE | Packed numeric | 2,0 | PK | Unique; auto-assigned by GETNO subroutine |
| Description | SDSDSC | Character | 40 | - | Mandatory |
| Short Name | SDSHRT | Character | 4 | - | Mandatory; must be unique across all discount codes (enforced via SGMDSHL1) |
| Student Type | SDSSTY | Character | 2 | - | Must be a valid value from the SDSSTY partition of the table file |
| Authorised User Group | SDSUSR | Character | 1 | - | 'E'=EDU only, 'H'=HRD only, other=all users |
| Created Date | SDSCDT | Packed numeric | 8,0 | - | Stored as YYYYMMDD; not a native date type |
| Created Time | SDSCTI | Packed numeric | 6,0 | - | Stored as HHMMSS |
| Created By | SDSCID | Packed numeric | 5,0 | FK (inferred) | References SCHUSR.SCHNUM |
| Updated Date | SDSUDT | Packed numeric | 8,0 | - | Stored as YYYYMMDD |
| Updated Time | SDSUTI | Packed numeric | 6,0 | - | |
| Updated By | SDSUID | Packed numeric | 5,0 | FK (inferred) | References SCHUSR.SCHNUM |

### Discount Detail Bands (SGMDSD)

| Business Name | Physical Field | Data Type | Length | Key | Notes |
|---|---|---|---|---|---|
| Discount Code | SDSCDE | Packed numeric | 2,0 | PK1 + FK | References SGMDSH.SDSCDE; application-enforced cascade delete |
| Level From | SDSLVF | Packed numeric | 2,0 | PK2 | Value of 0 is permitted (business rule change Sept 2010) |
| Level To | SDSLVT | Packed numeric | 2,0 | - | Must be >= Level From; ranges must not overlap |
| Discount Rate | SDSRAT | Packed numeric | 5,2 | - | Must be > 0 and <= 100 |

### Short Name Index (SGMDSHL1)

| Business Name | Physical Field | Key | Notes |
|---|---|---|---|
| Short Name | SDSHRT | PK | Logical file keyed by short name; PFILE is SGMDSH; used only for uniqueness check |

### School User (SCHUSR)

| Business Name | Physical Field | Data Type | Length | Key | Notes |
|---|---|---|---|---|---|
| User Number | SCHNUM | Packed numeric | 5,0 | PK | Matched against SGMDSH.SDSUID to resolve user name |
| User Name | SCHNAM | Character | 30 | - | Displayed as 'Last Updated By' on SCRN2 |
| User Password | SCHPAS | Character | 12 | - | Stored in this table; security risk (plain text or weakly protected) |
| Created Date | SCHCDT | Packed numeric | 8,0 | - | |
| Created Time | SCHCTI | Packed numeric | 6,0 | - | |
| Created By | SCHCID | Packed numeric | 5,0 | - | |
| Updated Date | SCHUDT | Packed numeric | 8,0 | - | |
| Updated Time | SCHUTI | Packed numeric | 6,0 | - | |
| Updated By | SCHUID | Packed numeric | 5,0 | - | |

### Education User (EDUUSR)

| Business Name | Physical Field | Data Type | Length | Key | Notes |
|---|---|---|---|---|---|
| User Number | EDUNUM | Packed numeric | 5,0 | PK | Matched against INNUMB at startup; presence = EDU type |
| User Name | EDUNAM | Character | 30 | - | |
| User Password | EDUPAS | Character | 12 | - | Security risk: password stored in table |
| Created Date | EDUCDT | Packed numeric | 8,0 | - | |
| Created Time | EDUCTI | Packed numeric | 6,0 | - | |
| Created By | EDUCID | Packed numeric | 5,0 | - | |
| Updated Date | EDUUDT | Packed numeric | 8,0 | - | |
| Updated Time | EDUUTI | Packed numeric | 6,0 | - | |
| Updated By | EDUUID | Packed numeric | 5,0 | - | |

### HRD User (HRDUSR)

| Business Name | Physical Field | Data Type | Length | Key | Notes |
|---|---|---|---|---|---|
| User Number | HRDNUM | Packed numeric | 5,0 | PK | Matched against INNUMB at startup; presence = HRD type |
| User Name | HRDNAM | Character | 30 | - | |
| User Password | HRDPAS | Character | 12 | - | Security risk: password stored in table |
| Supervisor Flag | HRDUPR | Character | 1 | - | 'C'=Staff, 'S'=Supervisor, 'M'=Manager |
| Created Date | HRDCDT | Packed numeric | 8,0 | - | |
| Created Time | HRDCTI | Packed numeric | 6,0 | - | |
| Created By | HRDCID | Packed numeric | 5,0 | - | |
| Updated Date | HRDUDT | Packed numeric | 8,0 | - | |
| Updated Time | HRDUTI | Packed numeric | 6,0 | - | |
| Updated By | HRDUID | Packed numeric | 5,0 | - | |

---

## 4. Relationship Catalogue

| Parent (Business Name) | Parent Field | Child (Business Name) | Child Field | Relationship Type | Status | Evidence |
|---|---|---|---|---|---|---|
| Discount Header (SGMDSH) | DiscountCode | Discount Detail Bands (SGMDSD) | DiscountCode | One-to-many (1 header, 0+ bands) | Confirmed | SGM570 performs cascade delete of SGMDSD when SGMDSH is deleted; SGM571 creates SGMDSD records for a given SGMDSH code |
| Discount Header (SGMDSH) | ShortName | Short Name Index (SGMDSHL1) | ShortName | One-to-one (logical view) | Confirmed | SGMDSHL1 DDS: PFILE(SGMDSH), keyed by SDSHRT |
| School User (SCHUSR) | UserNumber | Discount Header (SGMDSH) | UpdatedBy | One-to-many | Inferred | SGM570 chains SCHUSR using SDSUID to resolve the user name for display; no DB-level FK defined |
| School User (SCHUSR) | UserNumber | Education User (EDUUSR) | UserNumber | Shared user space | Inferred | Both tables use a 5,0 user number; application logic checks membership in both; no explicit FK |
| School User (SCHUSR) | UserNumber | HRD User (HRDUSR) | UserNumber | Shared user space | Inferred | Same pattern as EDUUSR; user number is consistent across all three user tables |

---

## 5. ERD Diagrams

> Entity names use the format `BusinessName_TABLE` so both business meaning and physical
> file name are visible in the rendered diagram.
> The diagram is split into two figures to stay within the mermaid.ink URL size limit.

---

### Figure 1a -- Core Domain: Discount Header, Detail Bands, Short Name Index

![Figure 1a -- Discount header core domain](diagrams/fig4a_erd_v2.jpg)

**Figure 1a:** Shows:
- **Discount Header (SGMDSH)** as the central entity (created/edited/deleted on SCRN2)
- One-to-many relationship to **Discount Detail Bands (SGMDSD)** -- cascade delete on header removal
- **Short Name Index (SGMDSHL1)** as a logical view of Discount Header keyed by short name (uniqueness enforcement)

---

### Figure 1b -- User Reference Tables

![Figure 1b -- User reference table relationships](diagrams/fig4b_erd_v2.jpg)

**Figure 1b:** Shows:
- **School User (SCHUSR)** linked to **Discount Header (SGMDSH)** as the UpdatedBy audit reference
- **School User (SCHUSR)** shared user number relationship to **Education User (EDUUSR)**
- **School User (SCHUSR)** shared user number relationship to **HRD User (HRDUSR)**

---

### Mermaid Source -- Diagram 1a (Core Domain)

```mermaid
erDiagram
    DiscountHeader_SGMDSH {
        num DiscountCode PK
        char Description
        char ShortName
        char StudentType
        char AuthorisedUserGroup
        num CreatedBy FK
        num UpdatedBy FK
    }
    DiscountDetailBands_SGMDSD {
        num DiscountCode PK
        num LevelFrom PK
        num LevelTo
        num DiscountRate
    }
    ShortNameIndex_SGMDSHL1 {
        char ShortName PK
    }
    DiscountHeader_SGMDSH ||--o{ DiscountDetailBands_SGMDSD : "has bands"
    DiscountHeader_SGMDSH ||--|{ ShortNameIndex_SGMDSHL1 : "indexed by short name"
```

### Mermaid Source -- Diagram 1b (User Reference Tables)

```mermaid
erDiagram
    DiscountHeader_SGMDSH {
        num DiscountCode PK
        char Description
        num UpdatedBy FK
    }
    SchoolUser_SCHUSR {
        num UserNumber PK
        char UserName
    }
    EducationUser_EDUUSR {
        num UserNumber PK
        char UserName
    }
    HRDUser_HRDUSR {
        num UserNumber PK
        char UserName
        char SupervisorFlag
    }
    SchoolUser_SCHUSR ||--o{ DiscountHeader_SGMDSH : "updated by"
    SchoolUser_SCHUSR ||--o| EducationUser_EDUUSR : "shared user number"
    SchoolUser_SCHUSR ||--o| HRDUser_HRDUSR : "shared user number"
```

---

## 6. Program-to-Table Access Matrix

| Program | Table (Business Name) | Physical File | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|---|
| SGM570 | System Control (MENUCTL) | MENUCTL | Yes | No | No | No | Load system name (CTLCTR) |
| SGM570 | School User (SCHUSR) | SCHUSR | Yes | No | No | No | Resolve updated-by user ID to name |
| SGM570 | Education User (EDUUSR) | EDUUSR | Yes | No | No | No | Identify EDU user type at startup |
| SGM570 | HRD User (HRDUSR) | HRDUSR | Yes | No | No | No | Identify HRD user type at startup |
| SGM570 | Short Name Index (SGMDSHL1) | SGMDSHL1 | Yes | No | No | No | Short name uniqueness check |
| SGM570 | Discount Header (SGMDSH) | SGMDSH | Yes | Yes | Yes | Yes | Main discount header file |
| SGM570 | Discount Detail Bands (SGMDSD) | SGMDSD | Yes | No | No | Yes | Cascade delete of bands on header delete |
| SGM571 | Discount Header (SGMDSH) | SGMDSH | Yes | No | No | No | Validate discount code exists |
| SGM571 | Discount Detail Bands (SGMDSD) | SGMDSD | Yes | Yes | Yes | Yes | Maintain discount band records |
| SGM572 | Discount Header (SGMDSH) | SGMDSH | Yes | No | No | No | Provide search list of discount codes |

---

## 7. Database Design Findings

| Issue | Table (Business Name) | Severity | Evidence | Recommendation |
|---|---|---|---|---|
| No FK constraint on Discount Detail Bands | Discount Header (SGMDSH), Discount Detail Bands (SGMDSD) | Warning | Cascade delete is application code only; crash mid-delete leaves orphaned SGMDSD records | Add a foreign key constraint on SGMDSD.SDSCDE referencing SGMDSH.SDSCDE with ON DELETE CASCADE |
| Tentative-write orphan risk on Discount Header | Discount Header (SGMDSH) | Warning | New header records written before SCRN2 is completed; abnormal termination leaves orphan records | Defer the write until all required fields are validated; or add a status flag and periodic cleanup |
| No explicit PK constraint in DDS on Discount Detail Bands | Discount Detail Bands (SGMDSD) | Warning | SGMDSD has UNIQUE keyword but composite key is implied | Validate that UNIQUE is defined on composite key SDSCDE+SDSLVF in production |
| Packed date/time fields instead of native SQL DATE | Discount Header (SGMDSH), School User (SCHUSR), Education User (EDUUSR), HRD User (HRDUSR) | Info | All date/time columns are 8,0 or 6,0 packed numeric | Migrate to native SQL DATE and TIME types during modernisation |
| Password stored in user tables | School User (SCHUSR), Education User (EDUUSR), HRD User (HRDUSR) | Critical | SCHPAS, EDUPAS, HRDPAS columns are 12-character fields; plain text risk | Migrate to system-level authentication (IBM i user profiles or LDAP) |
| No shared user identity table | School User (SCHUSR), Education User (EDUUSR), HRD User (HRDUSR) | Info | Three separate tables hold user data; synchronisation by application logic only | Consolidate into a single user table with a type/role column; add FK relationships |
| Short Name Index is a logical view, not a physical key | Discount Header (SGMDSH), Short Name Index (SGMDSHL1) | Info | SGMDSHL1 is a DDS logical file with PFILE(SGMDSH); no physical storage | Add a unique index on SGMDSH.SDSHRT in SQL DDL to enforce short name uniqueness |

---

## 8. Recommendations

| Area | Recommendation |
|---|---|
| Referential integrity | Add a FK constraint on Discount Detail Bands (SGMDSD.SDSCDE) referencing Discount Header (SGMDSH.SDSCDE) with ON DELETE CASCADE |
| Orphan record prevention | Use a status flag ('P'=provisional, 'A'=active) on Discount Header; mark active only after bands are saved; add cleanup job for stale provisional records |
| Password security | Confirm whether passwords in School User (SCHUSR), Education User (EDUUSR), HRD User (HRDUSR) are plain text or hashed. Migrate to IBM i user profile authentication. |
| User table consolidation | Merge School User (SCHUSR), Education User (EDUUSR), HRD User (HRDUSR) into a single user table with a role/type column |
| Date/time storage | Convert all packed date/time fields to native SQL DATE and TIME types during modernisation |
| Short name uniqueness | Add a unique index on Discount Header (SGMDSH.SDSHRT) to enforce uniqueness at the database level |
| Band overlap | Add a check constraint or trigger to enforce non-overlapping level ranges within the same discount code on Discount Detail Bands (SGMDSD) |
| Index design | Existing keys on Discount Header (SGMDSH), Discount Detail Bands (SGMDSD), and Short Name Index (SGMDSHL1) are adequate. Consider adding an index on SGMDSD.SDSCDE alone for faster band lookup. |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD (entity names are physical table names only) |
| 2.0 | December 2026 | Entity names updated to `BusinessName_TABLE` format in Mermaid diagrams. New diagram images fig4a_erd_v2.jpg and fig4b_erd_v2.jpg rendered and embedded. All relationship, inventory, and access matrix sections updated to use full business names throughout. |
