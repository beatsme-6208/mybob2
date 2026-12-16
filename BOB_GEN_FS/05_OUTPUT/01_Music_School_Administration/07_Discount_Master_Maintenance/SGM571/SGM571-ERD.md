# SGM571 -- Discount Details Maintenance
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM571 -- Discount Details Maintenance

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- Discount Code Header
6. Field Reference -- Discount Band Detail
7. Database Design Findings
8. Mermaid Diagram Source

---

## 1. Overview

SGM571 maintains Discount Band Detail records (SGMDSD). Each band belongs to a Discount Code Header (SGMDSH) and defines a numeric range (Level From to Level To) with a Discount Rate. The key files are:
- **Discount Code Header** (SGMDSH) -- parent record for each discount code.
- **Discount Band Detail** (SGMDSD) -- child records; composite key is Discount Code + Level From.
- **School User Master** (SCHUSR) -- reference for audit name display only.
- **Education User Master** (EDUUSR) and **HRD User Master** (HRDUSR) -- used at startup for user type identification.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    DiscountCodeHeader {
        int DiscountCode PK
        string Description
        string ShortName
        string StudentType
        string UserGroup
        int CreatedDate
        int CreatedBy
        int UpdatedDate
        int UpdatedBy
    }
    DiscountBandDetail {
        int DiscountCode PK-FK
        int LevelFrom PK
        int LevelTo
        decimal DiscountRate
        int CreatedDate
        int CreatedTime
        int CreatedBy
        int UpdatedDate
        int UpdatedTime
        int UpdatedBy
    }
    SchoolUserMaster {
        int UserNumber PK
        string UserName
    }
    DiscountCodeHeader ||--o{ DiscountBandDetail : "has bands"
    SchoolUserMaster ||--o{ DiscountBandDetail : "audit created-updated by"
```

---

## 3. Entity Descriptions

| Entity Name | Physical File | Description | Access in SGM571 |
|---|---|---|---|
| Discount Code Header | SGMDSH | Parent record for each discount code -- holds description, short name, student type, and user group | Read-only reference |
| Discount Band Detail | SGMDSD | Each discount band -- Level From + Level To + Discount Rate for a code | Full CRUD (create, read, update, delete) |
| School User Master | SCHUSR | Resolves user number to name for audit display on the detail screen | Read |
| Education User Master | EDUUSR | Identifies EDU-type users at startup | Read |
| HRD User Master | HRDUSR | Identifies HRD-type users at startup | Read |
| System Configuration | MENUCTL | Provides school name and screen identifier for screen header | Read |

---

## 4. Relationship Descriptions

### R-001: Discount Code Header to Discount Band Detail (Confirmed -- DDS / Application)

**Type:** One-to-many
**Joining Key:** DiscountCode (SDSCDE in SGMDSH = SDSCDE in SGMDSD -- first component of SGMDSD composite key)
**Direction:** Discount Code Header is the parent; Discount Band Detail records are children.
**Enforcement:** Application-level only. The RPG program chains SGMDSH to validate the code before accessing SGMDSD. No DDS referential constraint links the two files.

### R-002: School User Master to Discount Band Detail (Reference)

**Type:** Reference only (many-to-one)
**Key:** UpdatedBy (SDSUID in SGMDSD to SCHNUM in SCHUSR)
**Purpose:** Resolves the user number to a readable name for display on the detail entry screen. No cascading behaviour.

### R-003: Education / HRD User Master (Startup Reference)

**Type:** Reference
**Key:** User profile number at startup
**Purpose:** Determines user type (EDU, HRD, or both) to filter the discount code search popup. Not a persistent relationship to SGMDSD.

---

## 5. Field Reference -- Discount Code Header (SGMDSH)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Discount Code | SDSCDE | 2,0 | Primary key |
| Description | SDSDSC | 40A | Full discount description |
| Short Name | SDSHRT | 8A | Short code for the discount |
| Student Type | SDSSTY | 1A | Student type code |
| User Group | SDSUSR | 1A | User group code |
| Created Date | SDSCDT | 8,0 | Audit: creation date (YMD) |
| Created By | SDSCID | 5,0 | Audit: created by user number |
| Updated Date | SDSUDT | 8,0 | Audit: last update date |
| Updated By | SDSUID | 5,0 | Audit: last updated by user number |

---

## 6. Field Reference -- Discount Band Detail (SGMDSD)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Discount Code | SDSCDE | 2,0 | First key component -- links to Discount Code Header |
| Level From | SDSLVF | 2,0 | Second key component -- immutable after creation |
| Level To | SDSLVT | 2,0 | Upper bound of the discount band |
| Discount Rate | SDSRAT | 5,2 | Discount percentage (0.01 to 100.00) |
| Created Date | SDSCDT | 8,0 | Audit: creation date (YMD) |
| Created Time | SDSCTI | 6,0 | Audit: creation time |
| Created User | SDSCID | 5,0 | Audit: created by user number |
| Updated Date | SDSUDT | 8,0 | Audit: last update date |
| Updated Time | SDSUTI | 6,0 | Audit: last update time |
| Updated User | SDSUID | 5,0 | Audit: last updated by user number |

---

## 7. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | No DDS referential constraint links Discount Band Detail (SGMDSD) to Discount Code Header (SGMDSH). An orphan SGMDSD could exist for a deleted SGMDSH. | Medium | Add a referential constraint (or SQL FK): SGMDSD.SDSCDE references SGMDSH.SDSCDE with CASCADE DELETE. |
| F-002 | Level From (SDSLVF) is part of the composite primary key and therefore immutable after creation. This is a structural limitation -- to change a Level From value, the entire band must be deleted and re-added. | Medium | Consider a surrogate key design in a modernised version to allow Level From updates. |
| F-003 | Overlap validation is enforced only at application level (sequential read). It is not enforced by any database constraint. Direct SQL updates to SGMDSD could create overlapping bands. | Medium | Add database-level CHECK constraints or triggers to enforce non-overlapping ranges, or document as a known gap in direct-access policy. |
| F-004 | A tentative SGMDSD row (SDSLVT=0, SDSRAT=0) is written before the user enters the detail screen. An abnormal job termination leaves this placeholder. The parent SGMDSH orphan guard in SGM570 may detect SGMDSD records but does not check whether they are tentative. | High | Implement SQL transaction wrapping (COMMIT/ROLLBACK) in a modernised version to eliminate tentative record patterns. |
| F-005 | The SDSCDE field is 2 digits (0-99). This limits the total number of distinct discount codes to 100. | Low | Assess whether the current range is adequate for future business growth; consider widening to 3 digits if more codes are anticipated. |

---

## 8. Mermaid Diagram Source

```mermaid
erDiagram
    DiscountCodeHeader {
        int DiscountCode PK
        string Description
        string ShortName
        string StudentType
        string UserGroup
    }
    DiscountBandDetail {
        int DiscountCode PK-FK
        int LevelFrom PK
        int LevelTo
        decimal DiscountRate
    }
    SchoolUserMaster {
        int UserNumber PK
        string UserName
    }
    DiscountCodeHeader ||--o{ DiscountBandDetail : "has bands"
    SchoolUserMaster ||--o{ DiscountBandDetail : "audit by"
```

---

*End of SGM571 ERD Document*
*Generated: December 2026*
