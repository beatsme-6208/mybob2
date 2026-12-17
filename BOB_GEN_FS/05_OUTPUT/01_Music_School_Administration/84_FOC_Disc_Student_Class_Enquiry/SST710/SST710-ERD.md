# FOC/Disc Student Class Enquiry
## Entity Relationship Diagram

**Module:** FOC/Disc Student Class Enquiry
**Primary Program:** SST710
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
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
        decimal SGUNUM "Course Unit Number (6,0)"
    }
    CLASS_TEACHER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal TCHNUM "Teacher Number (5,0)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
    }
    STUDENT_DISCOUNT {
        decimal STUDN PK "Student Number (8,0)"
        char DSTYPE "Discount Type (2A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }

    STUDENT_MOVEMENT }o--|| CLASS_MASTER : "in class"
    STUDENT_MOVEMENT }o--|| STUDENT_MASTER : "student"
    CLASS_MASTER ||--o| CLASS_TEACHER : "teacher"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course unit"
    CLASS_MASTER }o--|| STORE_REFERENCE : "school"
    STUDENT_MASTER ||--o{ STUDENT_DISCOUNT : "discount history"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Movement | SSTMTM | Student + Class + Date | Primary subfile data; FOC/Discount flags |
| Student Movement L2 | SSTMTML2 | Student Number | Used in student# search mode |
| Class Master | SGMCLS | Class Number | Class info, school |
| Class Teacher | SGMCLJ | Class Number | Teacher number for display |
| Course Unit Master | SGMCCU | Course Unit | Course code for display |
| Course Code Control L1 | SGMCCTL1 | Course Short Name | Course name lookup |
| Student Discount | SSTDSH | Student Number | Discount type details |
| Student Master | SSTMST | Student Number | Student name |
| Store Reference | TBLSTR | Store Number | School name |
| School User Access | SCHUALL1 | User + Default flag | Default school at startup |
| Menu User Profile | MENUPRF | User ID | User number |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| No authentication | Unrestricted access |
| Two search modes via *IN41/*IN42 | Different logical files used for each mode |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
