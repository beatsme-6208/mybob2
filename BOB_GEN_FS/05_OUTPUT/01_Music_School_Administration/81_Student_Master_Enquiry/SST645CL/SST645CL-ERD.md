# Student Master Enquiry
## Entity Relationship Diagram

**Module:** Student Master Enquiry
**Primary Program:** SST645CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSLNAM "Last Name (20A)"
        decimal SSMSCD "Created Date (8,0)"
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
        char EMBSTS "Membership Status (1A)"
    }
    SPECIAL_ACCESS {
        char SCHPGM PK "Program Name (8A)"
        decimal SCHPSL "Access Level (2,0)"
    }

    STUDENT_MASTER ||--o{ STUDENT_MOVEMENT : "has movements"
    STUDENT_MOVEMENT }o--|| CLASS_MASTER : "in class"
    STUDENT_MASTER ||--o| GLOBAL_MEMBERSHIP : "linked by member number"
    SPECIAL_ACCESS ||--o{ GLOBAL_MEMBERSHIP : "controls access to inactive"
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
| Member Cross-Reference | MKTCIDL1 | Source 'C' + Student Number | Gets member number |
| School User Access | SCHUALL1 | User + Default flag | Restricts to authorised schools |
| Special Access | SCHPAL | Program 'SST645A' | Override for inactive member access |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| Inactive membership block added 27/07/2022 | Pre-2022 access patterns may differ |
| Special authority SST645A in SCHPAL provides override | Access control is per-program, not per-user-role |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
