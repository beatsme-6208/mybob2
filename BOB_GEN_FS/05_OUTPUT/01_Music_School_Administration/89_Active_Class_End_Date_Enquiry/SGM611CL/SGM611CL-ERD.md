# Active Class End Date Enquiry
## Entity Relationship Diagram

**Module:** Active Class End Date Enquiry
**Primary Program:** SGM611CL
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
        decimal SCLEND "End Date YYYYMMDD (8,0)"
    }
    CLASS_SCHEDULE {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal TCHNUM "Teacher Number (5,0)"
    }
    TEACHER_MASTER {
        decimal TCHNUM PK "Teacher Number (5,0)"
        char TNAME "Teacher Name (40A)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }
    STUDENT_MOVEMENT {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STUDN PK "Student Number (8,0)"
    }

    CLASS_MASTER ||--o| CLASS_SCHEDULE : "has schedule"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "teacher"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course"
    CLASS_MASTER }o--|| STORE_REFERENCE : "school"
    CLASS_MASTER ||--o{ STUDENT_MOVEMENT : "has students"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Class Master L2 | SGMCLSL2 | - | Active classes logical |
| Class Master | SGMCLS | Class Number | Class details |
| Class Schedule | SGMCLJ | Class Number | Teacher and schedule |
| Teacher Master | STCMST | Teacher Number | Teacher name |
| Course Unit | SGMCCU / SGMCCUL1 | Course Unit | Course |
| Store Reference | TBLSTR | Store Number | School name |
| Student Movement L2 | SSTMTML2 | - | Student count for class |
| Session Work | WRKSST | Session member | Required by SGM600 if called |

---

## Critical Findings

| Finding | Impact |
|---|---|
| MTDFLG='Y' allows end date update | Not purely read-only from menu |
| WRKSST required because SGM600 may be called | MBRGET/ADDMBR must be available |
| MBRGET / ADDMBR / ZAPMBR not confirmed | Program failure risk |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
