# Class Master Enquiry
## Entity Relationship Diagram

**Module:** Class Master Enquiry
**Primary Program:** SGM602CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        char SCLSTS "Status (1A)"
        decimal STRNUM "School Number (3,0)"
        decimal SGUNUM "Course Unit Number (6,0)"
        char SCLTYP "Class Type (1A)"
    }
    CLASS_SCHEDULE {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal TCHNUM "Teacher Number (5,0)"
        char SCHLDY "Schedule Day (1A)"
        decimal SCHLTM "Schedule Time (4,0)"
    }
    TEACHER_MASTER {
        decimal TCHNUM PK "Teacher Number (5,0)"
        char TNAME "Teacher Name (40A)"
    }
    COURSE_CODE {
        char SGCSNM PK "Course Short Name (8A)"
        char SGCDSC "Course Description (40A)"
    }

    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedules"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER }o--|| COURSE_CODE : "course"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Class Master | SGMCLS | Class Number | Primary data source |
| Class Master L1 | SGMCLML1 | Alternate key | Secondary access path |
| Class Master Logical | SGMCLM | - | Alternate logical |
| Class Schedule | SGMCLJ | Class Number | Active schedule dates |
| Class Schedule L1 | SGMCLJL1 | Alternate key | Latest schedule fallback |
| Teacher Master | STCMST | Teacher Number | Teacher name |
| Course Code Control | SGMCCT | Course Code | Course name |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| CLNUM=99999999 disables row selection | Enquiry-only mode from menu |
| On Demand class restricted to authorised users (13/12/2010) | Access control per class type |
| Two search modes | Different logical files and key sets |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
