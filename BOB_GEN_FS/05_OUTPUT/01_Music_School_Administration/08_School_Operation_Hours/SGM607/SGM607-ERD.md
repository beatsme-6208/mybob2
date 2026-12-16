# SGM607 -- School Operation Hours Maintenance
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM607 -- School Operation Hours Maintenance

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- School Operation Hour Master
6. Database Design Findings
7. Mermaid Diagram Source

---

## 1. Overview

SGM607 maintains the School Operation Hour Master (SGMOPN). Each record links a school to an effective opening and closing hour schedule for a date range. Three reference files are used for validation: the school reference table, the opening hours schedule catalogue, and the closing hours schedule catalogue.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    SchoolOperationHourMaster {
        int SchoolNumber PK
        int EffectiveStartDate PK
        string OpeningHourCode FK
        string ClosingHourCode FK
        int EndDate
        int CreatedDate
        int CreatedTime
        int CreatedBy
        int UpdatedDate
        int UpdatedTime
        int UpdatedBy
    }
    OpeningHoursSchedule {
        string OpeningHourCode PK
        string Description
    }
    ClosingHoursSchedule {
        string ClosingHourCode PK
        string Description
    }
    SchoolReference {
        int SchoolNumber PK
        string SchoolName
    }
    SchoolReference ||--o{ SchoolOperationHourMaster : "operates under"
    OpeningHoursSchedule ||--o{ SchoolOperationHourMaster : "opening schedule"
    ClosingHoursSchedule ||--o{ SchoolOperationHourMaster : "closing schedule"
```

---

## 3. Entity Descriptions

| Entity Name | Physical File | Description | Access in SGM607 |
|---|---|---|---|
| School Operation Hour Master | SGMOPN | Each record links a school and effective date to opening/closing schedules | Full CRUD |
| Opening Hours Schedule | SGMOPH | Catalogue of valid opening hour schedule codes | Read (validation) |
| Closing Hours Schedule | SGMCLH | Catalogue of valid closing hour schedule codes | Read (validation) |
| School Reference | TBLSTR | Catalogue of valid school numbers | Read (validation) |
| System Configuration | MENUCTL | School name and screen identifier for screen header | Read |

---

## 4. Relationship Descriptions

### R-001: School Reference to School Operation Hour Master

**Type:** One-to-many
**Key:** SchoolNumber (STRNUM in SGMOPN validates against TBLSTR)
**Direction:** Each school may have many operation hour periods.
**Enforcement:** Application-level validation only. No DDS referential constraint.

### R-002: Opening Hours Schedule to School Operation Hour Master

**Type:** One-to-many
**Key:** OpeningHourCode (SOPCOD in SGMOPN validates against SGMOPH.SOPCOD)
**Direction:** One opening schedule code may apply to many school operation hour records.
**Enforcement:** Application-level chain validation only.

### R-003: Closing Hours Schedule to School Operation Hour Master

**Type:** One-to-many
**Key:** ClosingHourCode (SCLCOD in SGMOPN validates against SGMCLH.SCLCOD)
**Direction:** One closing schedule code may apply to many school operation hour records.
**Enforcement:** Application-level chain validation only.

---

## 5. Field Reference -- School Operation Hour Master (SGMOPN)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| School Number | STRNUM | 3,0 | First key component |
| Effective Start Date | STREDT | 8,0 | Second key component (stored YMD; entered DDMMYYYY) |
| Opening Hour Code | SOPCOD | 3A | References Opening Hours Schedule catalogue |
| Closing Hour Code | SCLCOD | 3A | References Closing Hours Schedule catalogue |
| End Date | STRNDT | 8,0 | Optional end date (0 = open-ended) |
| Created Date | SOPCDT | 8,0 | Audit: creation date (YMD) |
| Created Time | SOPCTI | 6,0 | Audit: creation time |
| Created By | SOPCID | 5,0 | Audit: created by user number |
| Updated Date | SOPUDT | 8,0 | Audit: last update date |
| Updated Time | SOPUTI | 6,0 | Audit: last update time |
| Updated By | SOPUID | 5,0 | Audit: last updated by user number |

---

## 6. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | No DDS referential constraints link SGMOPN to SGMOPH, SGMCLH, or TBLSTR. Direct SQL inserts could create records with invalid school numbers or hour codes. | Medium | Add SQL foreign key constraints in a modernised schema. |
| F-002 | The system does not prevent overlapping effective periods for the same school. Two records for school X could both be valid for the same date. | Medium | Add a database-level constraint or application check to reject overlapping date ranges per school. |
| F-003 | The opening hour code validation at the application layer fires both the blank check and the reference check without an ELSE clause, meaning both errors could display on the same validation cycle. | Low | Restructure validation logic to use proper IF/ELSE in a modernised version. |
| F-004 | Dates are stored in YMD (YYYYMMDD) format as packed decimal. Standard SQL DATE type would provide better date arithmetic and constraint support. | Low | Use DATE data type in a modernised version. |

---

## 7. Mermaid Diagram Source

```mermaid
erDiagram
    SchoolOperationHourMaster {
        int SchoolNumber PK
        int EffectiveStartDate PK
        string OpeningHourCode
        string ClosingHourCode
        int EndDate
    }
    OpeningHoursSchedule {
        string OpeningHourCode PK
    }
    ClosingHoursSchedule {
        string ClosingHourCode PK
    }
    SchoolReference {
        int SchoolNumber PK
    }
    SchoolReference ||--o{ SchoolOperationHourMaster : operates
    OpeningHoursSchedule ||--o{ SchoolOperationHourMaster : opening
    ClosingHoursSchedule ||--o{ SchoolOperationHourMaster : closing
```

---

*End of SGM607 ERD Document*
*Generated: December 2026*
