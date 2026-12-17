# On Demand Lesson Enquiry
## Entity Relationship Diagram

**Module:** On Demand Lesson Enquiry
**Primary Program:** SST961
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    ON_DEMAND_LESSON_L2 {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STUDN "Student Number (8,0)"
        decimal LESDAT "Lesson Date (8,0)"
    }
    ON_DEMAND_LESSON_L4 {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal STUDN "Student Number (8,0)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        char CMTYPE "Class Type (1A) - D=On Demand"
        decimal STRNUM "School Number (3,0)"
    }
    STUDENT_NAME_XREF {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Full Name (40A)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }

    ON_DEMAND_LESSON_L2 }o--|| CLASS_MASTER : "in class"
    ON_DEMAND_LESSON_L2 }o--|| STUDENT_NAME_XREF : "student"
    CLASS_MASTER }o--|| STORE_REFERENCE : "school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course unit"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| On Demand Movement L2 | SSTMTFL2 | - | Logical 2 |
| On Demand Movement L4 | SSTMTFL4 | - | Logical 4; renamed WSTMTFL4 |
| Class Master | SGMCLM | Class Type + School | Filter: WCMTYP='D' |
| Student Name Xref | SSTMSX | Student Number | Display student name |
| Course Unit Master | SGMCCU | Course Unit | Course code |
| Store Reference | TBLSTR | Store Number | School name |
| School User Access | SCHUALL1 | User + Default flag | Default school |
| Menu User Profile | MENUPRF | User ID | User number |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| No authentication | Unrestricted access |
| Class type 'D' filter | Only On Demand class types shown |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
