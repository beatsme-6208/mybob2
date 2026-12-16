# SGM581 -- Age Group Table Maintenance
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM581 -- Age Group Table Maintenance

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- Age Group Table
6. Database Design Findings
7. Mermaid Diagram Source

---

## 1. Overview

SGM581 / SGM597 maintain the Age Group Table (SGMAGE). This is a simple single-entity maintenance module. The only relational reference is to the School User Master (SCHUSR) for audit display. SGMAGE is also referenced externally by the KIOSK Course Schedule Upload module for age validation.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    AgeGroupTable {
        int AgeGroupCode PK
        string Description
        string ShortName
        decimal LowerAgeLimit
        decimal UpperAgeLimit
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
    CourseUnitAdditionalInfo {
        int CourseUnitNumber PK
        int AgeGroupCode FK
        string OtherFields
    }
    AgeGroupTable ||--o{ CourseUnitAdditionalInfo : "categorises"
    SchoolUserMaster ||--o{ AgeGroupTable : "audit by"
```

---

## 3. Entity Descriptions

| Entity Name | Physical File | Description | Access in SGM581 |
|---|---|---|---|
| Age Group Table | SGMAGE | Each age group code, description, short name, and age range | Full create and update (delete disabled) |
| School User Master | SCHUSR | Resolves user number to name for audit display on the detail screen | Read |
| System Configuration | MENUCTL | School name and screen identifier for screen header | Read |
| Course Unit Additional Info | SGMCCA | External reference -- uses Age Group Code from SGMAGE for age validation | External (read by KSC502) |

---

## 4. Relationship Descriptions

### R-001: Age Group Table to Course Unit Additional Info (External Reference)

**Type:** One-to-many (externally referenced)
**Key:** AgeGroupCode (SMAGCD in SGMAGE referenced by SGMCCA.SGANUM)
**Direction:** Each age group may apply to many course units.
**Enforcement:** No DDS referential constraint. External reference confirmed in KSC502 source analysis.

### R-002: School User Master to Age Group Table (Audit Reference)

**Type:** Many-to-one (reference only)
**Key:** CreatedBy and UpdatedBy in SGMAGE resolve to UserNumber in SCHUSR
**Purpose:** Display of user name alongside audit numbers on the detail screen.
**Enforcement:** None -- name lookup fails gracefully (blank name) if user not found.

---

## 5. Field Reference -- Age Group Table (SGMAGE)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Age Group Code | SMAGCD | 3,0 | Primary key (UNIQUE, auto-assigned; immutable after creation) |
| Description | SMADSC | 40A | Full description of the age group |
| Short Name | SMASHT | 8A | Short code reference |
| Lower Age Limit | SMAMIN | 5,2 | Minimum age in decimal years |
| Upper Age Limit | SMAMAX | 5,2 | Maximum age in decimal years |
| Created Date | SMACDT | 8,0 | Audit: creation date (YMD format) |
| Created Time | SMACTI | 6,0 | Audit: creation time |
| Created By | SMACID | 5,0 | Audit: created by user number |
| Updated Date | SMAUDT | 8,0 | Audit: last update date |
| Updated Time | SMAUTI | 6,0 | Audit: last update time |
| Updated By | SMAUID | 5,0 | Audit: last updated by user number |

---

## 6. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | Delete is permanently disabled at the application layer. If an incorrect record is created, the only removal path is direct database access with DBA authority. | Medium | Consider implementing a 'soft delete' (status flag) rather than hard deletion to allow controlled deactivation of age groups. |
| F-002 | No referential constraint enforces that SGMCCA.SGANUM references a valid SGMAGE.SMAGCD. If an age group code is ever removed (via DBA access), SGMCCA records with that code would become orphans. | Medium | Add a SQL foreign key constraint on SGMCCA.SGANUM referencing SGMAGE.SMAGCD. |
| F-003 | The DDS source TEXT for SGMAGE contains a typo: 'Age Graoup Table File'. This is cosmetic only but indicates the DDS source was not reviewed after initial entry. | Low | Correct the TEXT keyword in a future DDS maintenance cycle. |
| F-004 | Dates are stored as packed decimal (YYYYMMDD) in SGMAGE. No SQL DATE type is used. Date arithmetic for age range calculations is handled externally by the calling program. | Low | Migrate to SQL DATE type in a modernised schema. |
| F-005 | The auto-assignment uses SETGT *HIVAL + READP which correctly finds the highest existing code. If SGMAGE is empty, the code defaults to 1 (via indicator 95 on READP). This logic is correct but fragile -- if codes are ever reused or the auto-assign logic changes, gaps cannot be filled. | Low | Document auto-assignment behaviour; consider a sequence object in a modernised system. |

---

## 7. Mermaid Diagram Source

```mermaid
erDiagram
    AgeGroupTable {
        int AgeGroupCode PK
        string Description
        string ShortName
        decimal LowerAgeLimit
        decimal UpperAgeLimit
    }
    SchoolUserMaster {
        int UserNumber PK
        string UserName
    }
    CourseUnitAdditionalInfo {
        int CourseUnitNumber PK
        int AgeGroupCode FK
    }
    AgeGroupTable ||--o{ CourseUnitAdditionalInfo : categorises
    SchoolUserMaster ||--o{ AgeGroupTable : audit
```

---

*End of SGM581 ERD Document*
*Generated: December 2026*
