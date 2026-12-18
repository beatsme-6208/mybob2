# SFC576 ERD -- Franchise Teacher Class Enquiry

> **Module:** Franchise Teacher Class Enquiry (SFC576)
> **Document Version:** v1
> **Generated:** December 2026

---

## 1. Executive Summary

| Item | Description |
|---|---|
| Number of database files | 8 (7 application files + 1 system file) |
| Confirmed relationships | 2 |
| Inferred relationships | 3 |
| Unresolved tables | 0 |
| Major domains | Franchise Management, Teacher Master, Course Unit |
| Key findings | SFCCLJL1 is a logical file over SFCCLJ; SGMCCUL1 is a logical file over SGMCCU |

---

## 2. Schema and Table Inventory

| Entity | File Name | Description | Access |
|---|---|---|---|
| Franchise Class Schedule | SFCCLJL1 | Logical file -- franchise class journal/schedule by teacher, franchise, class | Read |
| Franchise Class Definition | SFCCLS | Class definition for franchise schools | Read |
| Franchise Master | SFCMST | Franchisee organisation master | Read |
| Franchise School | SFCSTR | Franchise school location records | Read |
| Teacher Master | STCMST | Teacher profile and status | Read |
| Course Unit Master | SGMCCUL1 | Logical file -- course unit by short name | Read |
| Reference Table Values | TBLFLDL1 | Logical file -- field default values by table name | Read |
| Menu Control | MENUCTL | System control: date, centre code | Read |

---

## 3. Relationship Catalogue

| Parent Entity | Key | Child Entity | Key | Type | Status |
|---|---|---|---|---|---|
| Teacher Master | Teacher Number | Franchise Class Schedule | Teacher Number | One teacher to many class schedule records | Confirmed |
| Franchise Master | Franchise Id | Franchise School | Franchise Id | One franchisee to many schools | Confirmed |
| Franchise School | Franchise Id + School Number | Franchise Class Schedule | Franchise Id + School Number | One school to many class schedule records | Inferred |
| Course Unit Master | Course Unit Short Name | Franchise Class Schedule | Course Unit Short Name | One course unit to many scheduled classes | Inferred |
| Franchise Class Definition | Class Id | Franchise Class Schedule | Class Id | One class definition to many schedule rows | Inferred |

---

## 4. Mermaid ERD Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
        varchar TeacherType
    }
    FRANCHISE_CLASS_SCHEDULE {
        decimal TeacherNumber FK
        decimal FranchiseId FK
        decimal SchoolNumber FK
        varchar CourseUnitCode FK
        varchar ClassId FK
        date ClassStartDate
        varchar DayCode
        decimal StartTime
        decimal EndTime
        decimal ClassSize
        decimal TeachingMonth
    }
    FRANCHISE_CLASS_DEFINITION {
        varchar ClassId PK
        decimal FranchiseId FK
        decimal SchoolNumber FK
        decimal ClassSize
        varchar CourseUnitCode FK
    }
    FRANCHISE_MASTER {
        decimal FranchiseId PK
        decimal RoyaltyFlag
    }
    FRANCHISE_SCHOOL {
        decimal FranchiseId FK
        decimal SchoolNumber PK
        varchar SchoolShortName
    }
    COURSE_UNIT_MASTER {
        varchar CourseUnitCode PK
        varchar CourseUnitShortName
        varchar CourseDescription
    }
    TEACHER_MASTER ||--o{ FRANCHISE_CLASS_SCHEDULE : "teaches"
    FRANCHISE_MASTER ||--o{ FRANCHISE_SCHOOL : "operates"
    FRANCHISE_SCHOOL ||--o{ FRANCHISE_CLASS_SCHEDULE : "hosts"
    COURSE_UNIT_MASTER ||--o{ FRANCHISE_CLASS_SCHEDULE : "offered as"
    FRANCHISE_CLASS_DEFINITION ||--o{ FRANCHISE_CLASS_SCHEDULE : "defines"
```

---

## 5. Database Design Findings

| Issue | Entity | Severity | Evidence | Recommendation |
|---|---|---|---|---|
| SFCCLJL1 is a logical file | Franchise Class Schedule | Info | F-spec uses SFCCLJL1; physical file is SFCCLJ | Document the physical file (SFCCLJ); the logical provides keyed access by teacher+franchise |
| SGMCCUL1 is a logical file | Course Unit Master | Info | F-spec uses SGMCCUL1 | Document physical SGMCCU |
| Franchise + School filter uses SFCSTR | Franchise School | Info | SFCSTR chained with composite franchise+school key | SFCSTR is the franchise school master used for validation |
| No explicit FK enforcement | Multiple | Warning | All relationships inferred from CHAIN/READE patterns | Add database-level FK constraints during modernisation |

---

## 6. Recommendations

| Area | Recommendation |
|---|---|
| Referential integrity | Add FK constraints from class schedule to teacher master, franchise school, and course unit master |
| Naming conventions | Confirm SFC (Franchise), STC (Teacher), SGM (School/Course) prefix usage |
| Index design | Ensure composite key index on teacher+franchise+school exists on SFCCLJL1 physical base |
| Inferred relationships | Validate SFCCLJ physical file structure with database owner |

---

*End of SFC576-ERD.md*
