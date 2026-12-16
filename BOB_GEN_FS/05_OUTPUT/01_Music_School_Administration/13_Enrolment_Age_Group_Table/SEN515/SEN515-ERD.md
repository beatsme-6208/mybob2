# SEN515 -- Enrolment Age Group Table Maintenance
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SEN515 -- Enrolment Age Group Table Maintenance

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- Enrolment Age Group Table
6. Database Design Findings
7. Mermaid Diagram Source

---

## 1. Overview

SEN515 maintains the Enrolment Age Group Table (SENAGT). It is a simple single-entity module. Unlike SGMAGE (maintained by SGM581), SENAGT has no audit fields. The only relational reference is to MENUCTL for the screen header. The table is used by the student enrolment process to categorise students by age group.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    EnrolmentAgeGroupTable {
        int AgeGroupCode PK
        string Description
        string ShortName
        decimal LowerAgeLimit
        decimal UpperAgeLimit
    }
    SystemConfiguration {
        int Key PK
        string SchoolName
        string ScreenId
    }
    EnrolmentAgeGroupTable }o--|| SystemConfiguration : "header from"
```

---

## 3. Entity Descriptions

| Entity Name | Physical File | Description | Access in SEN515 |
|---|---|---|---|
| Enrolment Age Group Table | SENAGT | Age group codes used for student enrolment age categorisation | Full create and update (delete disabled) |
| System Configuration | MENUCTL | School name and screen identifier for screen header | Read |

---

## 4. Relationship Descriptions

### R-001: Enrolment Age Group Table -- Standalone

SENAGT is a standalone reference table. No DDS relationships are defined to other student or course files within the SEN515 module. The table is consumed externally by the enrolment process, but those relationships are defined in the enrolment programs, not in SENAGT itself.

### R-002: System Configuration (MENUCTL) -- Header Reference

MENUCTL is opened at startup, chained once (key=1) for school name and screen ID, then closed. No data relationship to SENAGT.

---

## 5. Field Reference -- Enrolment Age Group Table (SENAGT)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Age Group Code | SENGCD | 3,0 | Primary key (auto-assigned; no UNIQUE keyword in DDS) |
| Description | SENDSC | 40A | Full description of the age group |
| Short Name | SENSNM | 8A | Short code reference |
| Lower Age Limit | SENMIN | 5,2 | Minimum age in decimal years |
| Upper Age Limit | SENMAX | 5,2 | Maximum age in decimal years |

**Comparison with SGMAGE (SGM581 Age Group Table):**

| Attribute | SENAGT (Enrolment) | SGMAGE (Course/Fee) |
|---|---|---|
| Audit fields | None | Yes (created/updated date, time, user) |
| UNIQUE in DDS | No | Yes |
| Delete available | No (commented out) | No (commented out April 2007) |
| Called from | SEN515 | SGM581/SGM597 |
| Search program | SEN517 | SGM583 (or SEN517 from SGM581) |

---

## 6. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | SENAGT does not have the UNIQUE keyword in its DDS source. The application-level auto-assign logic prevents duplicates in normal use, but direct SQL inserts could create duplicate codes. | Medium | Add UNIQUE constraint to SENAGT.SENGCD at the DDS or SQL level. |
| F-002 | SENAGT has no audit fields. There is no record of who created or last modified an enrolment age group, or when. | Medium | Add created/updated date, time, and user fields to match governance requirements and align with SGMAGE structure. |
| F-003 | The delete function is present in source code but commented out. It is unclear whether this was intentional or a temporary measure. | Low | Formally document the business decision. If deletion should not be allowed, remove the commented code entirely. If deletion should be re-enabled, complete and test the implementation. |
| F-004 | The relationship between SENAGT and the student enrolment programs is not defined within SENAGT itself. Any changes to age group codes require searching across all enrolment programs for impact. | Low | Document all consuming programs in a dependency matrix during migration planning. |

---

## 7. Mermaid Diagram Source

```mermaid
erDiagram
    EnrolmentAgeGroupTable {
        int AgeGroupCode PK
        string Description
        string ShortName
        decimal LowerAgeLimit
        decimal UpperAgeLimit
    }
    SystemConfiguration {
        int Key PK
        string SchoolName
    }
    EnrolmentAgeGroupTable }o--|| SystemConfiguration : header
```

---

*End of SEN515 ERD Document*
*Generated: December 2026*
