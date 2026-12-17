# Student Details Enquiry
## Entity Relationship Diagram

**Module:** Student Details Enquiry
**Primary Program:** SST825CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSLNAM "Last Name (20A)"
    }
    STUDENT_MOVEMENT {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal SSMCSD PK "Start Date (8,0)"
        decimal SSMCED "End Date (8,0)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STRNUM "School Number (3,0)"
    }
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBSTS "Status (1A)"
    }
    SCHOOL_USER_ACCESS {
        decimal INNUMB PK "User Number (5,0)"
        decimal SCHDFS "Default School (1A)"
        decimal SCHALN "Access Level (2,0)"
    }
    MENU_USER_PROFILE {
        char USERID PK "User ID (10A)"
        decimal MENUSR "User Number (5,0)"
    }
    SPECIAL_ACCESS {
        char SCHPGM PK "Program Name (8A)"
        decimal SCHPSL "Access Level (2,0)"
    }

    STUDENT_MASTER ||--o{ STUDENT_MOVEMENT : "has movements"
    STUDENT_MOVEMENT }o--|| CLASS_MASTER : "in class"
    STUDENT_MASTER ||--o| GLOBAL_MEMBERSHIP : "linked by member"
    MENU_USER_PROFILE ||--|| SCHOOL_USER_ACCESS : "access level"
    SPECIAL_ACCESS ||--o{ GLOBAL_MEMBERSHIP : "inactive override"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Master | SSTMST | Student Number | Primary display data |
| Student Movement | SSTMTM | Student + Class + Date | Class history |
| Class Master | SGMCLS | Class Number | Class info |
| Global Membership | ECMMBR | Member Number | EMBSTS checked for inactive |
| School User Access | SCHUAL | User Number | Access level lookup |
| Menu User Profile | MENUPRF | User ID | Gets internal user number |
| Member Cross-Reference | MKTCIDL1 | Source 'C' + Student | Gets member number |
| Special Access | SCHPAL | Program 'SST604A' | Override for inactive member |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| Special authority is SST604A not SST825A | Shares the same override with Student Class Enquiry (SST604) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
