# Student Class Enquiry
## Entity Relationship Diagram

**Module:** Student Class Enquiry
**Primary Program:** SST604CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSFRA "Other Membership (20A)"
        char SSNIC "NRIC (12A)"
    }
    STUDENT_MOVEMENT {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal SSMCSD PK "Start Date (8,0)"
        decimal SSMCED "End Date (8,0)"
        char SSMFOC "FOC Flag (1A)"
        char SSMDSC "Discount Flag (1A)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STRNUM "School Number (3,0)"
    }
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBSTS "Status (1A)"
    }
    STUDENT_DISCOUNT {
        decimal STUDN PK "Student Number (8,0)"
        char DSTYPE "Discount Type (2A)"
    }
    OTHER_MEMBERSHIP {
        decimal STUDN PK "Student Number (8,0)"
        char MEMTYPE "Membership Type (2A)"
    }
    SPECIAL_ACCESS {
        char SCHPGM PK "Program Name (8A)"
        decimal SCHPSL "Access Level (2,0)"
    }

    STUDENT_MASTER ||--o{ STUDENT_MOVEMENT : "has movements"
    STUDENT_MOVEMENT }o--|| CLASS_MASTER : "in class"
    STUDENT_MASTER ||--o| GLOBAL_MEMBERSHIP : "linked by member"
    STUDENT_MASTER ||--o{ STUDENT_DISCOUNT : "discount history"
    STUDENT_MASTER ||--o{ OTHER_MEMBERSHIP : "other memberships"
    SPECIAL_ACCESS ||--o{ GLOBAL_MEMBERSHIP : "inactive override"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Master | SSTMST | Student Number | Primary display; NRIC masked to last 4 |
| Student Movement | SSTMTM | Student + Class + Date | Subfile data source |
| Class Master | SGMCLS | Class Number | Class info, school, teacher |
| Global Membership | ECMMBR | Member Number | EMBSTS checked for inactive |
| Student Discount | SSTDSH | Student Number | FOC/Discount status |
| Other Membership | SSTMSY | Student Number | Hometeam/SSFRA |
| Payment Master | SPMPSY | - | Payment status |
| Menu User Profile | MENUPRF | User ID | User number lookup |
| Special Access | SCHPAL | Program 'SST604A' | Override for inactive member |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry (from CLP) | MTDFLG='M' passed; modify mode behaviour depends on caller context |
| No authentication in CLP | Any user can invoke directly |
| SST604 called from multiple programs | MTDFLG controls behaviour; different callers pass different flags |
| NRIC privacy masking added 15/07/2019 | Earlier versions showed full NRIC |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
